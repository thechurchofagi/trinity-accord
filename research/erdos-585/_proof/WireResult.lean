/- Apache-2.0. What remains after the automatic construction. -/
import WireGood
namespace Erdos585.Wiring
open Finset Link Common Bands Switching Extra
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U S B : Finset V} {η d T C δ : ℝ} {g : ℕ}
    {F : (V → ℝ) → V → ℝ}

def Eligible (H : SimpleGraph V) [DecidableRel H.Adj] (d T η : ℝ)
    (F : (V → ℝ) → V → ℝ) (p : V → Prop) [DecidablePred p] (U S : Finset V) :=
  (∀ i j, H.Adj i j → (p i ↔ ¬p j)) ∧ Base H d T η F U S ∧ Level U p ∧ Level S p ∧
    S.Nonempty ∧ Even #S ∧ Outside H S (univ \ U)

theorem eligible_of_cover [Fintype I] [Nonempty I] {l r : I ↪ V}
    {σ : Equiv.Perm I} {Z : Finset I}
    (h : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T))
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hl : ∀ i, ¬ p (l i)) (hr : ∀ i, p (r i))
    (hs : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hu : ∀ v, load (W H v) U ≤ η/2)
    (hF : ∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) :
    Eligible H d T η F p U (ExpCut.ends l (σ.toEmbedding.trans r) Z) := by
  have hL := fun i => (hs (l i)).mpr (.inl ⟨i,rfl⟩)
  have hR := fun i => (hs (r i)).mpr (.inr ⟨i,rfl⟩)
  obtain ⟨ha,hb',hn,hc⟩ := base_ends h p hl hr hL hR hu hF
  have hsep (i j) : l i ≠ r j := fun he => hl i (he.symm ▸ hr j)
  refine ⟨hb,ha,?_,hb',hn,⟨#Z,hc.trans (two_mul _)⟩,paths_outside h hsep hs⟩
  have hp : U.filter p = univ.image r := by
    ext v
    simp only [mem_filter,hs,mem_image,mem_univ,true_and]
    constructor
    · rintro ⟨(⟨i,rfl⟩|h'),hv⟩
      · exact (hl i hv).elim
      · exact h'
    · rintro ⟨i,rfl⟩
      exact ⟨.inr ⟨i,rfl⟩,hr i⟩
  have hm : (U.filter fun i => ¬p i) = univ.image l := by
    ext v
    simp only [mem_filter,hs,mem_image,mem_univ,true_and]
    constructor
    · rintro ⟨(h'|⟨i,rfl⟩),hv⟩
      · exact h'
      · exact (hv (hr i)).elim
    · rintro ⟨i,rfl⟩
      exact ⟨.inl ⟨i,rfl⟩,hl i⟩
  rw [Level,hp,hm,card_image_of_injective _ r.injective,card_image_of_injective _ l.injective]

def Leftover (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ)
    (p : V → Prop) [DecidablePred p] (U B : Finset V) :=
  Remainder H p d T η δ U B ∧ Avoid H (U ∪ B) (4*δ) ∧
  Good H (univ \ (U ∪ B)) d (1/128) (2*max 1 C) T ∧
  ∃ Y, OneCycle H (U ∪ B) Y

def Assembly (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∃ F, InvertibleBand H F ∧ ∀ (p : V → Prop) [DecidablePred p] (U S : Finset V),
    Eligible H d T η F p U S →
    ∃ B, Leftover H d C T η δ p U B ∧ (Forest H S B → H.IsHamiltonian)

theorem assembly [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (he : η ≤ δ) (hδ : δ ≤ 1/4) (h : Automatic H d T η δ) (hg : ResidualGap H d C T η δ) :
    Assembly H d C T η δ := by
  obtain ⟨F,hF,hmake⟩ := h
  refine ⟨F,hF,?_⟩
  intro p inst U S hbase
  obtain ⟨hb,ha,hu,hs,hn,hev,ho⟩ := hbase
  obtain ⟨L,Z,X,_,hz⟩ := hmake U S ha hn hev
  have hr := hz.remainder a hd (he.trans hδ) hδ p hb hu hs ha.2.1
  obtain ⟨hav,hgood⟩ := hg F hF U (sites L ∪ Z) ha.2.1 ha.2.2.1 hr.2.2.1
  obtain ⟨Y,_,hc⟩ := hz.2.2.1.cover ha.1 hz.2.1 ho
  exact ⟨_,⟨hr,hav,hgood,Y,hc⟩,hz.finish ha.1⟩

#print axioms eligible_of_cover
#print axioms assembly
end
end Erdos585.Wiring
