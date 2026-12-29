/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import PetalCode
import Miss

namespace Erdos585.Dense
open Finset

variable {V I : Type*} [DecidableEq V]

theorem miss_range (L : Finset I) (R : I → Finset V) (X : Finset V) :
    0 ≤ miss L R X ∧ miss L R X ≤ 1 := by
  unfold miss
  split <;> simp

/-- At rank zero every member is empty. The cardinal factor also handles
the empty family, for which the missing indicator is one. -/
theorem miss_zero (L : Finset I) (R : I → Finset V) (h : ∀ i ∈ L, (R i).card < 1)
    (X : Finset V) : miss L R X * (L.card:ℝ) = 0 := by
  by_cases hl : L.Nonempty
  · obtain ⟨i,hi⟩ := hl
    have he : R i = ∅ := card_eq_zero.mp (Nat.lt_one_iff.mp (h i hi))
    have hit : ∃ j ∈ L, R j ⊆ X := ⟨i,hi,by rw [he]; exact empty_subset _⟩
    rw [miss, ite_eq_left hit, zero_mul]
  · simp [not_nonempty_iff_eq_empty.mp hl]

variable [DecidableEq I] {L : Finset I} {R : I → Finset V} {k : ℕ}

/-- A residual set covered by Y witnesses an original member covered by X ∪ Y. -/
theorem miss_step (X Y : Finset V) :
    miss L R (X ∪ Y) ≤ miss (L \ waste L R k X) (scraps L R X) Y := by
  by_cases hy : ∃ i ∈ L \ waste L R k X, scraps L R X i ⊆ Y
  · have hit : ∃ j ∈ L, R j ⊆ X ∪ Y := by
      obtain ⟨i,hi,hsub⟩ := hy
      have hp : ∃ j ∈ L, R j ⊆ X ∪ R i := ⟨i,(mem_sdiff.mp hi).1,subset_union_right⟩
      obtain ⟨j,hj,he⟩ := (pick_eq hp).1
      refine ⟨j,hj,?_⟩
      rw [he]
      intro x hx
      by_cases h : x ∈ X
      · exact mem_union_left _ h
      · exact mem_union_right _ (hsub (mem_sdiff.mpr ⟨hx,h⟩))
    rw [miss, ite_eq_left hit]
    exact (miss_range _ _ _).1
  · conv_rhs => rw [miss, ite_eq_right hy]
    exact (miss_range _ _ _).2

/-- Discarding the large residual sets halves the strict size bound. -/
theorem rank_step {t : ℕ} (hs : ∀ i ∈ L, (R i).card < 2^(t+1)) (X : Finset V) :
    ∀ i ∈ L \ waste L R (2^(t+1)-1) X, (scraps L R X i).card < 2^t := by
  intro i hi
  obtain ⟨hi,hw⟩ := mem_sdiff.mp hi
  have h : 2 * (scraps L R X i).card ≤ 2^(t+1)-1 :=
    not_lt.mp fun he => hw (mem_filter.mpr ⟨hi,he⟩)
  have hp := hs i hi
  rw [Nat.pow_succ] at h hp
  omega

#print axioms miss_step
#print axioms miss_zero
#print axioms miss_range
#print axioms rank_step
end Erdos585.Dense
