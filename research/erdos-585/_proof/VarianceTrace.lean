/- Apache-2.0. Lift a variance bound on vectors to an even trace moment. -/
import Rayleigh

open Finset Matrix
namespace Erdos585.Rademacher
variable {I : Type*} [Fintype I]

private lemma trace_cols (X : Matrix I I ℝ) :
    Matrix.trace (Xᵀ * X) = ∑ i, (X.col i) ⬝ᵥ (X.col i) := by
  simp only [Matrix.trace, diag_apply, Matrix.mul_apply, transpose_apply, Matrix.col, dotProduct]

variable [DecidableEq I]

private lemma even_cols (M : Matrix I I ℝ) (hM : Mᵀ = M) (k : ℕ) :
    Matrix.trace (M^(2*k)) = ∑ i, ((M^k).col i) ⬝ᵥ ((M^k).col i) := by
  rw [← trace_cols, transpose_pow, hM, two_mul, pow_add]

/-- The trace of an even power is a sum of squares for a symmetric matrix. -/
theorem trace_even_nn (M : Matrix I I ℝ) (hM : Mᵀ = M) (k : ℕ) :
    0 ≤ Matrix.trace (M^(2*k)) := by
  rw [even_cols M hM k]
  exact sum_nonneg fun _ _ => sum_nonneg fun _ _ => mul_self_nonneg _

/-- Apply the vector estimate to each column of the half power and sum. -/
theorem variance_trace {J : Type*} [Fintype J] (A : J → Matrix I I ℝ) (M : Matrix I I ℝ)
    (ρ : ℝ) (hA : ∀ j, (A j)ᵀ = A j) (hM : Mᵀ = M)
    (hv : ∀ v : I → ℝ, (∑ j, (A j *ᵥ v) ⬝ᵥ (A j *ᵥ v)) ≤ ρ * (v ⬝ᵥ v)) (k : ℕ) :
    ∑ j, Matrix.trace (A j * A j * M^(2*k)) ≤ ρ * Matrix.trace (M^(2*k)) := by
  have he (j : J) : Matrix.trace (A j * A j * M^(2*k)) =
      Matrix.trace ((A j * M^k)ᵀ * (A j * M^k)) := by
    rw [two_mul, pow_add, trace_mul_cycle', transpose_mul, transpose_pow, hM, hA]
    simp only [Matrix.mul_assoc]
  rw [even_cols M hM k, mul_sum]
  simp only [he, trace_cols, col_mul_eq_mulVec_col]
  rw [sum_comm]
  exact sum_le_sum fun i _ => hv ((M^k).col i)

#print axioms variance_trace
#print axioms trace_even_nn
end Erdos585.Rademacher
