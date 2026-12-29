/- Apache-2.0. Column sums and locality of the two edge tests under sign flips. -/
import EdgeForms

namespace Erdos585.Bands
open Erdos585.Rademacher Energy Finset Matrix
noncomputable section
variable {I V J : Type*} [DecidableEq J]

private lemma signs_unchanged (a : I → ℝ) (t : I → J) (w : J → Bool) (j : J) (i : I)
    (h : t i ≠ j) : signs a t (flipAt j w) i = signs a t w i := by
  change signs a t (toggle j w) i = _
  simp [signs, sgn, toggle, h]

private lemma delta_abs (C : (J → Bool) → Matrix I I ℝ) (w : J → Bool) (j : J) (i z : I)
    (B : ℝ) (h : ∀ u, |C u i z| ≤ B) : |delta C w j i z| ≤ B := by
  simp only [delta, Matrix.smul_apply, Matrix.sub_apply, smul_eq_mul]
  have hw := abs_le.mp (h w)
  have hf := abs_le.mp (h (flipAt j w))
  rw [abs_le]
  constructor <;> linarith only [hw.1, hw.2, hf.1, hf.2]

theorem first_zero [DecidableEq I] (a : I → ℝ) (t : I → J) (w : J → Bool) (j : J) (i z : I)
    (h : t z ≠ j) : delta (firstForm a t) w j i z = 0 := by
  by_cases hi : i = z
  · subst i
    simp [delta, firstForm, signs_unchanged a t w j z h]
  · simp [delta, firstForm, hi]

theorem first_columns [Fintype I] [DecidableEq I] (a : I → ℝ) (t : I → J)
    (ha : ∀ i, |a i| ≤ 1) (w : J → Bool) (j : J) (z : I) :
    ∑ i, |delta (firstForm a t) w j i z| ≤ 1 := by
  rw [sum_eq_single z]
  · apply delta_abs
    intro u
    simpa only [firstForm, diagonal_apply_eq, signs_abs] using ha z
  · intro i _ hi
    simp [delta, firstForm, hi]
  · simp

variable [Fintype V] [DecidableEq V]

/-- Only a flip at an edge sharing an endpoint with z can affect column z. -/
theorem second_zero (x y : I → V) (d : V → ℝ) (a : I → ℝ) (t : I → J)
    (w : J → Bool) (j : J) (i z : I)
    (hx : ∀ e, t e = j → ¬(x e = x z ∨ y e = x z))
    (hy : ∀ e, t e = j → ¬(x e = y z ∨ y e = y z)) :
    delta (secondForm x y d a t) w j i z = 0 := by
  have hz : t z ≠ j := fun he => hx z he (.inl rfl)
  by_cases hi : t i = j
  · have h : gram x y d i z = 0 := by
      apply sum_eq_zero
      intro v _
      by_cases hv : x z = v
      · subst v
        simp [inc, Energy.bit, (not_or.mp (hx i hi)).1, (not_or.mp (hx i hi)).2]
      by_cases hv' : y z = v
      · subst v
        simp [inc, Energy.bit, (not_or.mp (hy i hi)).1, (not_or.mp (hy i hi)).2]
      simp [inc, Energy.bit, hv, hv']
    simp [delta, secondForm, h]
  · simp [delta, secondForm, signs_unchanged a t w j i hi, signs_unchanged a t w j z hz]

variable [Fintype I]

private lemma gram_columns (x y : I → V) (d : V → ℝ)
    (hd : ∀ v, d v = (↑(univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (z : I) : ∑ i, |gram x y d i z| ≤ 2 := by
  have hn (v : V) : 0 ≤ d v := by rw [hd]; positivity
  have hi (v : V) : ∑ i, |inc x y v i| ≤ d v := by
    rw [hd, ← sum_boole]
    apply sum_le_sum
    intro i _
    by_cases hx : x i = v <;> by_cases hy : y i = v <;> norm_num [inc, Energy.bit, hx, hy]
  have hs (v : V) : 1/d v * ∑ i, |inc x y v i| ≤ 1 := by
    apply (mul_le_mul_of_nonneg_left (hi v) (one_div_nonneg.mpr (hn v))).trans
    by_cases h : d v = 0
    · simp [h]
    · exact (one_div_mul_cancel h).le
  calc
    _ ≤ ∑ i, ∑ v, (1/d v) * |inc x y v i| * |inc x y v z| := by
      apply sum_le_sum
      intro i _
      apply (abs_sum_le_sum_abs _ _).trans
      apply sum_le_sum
      intro v _
      rw [abs_mul, abs_mul, abs_of_nonneg (one_div_nonneg.mpr (hn v))]
    _ ≤ ∑ v, |inc x y v z| := by
      rw [sum_comm]
      apply sum_le_sum
      intro v _
      rw [← Finset.sum_mul, ← Finset.mul_sum]
      exact (mul_le_mul_of_nonneg_right (hs v) (abs_nonneg _)).trans_eq (one_mul _)
    _ ≤ ∑ v, (Energy.bit {v} (x z) + Energy.bit {v} (y z)) := by
      apply sum_le_sum
      intro v _
      by_cases hx : x z = v <;> by_cases hy : y z = v <;> norm_num [inc, Energy.bit, hx, hy]
    _ = 2 := by rw [sum_add_distrib]; norm_num [Energy.bit]

/-- Each endpoint contributes at most one to the absolute column sum.
The half-difference from flipping a coordinate obeys the same bound. -/
theorem second_columns (x y : I → V) (d : V → ℝ) (a : I → ℝ) (t : I → J)
    (hd : ∀ v, d v = (↑(univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (ha : ∀ i, |a i| ≤ 1) (w : J → Bool) (j : J) (z : I) :
    ∑ i, |delta (secondForm x y d a t) w j i z| ≤ 2 := by
  apply le_trans _ (gram_columns x y d hd z)
  apply sum_le_sum
  intro i _
  apply delta_abs
  intro u
  rw [secondForm, of_apply]
  split
  · rw [abs_zero]; exact abs_nonneg _
  · rw [abs_mul, abs_mul, signs_abs, signs_abs]
    have h := mul_le_mul (ha i) (ha z) (abs_nonneg _) zero_le_one
    rw [one_mul] at h
    exact (mul_le_mul_of_nonneg_right h (abs_nonneg _)).trans_eq (one_mul _)

#print axioms first_zero
#print axioms first_columns
#print axioms second_zero
#print axioms second_columns
end
end Erdos585.Bands
