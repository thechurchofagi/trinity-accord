/- Apache-2.0. Closing an actual forest, or an exterior cover of only U.
   In the second case the support is exactly U plus the allocated vertices. -/
import WireAuto
import WireRemaining
import WireEnds
import WireCover

namespace Erdos585.Wiring
open Router Finset Link Common Bands Switching
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U S B Z : Finset V} {L : Cells V} {X : Ed V} {η d T C δ : ℝ} {g : ℕ}

def Forest (H : SimpleGraph V) [DecidableRel H.Adj] (S B : Finset V) :=
  ∃ Y : Ed V, Y ⊆ H.edgeFinset ∧
    (∀ v, countAt Y v = if v ∈ S then 1 else if v ∈ B then 0 else 2) ∧
    ∀ ⦃v⦄ (c : (Split.sub Y).Walk v v), ¬ c.IsCycle

theorem Installed.finish (h : Installed H d T η δ U S L Z X) (hs : S ⊆ U)
    (hf : Forest H S (sites L ∪ Z)) : H.IsHamiltonian := by
  obtain ⟨Y,he,hd,ha⟩ := hf
  exact h.2.2.1.finish (forest_outside H he hd (h.2.1.symm.mono_left hs) ha)

omit [DecidableRel H.Adj] in
theorem Closes.cover (h : Closes H S L Z X) (hs : S ⊆ U)
    (hd : Disjoint (sites L ∪ Z) U) (ho : Outside H S (univ \ U)) :
    ∃ Y, X ⊆ Y ∧ OneCycle H (U ∪ (sites L ∪ Z)) Y := by
  obtain ⟨J,_,w,Q,hq,hdis,hfull⟩ := ho
  have hsub : S ∪ sites L ∪ Z ⊆ S ∪ (univ \ U) := by
    rw [union_assoc]
    exact union_subset_union Subset.rfl fun v hv =>
      mem_sdiff.mpr ⟨mem_univ _,disjoint_left.mp hd hv⟩
  obtain ⟨E,_,hc⟩ := h.2 w Q (fun i => ⟨(hq i).1,(hq i).2.mono_right hsub⟩) hdis
  have hu : core w Q ⊆ U := by
    intro x hx
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp hx
    by_contra hn
    exact disjoint_left.mp (hq i).2 hi (mem_union_right _ (mem_sdiff.mpr ⟨mem_univ _,hn⟩))
  have he : S ∪ sites L ∪ Z ∪ core w Q = U ∪ (sites L ∪ Z) := by
    ext x
    have hh' : x ∈ S ∪ (univ \ U) ∪ core w Q := by rw [hfull]; exact mem_univ _
    have h₁ : x ∈ S → x ∈ U := fun hx => hs hx
    have h₂ : x ∈ core w Q → x ∈ U := fun hx => hu hx
    simp only [mem_union,mem_sdiff,mem_univ] at hh' ⊢
    tauto
  rw [he] at hc
  exact ⟨_,subset_union_left.trans subset_union_left,hc⟩

def Remainder (H : SimpleGraph V) [DecidableRel H.Adj] (p : V → Prop) [DecidablePred p]
    (d T η δ : ℝ) (U B : Finset V) :=
  let W' := univ \ (U ∪ B)
  Disjoint B U ∧ Level B p ∧
    (∀ i, load (W H i) B ≤ η/2 + δ ∧
      load ((W H ^ (100*pairRadius d T)) i) B ≤ 2/T^10) ∧
    Level W' p ∧ W'.Nonempty ∧ ∀ i, d/4 ≤ (#(H.neighborFinset i ∩ W'):ℝ)

theorem Installed.remainder [Nonempty V] (h : Installed H d T η δ U S L Z X)
    (a : HamInput H d C T g) (hd : 2^400 ≤ d) (he : η ≤ 1/4) (hδ : δ ≤ 1/4)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hu : Level U p) (hs : Level S p) (h₁ : ∀ i, load (W H i) U ≤ η/2) :
    Remainder H p d T η δ U (sites L ∪ Z) := by
  have hl := h.2.2.2.1 p hb hs
  have hm := fun i => (h.2.2.2.2 i).2.2
  exact ⟨h.2.1,hl,hm,Wiring.remainder a hd p hb hu hl h.2.1 he hδ h₁ (fun i => (hm i).1)⟩

#print axioms Installed.finish
#print axioms Closes.cover
#print axioms Installed.remainder
end
end Erdos585.Wiring
