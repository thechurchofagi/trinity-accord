/- Apache-2.0. Coordinate flips for linear and homogeneous quadratic sign series. -/
import MatrixMoment

open Matrix Finset
namespace Erdos585.Rademacher
noncomputable section
variable {I J : Type*} [Fintype J]

def chaos (A : J → J → Matrix I I ℝ) (w : J → Bool) : Matrix I I ℝ :=
  ∑ i, ∑ j, (sgn w i * sgn w j) • A i j

variable [DecidableEq J]

theorem linear_flip (A : J → Matrix I I ℝ) (w : J → Bool) :
    (∑ j, (series A w - series A (flipAt j w))) = (2:ℝ) • series A w := by
  simp only [series_flip, ← Finset.smul_sum]
  rfl

omit [Fintype J] in
private lemma sgn_other (w : J → Bool) {i j : J} (h : i ≠ j) :
    sgn (flipAt j w) i = sgn w i := by
  change sgn (toggle j w) i = _
  simp [sgn,toggle,h]

/-- Each off-diagonal term changes sign under exactly two coordinate flips. -/
theorem chaos_flip (A : J → J → Matrix I I ℝ) (hz : ∀ j, A j j = 0) (w : J → Bool) :
    (∑ j, (chaos A w - chaos A (flipAt j w))) = (4:ℝ) • chaos A w := by
  let T (i j : J) := (sgn w i * sgn w j) • A i j
  have he (i j k : J) :
      (sgn w i * sgn w j) • A i j - (sgn (flipAt k w) i * sgn (flipAt k w) j) • A i j =
        (if k = i then (2:ℝ) • T i j else 0) + (if k = j then (2:ℝ) • T i j else 0) := by
    by_cases hij : i = j
    · subst j
      simp [T,hz]
    by_cases hi : k = i
    · subst k
      simp [T,hij,sgn_flip,sgn_other w (Ne.symm hij),two_smul]
    by_cases hj : k = j
    · subst k
      simp [T,(Ne.symm hij),sgn_flip,sgn_other w hij,two_smul]
    simp [hi,hj,sgn_other w (Ne.symm hi),sgn_other w (Ne.symm hj)]
  simp only [chaos, ← sum_sub_distrib, he, Finset.smul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  rw [sum_add_distrib]
  simp only [sum_ite_eq', mem_univ, ite_true, ← add_smul]
  norm_num [T]

/-- Subtracting the diagonal leaves precisely the off-diagonal quadratic terms. -/
theorem square_centered (u : J → ℝ) (w : J → Bool) :
    (∑ i, sgn w i * u i)^2 - ∑ i, (u i)^2 =
      ∑ i, ∑ j, sgn w i * sgn w j * (if i = j then 0 else u i * u j) := by
  rw [sq, Finset.sum_mul, ← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  have h : (u i)^2 = ∑ j, if i = j then (u i)^2 else 0 := by simp
  rw [Finset.mul_sum, h, ← sum_sub_distrib]
  apply sum_congr rfl
  intro j _
  by_cases hij : i = j
  · subst j
    rw [ite_eq_left rfl, ite_eq_left rfl, ← sq, mul_pow, sgn_sq, one_mul, sub_self, mul_zero]
  · rw [ite_eq_right hij, ite_eq_right hij, sub_zero]
    ring

#print axioms chaos_flip
#print axioms linear_flip
#print axioms square_centered
end
end Erdos585.Rademacher
