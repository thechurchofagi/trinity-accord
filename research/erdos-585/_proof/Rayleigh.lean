/- Apache-2.0. From an even trace moment to a symmetric quadratic form. -/
import Rademacher
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.DotProduct

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section

variable {I : Type*} [Fintype I]

private lemma inner_nonneg (v : I → ℝ) : 0 ≤ v ⬝ᵥ v :=
  sum_nonneg fun i _ => mul_self_nonneg (v i)

private lemma inner_sq_le (v w : I → ℝ) :
    (v ⬝ᵥ w)^2 ≤ (v ⬝ᵥ v) * (w ⬝ᵥ w) := by
  simpa only [dotProduct, sq] using sum_mul_sq_le_sq_mul_sq univ v w

variable [DecidableEq I]

/-- The Frobenius estimate, obtained by applying Cauchy–Schwarz row by row. -/
lemma frobenius (M : Matrix I I ℝ) (hM : Mᵀ = M) (v : I → ℝ) :
    (M *ᵥ v) ⬝ᵥ (M *ᵥ v) ≤ Matrix.trace (M^2) * (v ⬝ᵥ v) := by
  have he : M * M = M * Mᵀ := by rw [hM]
  rw [sq, he, Matrix.trace, sum_mul]
  apply sum_le_sum
  intro i _
  rw [diag_apply, Matrix.mul_apply, mulVec_apply, ← sq]
  simpa only [dotProduct, Matrix.row, transpose_apply] using inner_sq_le (M.row i) v

/-- A trace moment of order two times a power of two controls every
Rayleigh quotient, including the undivided inequality for the zero vector. -/
theorem of_trace (M : Matrix I I ℝ) (hM : Mᵀ = M) (k : ℕ) {ε : ℝ} (hε : 0 ≤ ε)
    (ht : Matrix.trace (M^(2*2^k)) ≤ ε^(2*2^k)) (v : I → ℝ) :
    |v ⬝ᵥ (M *ᵥ v)| ≤ ε * (v ⬝ᵥ v) := by
  induction k generalizing M ε
  all_goals
    have hv := inner_nonneg v
    apply le_of_sq_le_sq _ (mul_nonneg hε hv)
    rw [sq_abs, mul_pow, sq (v ⬝ᵥ v), ← mul_assoc, mul_comm (ε^2 * (v ⬝ᵥ v))]
    refine (inner_sq_le v _).trans (mul_le_mul_of_nonneg_left ?_ hv)
  · simp only [pow_zero, mul_one] at ht
    exact (frobenius M hM v).trans (mul_le_mul_of_nonneg_right ht hv)
  · rename_i k ih
    have hM₂ : (M^2)ᵀ = M^2 := by rw [transpose_pow, hM]
    have ht₂ : Matrix.trace ((M^2)^(2*2^k)) ≤ (ε^2)^(2*2^k) := by
      rw [← pow_mul, ← pow_mul, ← pow_succ' (2 : ℕ) k]
      exact ht
    have h := ih (M^2) hM₂ (sq_nonneg ε) ht₂
    rw [sq M, ← mulVec_mulVec, dotProduct_mulVec, ← mulVec_transpose, hM] at h
    exact (le_abs_self _).trans h

#print axioms of_trace

end
end Erdos585.Rademacher
