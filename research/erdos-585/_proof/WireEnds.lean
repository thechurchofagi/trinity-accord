/- Apache-2.0. The true endpoints of a walk cover supply the balanced
   terminal set and inherit the short-walk mass estimate. -/
import WireJoint
import Lemma62

namespace Erdos585.Wiring
open Finset Link Common Bands Switching
variable {V I : Type} [Fintype V] [DecidableEq V] [Nonempty I]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l r : I ↪ V}
    {σ : Equiv.Perm I} {Z : Finset I} {U : Finset V} {d T η : ℝ}
    {F : (V → ℝ) → V → ℝ}

theorem base_ends (h : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T))
    (p : V → Prop) [DecidablePred p] (hl : ∀ i, ¬ p (l i)) (hr : ∀ i, p (r i))
    (hL : ∀ i, l i ∈ U) (hR : ∀ i, r i ∈ U)
    (hu : ∀ v, load (W H v) U ≤ η/2)
    (hF : ∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) :
    let S := ExpCut.ends l (σ.toEmbedding.trans r) Z
    Base H d T η F U S ∧ Level S p ∧ S.Nonempty ∧ #S = 2*#Z := by
  intro S
  obtain ⟨m,hc,_,_,_,hw⟩ := h
  let A := Z.image l
  let B := Z.image (σ.toEmbedding.trans r)
  have hA (v) (hv : v ∈ A) : ¬p v ∧ v ∈ U := by
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    exact ⟨hl i,hL i⟩
  have hB (v) (hv : v ∈ B) : p v ∧ v ∈ U := by
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    exact ⟨hr (σ i),hR (σ i)⟩
  have hd : Disjoint A B := disjoint_left.mpr fun v ha hb => (hA v ha).1 (hB v hb).1
  have ha : #A = #Z := card_image_of_injective _ l.injective
  have hb : #B = #Z := card_image_of_injective _ (σ.toEmbedding.trans r).injective
  have hs : S = A ∪ B := rfl
  have hsub : S ⊆ U := union_subset (fun v hv => (hA v hv).2) (fun v hv => (hB v hv).2)
  refine ⟨⟨hsub,hu,hF,hw⟩,?_,?_,?_⟩
  · have hp : S.filter p = B := by
      ext v
      rw [hs,mem_filter,mem_union]
      exact ⟨fun h => h.1.resolve_left fun hv => (hA v hv).1 h.2,
        fun hv => ⟨.inr hv,(hB v hv).1⟩⟩
    have hn : (S.filter fun i => ¬p i) = A := by
      ext v
      rw [hs,mem_filter,mem_union]
      exact ⟨fun h => h.1.resolve_right fun hv => h.2 (hB v hv).1,
        fun hv => ⟨.inl hv,(hA v hv).1⟩⟩
    rw [Level,hp,hn,ha,hb]
  · obtain ⟨i⟩ := ‹Nonempty I›
    obtain ⟨j,_,_,_⟩ := hc.cover i
    exact ⟨l j.val,mem_union_left _ (mem_image_of_mem _ j.property)⟩
  · rw [hs,card_union_of_disjoint hd,ha,hb,two_mul]

#print axioms base_ends
end Erdos585.Wiring
