/- Apache-2.0. A Rademacher trace recurrence for real symmetric matrices. -/
import TraceYoung
import VarianceTrace

open Matrix Finset
namespace Erdos585.Rademacher
noncomputable section
variable {I J : Type*} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]

def series (A : J → Matrix I I ℝ) (w : J → Bool) : Matrix I I ℝ :=
  ∑ j, sgn w j • A j

omit [DecidableEq J] [DecidableEq I] [Fintype I] in
lemma series_symm (A : J → Matrix I I ℝ) (hA : ∀ j, (A j)ᵀ = A j) (w : J → Bool) :
    (series A w)ᵀ = series A w := by
  simp only [series, transpose_sum, transpose_smul, hA]

omit [DecidableEq I] [Fintype I] in
lemma series_flip (A : J → Matrix I I ℝ) (j : J) (w : J → Bool) :
    series A w - series A (flipAt j w) = (2:ℝ) • (sgn w j • A j) := by
  ext r s
  simp only [series,Matrix.sub_apply,Matrix.sum_apply,Matrix.smul_apply,smul_eq_mul]
  exact sum_flip j (fun i => A i r s) w

private lemma trace_flip (A : J → Matrix I I ℝ) (hA : ∀ j, (A j)ᵀ = A j) (j : J) (k : ℕ) :
    (∑ w : J → Bool, trace ((sgn w j • A j) * (series A w)^(2*k+1))) ≤
    (2*k+1:ℝ) * ∑ w : J → Bool, trace (A j * A j * (series A w)^(2*k)) := by
  rw [Finset.mul_sum]
  apply sum_paired_le (flipAt j)
  intro w
  have hm := trace_odd_diff (sgn w j • A j) _ _ (by rw [transpose_smul, hA])
    (series_symm A hA w) (series_symm A hA (flipAt j w)) (series_flip A j w) k
  have he : (sgn w j • A j) * (sgn w j • A j) = A j * A j := by
    rw [Matrix.smul_mul,Matrix.mul_smul,smul_smul,← sq,sgn_sq,one_smul]
  rw [he,mul_add] at hm
  rw [sgn_flip,neg_smul,Matrix.neg_mul,trace_neg, ← sub_eq_add_neg]
  exact hm

theorem trace_step (A : J → Matrix I I ℝ) (hA : ∀ j, (A j)ᵀ = A j) (ρ : ℝ)
    (hv : ∀ v : I → ℝ, (∑ j, (A j *ᵥ v) ⬝ᵥ (A j *ᵥ v)) ≤ ρ * (v ⬝ᵥ v)) (k : ℕ) :
    (∑ w : J → Bool, trace ((series A w)^(2*(k+1)))) ≤
    (2*k+1:ℝ) * ρ * ∑ w : J → Bool, trace ((series A w)^(2*k)) := by
  calc
    _ = ∑ w : J → Bool, ∑ j, trace ((sgn w j • A j) * (series A w)^(2*k+1)) := by
      apply sum_congr rfl
      intro w _
      rw [show 2*(k+1) = 2*k+1+1 by omega, pow_succ', ← trace_sum, ← Matrix.sum_mul]
      rfl
    _ ≤ ∑ j, (2*k+1:ℝ) * ∑ w : J → Bool, trace (A j * A j * (series A w)^(2*k)) := by
      rw [sum_comm]
      exact sum_le_sum fun j _ => trace_flip A hA j k
    _ ≤ _ := by
      rw [← Finset.mul_sum, sum_comm, mul_assoc, Finset.mul_sum _ _ ρ]
      exact mul_le_mul_of_nonneg_left
        (sum_le_sum fun w _ => variance_trace A _ ρ hA (series_symm A hA w) hv k) (by positivity)

/-- Uniform counting measure, any moment order. No commutation assumption on the atoms. -/
theorem matrix_moment (A : J → Matrix I I ℝ) (hA : ∀ j, (A j)ᵀ = A j) (ρ : ℝ)
    (hρ : 0 ≤ ρ)
    (hv : ∀ v : I → ℝ, (∑ j, (A j *ᵥ v) ⬝ᵥ (A j *ᵥ v)) ≤ ρ * (v ⬝ᵥ v)) (p : ℕ) :
    ∑ w : J → Bool, trace ((series A w)^(2*p)) ≤
    (Fintype.card (J → Bool) : ℝ) * Fintype.card I * ((2*p:ℝ)*ρ)^p := by
  suffices H : ∀ k : ℕ, k ≤ p → ∑ w : J → Bool, trace ((series A w)^(2*k)) ≤
      (Fintype.card (J → Bool) : ℝ) * Fintype.card I * ((2*p:ℝ)*ρ)^k from H p le_rfl
  intro k
  induction k with
  | zero => intro _; simp [trace_one, nsmul_eq_mul]
  | succ k ih =>
    intro hk
    apply (trace_step A hA ρ hv k).trans
    have hp : (2*k+1:ℝ) ≤ 2*p := by exact_mod_cast (show 2*k+1 ≤ 2*p by omega)
    rw [pow_succ',mul_left_comm]
    exact mul_le_mul (mul_le_mul_of_nonneg_right hp hρ) (ih (by omega))
      (sum_nonneg fun w _ => trace_even_nn _ (series_symm A hA w) k) (by positivity)

#print axioms trace_step
#print axioms matrix_moment
end
end Erdos585.Rademacher
