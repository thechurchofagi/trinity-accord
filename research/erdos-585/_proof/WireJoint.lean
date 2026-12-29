/- Apache-2.0. Joining the fixed pairs in the original graph. -/
import WireBalance
import WireFamily
import WireOutside

namespace Erdos585.Wiring
open Router Finset Link Common Energy Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U S Z : Finset V} {L : Cells V} {X : Ed V} {η d T δ : ℝ}

def Level (A : Finset V) (p : V → Prop) [DecidablePred p] :=
  #(A.filter p) = #(A.filter fun i => ¬ p i)

def Base (H : SimpleGraph V) [DecidableRel H.Adj] (d T η : ℝ)
    (F : (V → ℝ) → V → ℝ) (U S : Finset V) :=
  let u := pairRadius d T
  S ⊆ U ∧ (∀ i, load (W H i) U ≤ η/2) ∧
    (∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) ∧
    ∀ i, load ((W H ^ (100*u)) i) S ≤ 1/(d^u)^7

def ReadyRings (H : SimpleGraph V) [DecidableRel H.Adj] (d T η : ℝ)
    (U S : Finset V) (L : Cells V) :=
  let u := pairRadius d T
  Rings H L ∧ #S = 2*(L.length+1) ∧ Disjoint U (sites L) ∧
    (∀ i, load (W H i) (sites L) ≤ η/2) ∧
    ∀ i, load ((W H ^ (100*u)) i) (sites L) ≤ 2/(d^u)^6

def Installed (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ)
    (U S : Finset V) (L : Cells V) (Z : Finset V) (X : Ed V) :=
  let u := pairRadius d T
  (∃ (M : Ed V) (z : ↥M × Bool ≃ ↥(S ∪ sites L))
      (P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val),
    Pairs (S ∪ sites L) M ∧ Index M z ∧
    (∀ i, (P i).IsPath ∧ Disjoint (interior (P i)) (U ∪ sites L) ∧
        (interior (P i)).Nonempty) ∧
    (Set.univ : Set ↥M).PairwiseDisjoint (fun i => interior (P i)) ∧
    Z = core z P ∧ X = tracks z P) ∧
  Disjoint (sites L ∪ Z) U ∧ Closes H S L Z X ∧
  (∀ (p : V → Prop) [DecidablePred p], (∀ i j, H.Adj i j → (p i ↔ ¬ p j)) →
    Level S p → Level (sites L ∪ Z) p) ∧
  ∀ i, load (W H i) Z ≤ δ ∧ load ((W H ^ (100*u)) i) Z ≤ 1/T^10 ∧
    load (W H i) (sites L ∪ Z) ≤ η/2 + δ ∧
    load ((W H ^ (100*u)) i) (sites L ∪ Z) ≤ 2/T^10

def Switchable (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ) :=
  ∃ F, InvertibleBand H F ∧ ∀ U S L, Base H d T η F U S → ReadyRings H d T η U S L →
    ∃ Z X, Installed H d T η δ U S L Z X

theorem install (h : Link.Joint H d T η δ) : Switchable H d T η δ := by
  obtain ⟨F,hF,hj⟩ := h
  refine ⟨F,hF,?_⟩
  intro U S L ha hb
  obtain ⟨hs,hu,hf,hs'⟩ := ha
  obtain ⟨hr,hn,hd,hr',hr''⟩ := hb
  have hsep := hd.mono_left hs
  obtain ⟨M,z,hm,hz,hclose⟩ := lemma72 hr hn hsep
  obtain ⟨P,hp,hdis,hmass⟩ := hj U (sites L) S hs hu hr' hf hs' hr'' z.toEmbedding
  have hq : ∀ i, (P i).IsPath ∧ Disjoint (interior (P i)) (S ∪ sites L) ∧
      (interior (P i)).Nonempty :=
    fun i => ⟨(hp i).1,(hp i).2.1.mono_right (union_subset_union hs Subset.rfl),(hp i).2.2⟩
  have hd' : Disjoint (core z P) U := by
    refine disjoint_left.mpr fun x hx hu' => ?_
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp hx
    exact disjoint_left.mp (hp i).2.1 hi (mem_union_left _ hu')
  refine ⟨core z P,tracks z P,⟨M,z,P,hm,hz,hp,hdis,rfl,rfl⟩,
    disjoint_union_left.mpr ⟨hd.symm,hd'⟩,hclose P hq hdis,?_,hmass⟩
  obtain ⟨E,he⟩ := hr.setting
  obtain ⟨hx,hc,_⟩ := lay z hz P (fun i => ⟨(hq i).1,(hq i).2.1⟩) hdis
  intro p _ hbip hbal
  exact hc.balance hsep hx he.pairs (he.edges hr) p hbip hbal

omit [DecidableRel H.Adj] in
theorem Closes.finish (h : Closes H S L Z X) (ho : Outside H S (sites L ∪ Z)) :
    H.IsHamiltonian := by
  obtain ⟨J,_,w,Q,hq,hd,hs⟩ := ho
  rw [← union_assoc] at hs
  simp only [← union_assoc] at hq
  obtain ⟨_,_,hc⟩ := h.2 w Q hq hd
  exact hc.hamilton hs

theorem lemma71_72 {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/4) :
    ∃ η D : ℝ, 0 < η ∧ 2^400 ≤ D ∧
      ∀ d : ℝ, D ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 4 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj], HamInput H d C T g →
          Routable H d T η δ ∧ Link.Joint H d T η δ ∧ Switchable H d T η δ := by
  obtain ⟨η,D,hη,hD,h⟩ := lemma71_joint hδ hδ'
  refine ⟨η,D,hη,hD,?_⟩
  intro d hd C
  obtain ⟨A,T₀,hA,hT,hj⟩ := h d hd C
  refine ⟨A,T₀,hA,hT,?_⟩
  intro T ht g hg V _ _ _ H _ a
  obtain ⟨hr,hc⟩ := hj T ht g hg H a
  exact ⟨hr,hc,install hc⟩

#print axioms install
#print axioms Closes.finish
#print axioms lemma71_72
end
end Erdos585.Wiring
