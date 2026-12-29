/- Apache-2.0. Median decomposition for finite Dirichlet energies. -/
import Twin
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

open Finset

namespace Erdos585

/-- A median on a finite set, allowing ties and the empty set. -/
theorem median {V : Type*} (A : Finset V) (f : V → ℝ) :
    ∃ a : ℝ, 2 * #(A.filter (fun i => a < f i)) ≤ #A ∧
      2 * #(A.filter (fun i => f i < a)) ≤ #A := by
  rcases A.eq_empty_or_nonempty with rfl | hA
  · exact ⟨0, by simp⟩
  let B := A.filter (fun x => 2 * #(A.filter (fun i => f x < f i)) ≤ #A)
  have hB : B.Nonempty := by
    obtain ⟨x, hx, hmax⟩ := A.exists_max_image f hA
    refine ⟨x, mem_filter.mpr ⟨hx, ?_⟩⟩
    have he : A.filter (fun i => f x < f i) = ∅ :=
      filter_eq_empty_iff.mpr fun i hi => not_lt.mpr (hmax i hi)
    simp [he]
  obtain ⟨y, hy, hmin⟩ := B.exists_min_image f hB
  refine ⟨f y, (mem_filter.mp hy).2, ?_⟩
  let L := A.filter (fun i => f i < f y)
  change 2 * #L ≤ #A
  rcases L.eq_empty_or_nonempty with he | hL
  · simp [he]
  obtain ⟨x, hx, hmax⟩ := L.exists_max_image f hL
  obtain ⟨hxA, hxy⟩ := mem_filter.mp hx
  have hlarge : ¬ 2 * #(A.filter (fun i => f x < f i)) ≤ #A :=
    fun h => hxy.not_ge (hmin x (mem_filter.mpr ⟨hxA, h⟩))
  have hle : #L ≤ #(A.filter (fun i => ¬ f x < f i)) :=
    card_le_card fun i hi =>
      mem_filter.mpr ⟨(mem_filter.mp hi).1, not_lt.mpr (hmax i hi)⟩
  have hsum := card_filter_add_card_filter_not (s := A) (fun i => f x < f i)
  omega

theorem split_energy (s t a : ℝ) :
    (max (s-a) 0 - max (t-a) 0)^2 + (max (a-s) 0 - max (a-t) 0)^2 ≤ (s-t)^2 := by
  rcases _root_.le_total a s with hs | hs <;> rcases _root_.le_total a t with ht | ht
  · rw [max_eq_left (sub_nonneg.mpr hs), max_eq_left (sub_nonneg.mpr ht),
        max_eq_right (sub_nonpos.mpr hs), max_eq_right (sub_nonpos.mpr ht)]
    nlinarith
  · rw [max_eq_left (sub_nonneg.mpr hs), max_eq_right (sub_nonpos.mpr ht),
        max_eq_right (sub_nonpos.mpr hs), max_eq_left (sub_nonneg.mpr ht)]
    nlinarith [mul_nonneg (sub_nonneg.mpr hs) (sub_nonneg.mpr ht)]
  · rw [max_eq_right (sub_nonpos.mpr hs), max_eq_left (sub_nonneg.mpr ht),
        max_eq_left (sub_nonneg.mpr hs), max_eq_right (sub_nonpos.mpr ht)]
    nlinarith [mul_nonneg (sub_nonneg.mpr hs) (sub_nonneg.mpr ht)]
  · rw [max_eq_right (sub_nonpos.mpr hs), max_eq_right (sub_nonpos.mpr ht),
        max_eq_left (sub_nonneg.mpr hs), max_eq_left (sub_nonneg.mpr ht)]
    nlinarith

theorem split_mass (s a : ℝ) :
    (s-a)^2 = (max (s-a) 0)^2 + (max (a-s) 0)^2 := by
  rcases _root_.le_total a s with hs | hs
  · rw [max_eq_left (sub_nonneg.mpr hs), max_eq_right (sub_nonpos.mpr hs)]
    ring
  · rw [max_eq_right (sub_nonpos.mpr hs), max_eq_left (sub_nonneg.mpr hs)]
    ring

#print axioms median
#print axioms split_energy
#print axioms split_mass

end Erdos585
