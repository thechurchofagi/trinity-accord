/- Apache-2.0. Half-threshold splitting and a controlled preimage under arbitrary powers. -/
import Mathlib.Analysis.Matrix.Spectrum
import Frame

open Matrix Finset
namespace Erdos585.Bands
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]

def quad (A : Matrix V V ℝ) (v : V → ℝ) := v ⬝ᵥ v - v ⬝ᵥ (A *ᵥ v)

lemma real_diagonal (A : Matrix V V ℝ) (hA : Aᵀ = A) :
    ∃ (U : Matrix V V ℝ) (d : V → ℝ),
      Uᵀ * U = 1 ∧ U * Uᵀ = 1 ∧ A = U * diagonal d * Uᵀ := by
  have h : A.IsHermitian := by
    rw [Matrix.IsHermitian, conjTranspose_eq_transpose_of_trivial, hA]
  refine ⟨h.eigenvectorUnitary, h.eigenvalues, ?_, ?_, ?_⟩
  · simpa only [star_eq_conjTranspose, conjTranspose_eq_transpose_of_trivial] using
      Unitary.coe_star_mul_self h.eigenvectorUnitary
  · simpa only [Unitary.coe_star, star_eq_conjTranspose, conjTranspose_eq_transpose_of_trivial] using
      Unitary.coe_mul_star_self h.eigenvectorUnitary
  · simpa only [Unitary.conjStarAlgAut_apply, star_eq_conjTranspose,
      conjTranspose_eq_transpose_of_trivial, RCLike.ofReal_real_eq_id, Function.id_comp] using
      h.spectral_theorem

lemma inverse_bound (t x : ℝ) (ht : 1/2 ≤ t) (k : ℕ) :
    (x / t^k)^2 ≤ (4:ℝ)^k * x^2 := by
  have ht' : 0 < t := by linarith
  rw [div_pow, div_le_iff₀ (by positivity)]
  have h1 : 1 ≤ 4 * t^2 := by
    have h := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 1/2) ht 2
    linarith only [h]
  calc
    _ ≤ (4 * t^2)^k * x^2 := le_mul_of_one_le_left (sq_nonneg _) (one_le_pow₀ h1)
    _ = _ := by rw [mul_pow, ← pow_mul, Nat.mul_comm 2 k, pow_mul]; ring

theorem eigen_split (A : Matrix V V ℝ) (hA : Aᵀ=A) (f : V → ℝ) (k:ℕ) :
    ∃ g w : V→ℝ, quad A f = quad A g + quad A (f-g) ∧
      (f-g) ⬝ᵥ (f-g) ≤ 2 * quad A (f-g) ∧
      (A^k) *ᵥ w = g ∧ w ⬝ᵥ w ≤ (4:ℝ)^k * (g ⬝ᵥ g) ∧ g ⬝ᵥ g ≤ f ⬝ᵥ f := by
  obtain ⟨U,d,hu,hu',ha⟩ := real_diagonal A hA
  have hiso (v w : V → ℝ) : (U *ᵥ v) ⬝ᵥ (U *ᵥ w) = v ⬝ᵥ w := by
    rw [dotProduct_mulVec, vecMul_mulVec, hu, vecMul_one]
  have hm (v : V → ℝ) : A *ᵥ (U *ᵥ v) = U *ᵥ (fun i => d i * v i) := by
    rw [ha, mulVec_mulVec, Matrix.mul_assoc _ Uᵀ U, hu, mul_one, ← mulVec_mulVec]
    exact congrArg (U *ᵥ ·) (funext (mulVec_diagonal d v))
  have hpow (n : ℕ) (v : V → ℝ) :
      (A^n) *ᵥ (U *ᵥ v) = U *ᵥ (fun i => (d i)^n * v i) := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ', ← mulVec_mulVec, ih, hm]
      congr 1
      funext i
      rw [pow_succ', mul_assoc]
  have hq (v : V → ℝ) :
      quad A (U *ᵥ v) = ∑ i, (1 - d i) * (v i)^2 := by
    rw [quad, hm, hiso, hiso, dotProduct, dotProduct, ← sum_sub_distrib]
    apply sum_congr rfl
    intro i _
    ring
  let c := Uᵀ *ᵥ f
  let p : V → ℝ := fun i => if (2:ℝ)⁻¹ ≤ d i then c i else 0
  let w : V → ℝ := fun i => p i / (d i)^k
  have hf : f = U *ᵥ c := by unfold c; rw [mulVec_mulVec, hu', one_mulVec]
  refine ⟨U *ᵥ p, U *ᵥ w, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hf, ← mulVec_sub, hq, hq, hq, ← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    by_cases hi : (2:ℝ)⁻¹ ≤ d i <;> simp [p, hi]
  · rw [hf, ← mulVec_sub, hiso, hq, dotProduct, mul_sum]
    apply sum_le_sum
    intro i _
    by_cases hi : (2:ℝ)⁻¹ ≤ d i
    · simp [p,hi]
    · simp only [Pi.sub_apply, p, ite_eq_right hi, sub_zero, ← sq]
      rw [← mul_assoc]
      exact le_mul_of_one_le_left (sq_nonneg _) (by linarith)
  · rw [hpow]
    congr 1
    funext i
    by_cases hi : (2:ℝ)⁻¹ ≤ d i
    · have hdi : 0 < d i := by linarith
      exact mul_div_cancel₀ _ (pow_ne_zero k hdi.ne')
    · simp [w,p,hi]
  · rw [hiso, hiso, dotProduct, dotProduct, mul_sum]
    apply sum_le_sum
    intro i _
    simp only [← sq, w]
    by_cases hi : (2:ℝ)⁻¹ ≤ d i
    · exact inverse_bound _ _ (by simpa using hi) k
    · simp [p,hi]
  · rw [hf, hiso, hiso, dotProduct, dotProduct]
    apply sum_le_sum
    intro i _
    by_cases hi : (2:ℝ)⁻¹ ≤ d i
    · simp [p,hi]
    · simpa [p,hi] using mul_self_nonneg (c i)

#print axioms eigen_split
end
end Erdos585.Bands
