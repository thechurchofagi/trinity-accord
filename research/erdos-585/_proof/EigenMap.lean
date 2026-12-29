/- Apache-2.0. One half-threshold projection for all test functions. -/
import EigenSplit

open Matrix Finset
namespace Erdos585.Bands
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]

theorem eigen_split_map (A : Matrix V V ℝ) (hA : Aᵀ=A) (k:ℕ) :
    ∃ P : Matrix V V ℝ, (∀ v, P *ᵥ (P *ᵥ v) = P *ᵥ v) ∧
      (∀ v, A *ᵥ v = v → P *ᵥ v = v) ∧
      (∀ f, quad A f = quad A (P *ᵥ f) + quad A (f - P *ᵥ f) ∧
        (f - P *ᵥ f) ⬝ᵥ (f - P *ᵥ f) ≤ 2 * quad A (f - P *ᵥ f)) ∧
      ∀ g, P *ᵥ g = g → ∃ w, (A^k) *ᵥ w = g ∧ w ⬝ᵥ w ≤ (4:ℝ)^k * (g ⬝ᵥ g) := by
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
  have hsurj (v : V → ℝ) : ∃ c, v = U *ᵥ c :=
    ⟨Uᵀ *ᵥ v, by rw [mulVec_mulVec, hu', one_mulVec]⟩
  have hinj : Function.Injective (fun v => U *ᵥ v) := by
    intro v w h
    have h' := congrArg (Uᵀ *ᵥ ·) h
    simpa only [mulVec_mulVec,hu,one_mulVec] using h'
  let p (c : V → ℝ) (i : V) := if (2:ℝ)⁻¹ ≤ d i then c i else 0
  let m (i : V) : ℝ := if (2:ℝ)⁻¹ ≤ d i then 1 else 0
  let P := U * diagonal m * Uᵀ
  have hP (c : V → ℝ) : P *ᵥ (U *ᵥ c) = U *ᵥ p c := by
    unfold P
    rw [mulVec_mulVec, Matrix.mul_assoc _ Uᵀ U, hu, mul_one, ← mulVec_mulVec]
    congr 1
    funext i
    rw [mulVec_diagonal]
    by_cases hi : (2:ℝ)⁻¹ ≤ d i <;> simp [m,p,hi]
  refine ⟨P, ?_, ?_, ?_, ?_⟩
  · intro v
    obtain ⟨c,rfl⟩ := hsurj v
    rw [hP, hP]
    congr 1
    funext i
    by_cases hi : (2:ℝ)⁻¹ ≤ d i <;> simp [p,hi]
  · intro v hv
    obtain ⟨c,rfl⟩ := hsurj v
    rw [hm] at hv
    rw [hP]
    congr 1
    funext i
    by_cases hi : (2:ℝ)⁻¹ ≤ d i
    · simp [p,hi]
    · have hdi : d i * c i = c i := congrFun (hinj hv) i
      have hzero : (d i - 1) * c i = 0 := by linarith only [hdi]
      have hc := (mul_eq_zero.mp hzero).resolve_left (by linarith)
      simp [p,hc]
  · intro f
    obtain ⟨c,rfl⟩ := hsurj f
    rw [hP, ← mulVec_sub, hq, hq, hq, hiso]
    constructor
    · rw [← sum_add_distrib]
      apply sum_congr rfl
      intro i _
      by_cases hi : (2:ℝ)⁻¹ ≤ d i <;> simp [p, hi]
    · rw [dotProduct, mul_sum]
      apply sum_le_sum
      intro i _
      by_cases hi : (2:ℝ)⁻¹ ≤ d i
      · simp [p,hi]
      · simp only [Pi.sub_apply, p, ite_eq_right hi, sub_zero, ← sq]
        rw [← mul_assoc]
        exact le_mul_of_one_le_left (sq_nonneg _) (by linarith)
  · intro g hg
    obtain ⟨c,rfl⟩ := hsurj g
    rw [hP] at hg
    let w : V → ℝ := fun i => p c i / (d i)^k
    refine ⟨U *ᵥ w, ?_, ?_⟩
    · rw [hpow, ← hg]
      congr 1
      funext i
      by_cases hi : (2:ℝ)⁻¹ ≤ d i
      · have hdi : 0 < d i := by linarith
        exact mul_div_cancel₀ _ (pow_ne_zero k hdi.ne')
      · simp [w,p,hi]
    · rw [← hg, hiso, hiso, dotProduct, dotProduct, mul_sum]
      apply sum_le_sum
      intro i _
      simp only [← sq, w]
      by_cases hi : (2:ℝ)⁻¹ ≤ d i
      · exact inverse_bound _ _ (by simpa using hi) k
      · simp [p,hi]

#print axioms eigen_split_map
end
end Erdos585.Bands
