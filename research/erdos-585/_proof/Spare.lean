/- Apache-2.0. Split active tokens without losing a tag, and control the
   number of tokens left for the next round at each vertex. -/
import Breaks

namespace Erdos585.Bands
open Finset

/-- Reserve one token from each two-token tag by a capacitated matching.
    A singleton tag must stay in U. -/
theorem spare {I V : Type*} [Fintype I] [DecidableEq I] [DecidableEq V]
    (A : Finset I) (x : I → V) (tag : I → I)
    (h : ∀ j, #(A.filter fun i => tag i = j) ≤ 2) :
    ∃ U ⊆ A, (∀ j, #(U.filter fun i => tag i = j) ≤ 1) ∧
      (∀ j, #((A \ U).filter fun i => tag i = j) ≤ 1) ∧
      (∀ j, (∀ i ∈ U, tag i ≠ j) → ∀ i ∈ A, tag i ≠ j) ∧
      (∀ v, 2 * #((A \ U).filter fun i => x i = v) ≤ #(A.filter fun i => x i = v) + 1) := by
  let T := univ.filter fun j => #(A.filter fun i => tag i = j) = 2
  let P (j : ↥T) := A.filter fun i => tag i = j.val
  let cap (v : V) := (#(A.filter fun i => x i = v) + 1) / 2
  have hd : Set.PairwiseDisjoint Set.univ P := by
    apply pairwiseDisjoint_iff.mpr
    rintro j _ k _ ⟨i,hi⟩
    obtain ⟨hj,hk⟩ := mem_inter.mp hi
    exact Subtype.ext ((mem_filter.mp hj).2.symm.trans (mem_filter.mp hk).2)
  have hp (j : ↥T) : 2 ≤ #(P j) := (mem_filter.mp j.property).2.ge
  have hs : univ.biUnion P ⊆ A := by
    intro i hi
    obtain ⟨j,_,hj⟩ := mem_biUnion.mp hi
    exact (mem_filter.mp hj).1
  have hc (v : V) : Split.deg (univ.biUnion P) x v ≤ 2 * cap v := by
    apply (Split.mono_deg hs x v).trans
    unfold cap Split.deg
    omega
  obtain ⟨pick,hm,hinj,hv⟩ := Breaks.capacity_assignment P x cap (by decide : 0 < 2) hd hp hc
  let R := univ.image pick
  have hR : R ⊆ A := by
    intro i hi
    obtain ⟨j,_,rfl⟩ := mem_image.mp hi
    exact (mem_filter.mp (hm j)).1
  have htag (j : ↥T) : tag (pick j) = j.val := (mem_filter.mp (hm j)).2
  have hr (j : I) : #(R.filter fun i => tag i = j) =
      if #(A.filter fun i => tag i = j) = 2 then 1 else 0 := by
    by_cases hj : #(A.filter fun i => tag i = j) = 2
    · let k : ↥T := ⟨j,mem_filter.mpr ⟨mem_univ _,hj⟩⟩
      have he : (R.filter fun i => tag i = j) = {pick k} := by
        ext i
        rw [mem_filter,mem_singleton]
        constructor
        · rintro ⟨hi,hij⟩
          obtain ⟨l,_,rfl⟩ := mem_image.mp hi
          exact congrArg pick (Subtype.ext ((htag l).symm.trans hij) : l = k)
        · rintro rfl
          exact ⟨mem_image_of_mem pick (mem_univ k),htag k⟩
      rw [he,card_singleton,ite_eq_left hj]
    · rw [ite_eq_right hj,card_eq_zero]
      apply eq_empty_iff_forall_notMem.mpr
      intro i hi
      obtain ⟨hi',hij⟩ := mem_filter.mp hi
      obtain ⟨l,_,rfl⟩ := mem_image.mp hi'
      rw [← hij,htag] at hj
      exact hj (mem_filter.mp l.property).2
  have hu (j : I) : #((A \ R).filter fun i => tag i = j) +
      #(R.filter fun i => tag i = j) = #(A.filter fun i => tag i = j) := by
    have he : ((A \ R).filter fun i => tag i = j) =
        (A.filter fun i => tag i = j) \ (R.filter fun i => tag i = j) := by
      ext i
      simp only [mem_filter,mem_sdiff]
      tauto
    rw [he,card_sdiff_add_card_eq_card (filter_subset_filter _ hR)]
  refine ⟨A \ R,sdiff_subset,?_,?_,?_,?_⟩
  · intro j
    have hj := hu j
    rw [hr j] at hj
    have := h j
    split at hj <;> omega
  · intro j
    rw [Finset.sdiff_sdiff_eq_self hR,hr]
    split <;> decide
  · intro j hj i hi hij
    have hz : #((A \ R).filter fun i => tag i = j) = 0 :=
      card_eq_zero.mpr (eq_empty_iff_forall_notMem.mpr fun a ha =>
        hj a (mem_filter.mp ha).1 (mem_filter.mp ha).2)
    have hn : 0 < #(A.filter fun i => tag i = j) :=
      card_pos.mpr ⟨i,mem_filter.mpr ⟨hi,hij⟩⟩
    have he := hu j
    rw [hz,hr j] at he
    split at he <;> omega
  · intro v
    rw [Finset.sdiff_sdiff_eq_self hR]
    unfold R
    rw [filter_image,card_image_of_injective _ hinj]
    apply (Nat.mul_le_mul_left 2 (hv v)).trans
    unfold cap
    omega

#print axioms spare
end Erdos585.Bands
