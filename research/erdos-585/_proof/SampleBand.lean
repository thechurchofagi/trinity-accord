/- Apache-2.0. Uniform spectral subspace for inverse-degree sampling.
   The cutoff is below the smallest retained probability divided by three. -/
import RepairJoint

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]

structure Band (G : SimpleGraph V) [DecidableRel G.Adj] (L : (V → ℝ) → V → ℝ) : Prop where
  lin : ∀ f g (a:ℝ), L (f - a • g) = L f - a • L g
  closed : ∀ f, ∃ g, normAdj G *ᵥ scale G (L f) = scale G (L g)
  high : ∀ w : V → ℝ, (∀ f, scale G w ⬝ᵥ scale G (L f) = 0) →
    scale G w ⬝ᵥ (normAdj G *ᵥ scale G w) ≤ 1/12 * (scale G w ⬝ᵥ scale G w)

private lemma sample_inverse_bound (t x : ℝ) (ht : 1/12 ≤ t) (k : ℕ) :
    (x / t^k)^2 ≤ (144:ℝ)^k * x^2 := by
  have ht' : 0 < t := by linarith
  rw [div_pow, div_le_iff₀ (by positivity)]
  have h1 : 1 ≤ 144 * t^2 := by
    have h := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 1/12) ht 2
    linarith only [h]
  calc
    _ ≤ (144 * t^2)^k * x^2 := le_mul_of_one_le_left (sq_nonneg _) (one_le_pow₀ h1)
    _ = _ := by rw [mul_pow, ← pow_mul, Nat.mul_comm 2 k, pow_mul]; ring

private lemma sample_projection (A : Matrix V V ℝ) (hA : Aᵀ=A) :
    ∃ P : Matrix V V ℝ, (∀ v, P *ᵥ (P *ᵥ v) = P *ᵥ v) ∧
      (∀ v, A *ᵥ v = v → P *ᵥ v = v) ∧
      (∀ v, A *ᵥ (P *ᵥ v) = P *ᵥ (A *ᵥ v)) ∧
      (∀ v, (∀ z, v ⬝ᵥ (P *ᵥ z) = 0) → v ⬝ᵥ (A *ᵥ v) ≤ 1/12 * (v ⬝ᵥ v)) ∧
      ∀ k : ℕ, ∀ g, P *ᵥ g = g → ∃ w, (A^k) *ᵥ w = g ∧ w ⬝ᵥ w ≤ (144:ℝ)^k * (g ⬝ᵥ g) := by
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
  have hsurj (v : V → ℝ) : ∃ c, v = U *ᵥ c :=
    ⟨Uᵀ *ᵥ v, by rw [mulVec_mulVec, hu', one_mulVec]⟩
  have hinj : Function.Injective (fun v => U *ᵥ v) := by
    intro v w h
    have h' := congrArg (Uᵀ *ᵥ ·) h
    simpa only [mulVec_mulVec,hu,one_mulVec] using h'
  let p (c : V → ℝ) (i : V) := if (12:ℝ)⁻¹ ≤ d i then c i else 0
  let m (i : V) : ℝ := if (12:ℝ)⁻¹ ≤ d i then 1 else 0
  let P := U * diagonal m * Uᵀ
  have hP (c : V → ℝ) : P *ᵥ (U *ᵥ c) = U *ᵥ p c := by
    unfold P
    rw [mulVec_mulVec, Matrix.mul_assoc _ Uᵀ U, hu, mul_one, ← mulVec_mulVec]
    congr 1
    funext i
    rw [mulVec_diagonal]
    by_cases hi : (12:ℝ)⁻¹ ≤ d i <;> simp [m,p,hi]
  refine ⟨P, ?_, ?_, ?_, ?_, ?_⟩
  · intro v
    obtain ⟨c,rfl⟩ := hsurj v
    rw [hP, hP]
    congr 1
    funext i
    by_cases hi : (12:ℝ)⁻¹ ≤ d i <;> simp [p,hi]
  · intro v hv
    obtain ⟨c,rfl⟩ := hsurj v
    rw [hm] at hv
    rw [hP]
    congr 1
    funext i
    by_cases hi : (12:ℝ)⁻¹ ≤ d i
    · simp [p,hi]
    · have hdi : d i * c i = c i := congrFun (hinj hv) i
      have hzero : (d i - 1) * c i = 0 := by linarith only [hdi]
      have hc := (mul_eq_zero.mp hzero).resolve_left (by linarith)
      simp [p,hc]
  · intro v
    obtain ⟨c,rfl⟩ := hsurj v
    rw [hP,hm,hm,hP]
    congr 1
    funext i
    by_cases hi : (12:ℝ)⁻¹ ≤ d i <;> simp [p,hi]
  · intro v hv
    obtain ⟨c,rfl⟩ := hsurj v
    rw [hm,hiso,hiso,dotProduct,dotProduct,mul_sum]
    apply sum_le_sum
    intro i _
    by_cases hi : (12:ℝ)⁻¹ ≤ d i
    · have h := hv (U *ᵥ Pi.single i 1)
      have hpi : p (Pi.single i 1) = Pi.single i 1 := by
        funext j
        by_cases hji : j = i
        · subst j
          simp [p,hi]
        · simp [p,Pi.single_eq_of_ne hji]
      rw [hP,hpi,hiso,dotProduct_single_one] at h
      simp [h]
    · rw [show c i * (d i * c i) = d i * (c i * c i) by ring]
      exact mul_le_mul_of_nonneg_right (by simpa using le_of_not_ge hi) (mul_self_nonneg _)
  · intro k g hg
    obtain ⟨c,rfl⟩ := hsurj g
    rw [hP] at hg
    let w : V → ℝ := fun i => p c i / (d i)^k
    refine ⟨U *ᵥ w, ?_, ?_⟩
    · rw [hpow, ← hg]
      congr 1
      funext i
      by_cases hi : (12:ℝ)⁻¹ ≤ d i
      · have hdi : 0 < d i := by linarith
        exact mul_div_cancel₀ _ (pow_ne_zero k hdi.ne')
      · simp [w,p,hi]
    · rw [← hg, hiso, hiso, dotProduct, dotProduct, mul_sum]
      apply sum_le_sum
      intro i _
      simp only [← sq, w]
      by_cases hi : (12:ℝ)⁻¹ ≤ d i
      · exact sample_inverse_bound _ _ (by simpa using hi) k
      · simp [p,hi]

theorem get_band (G : SimpleGraph V) [DecidableRel G.Adj] (hd : ∀ v, 0 < G.degree v) :
    ∃ L, Band G L ∧ ∀ k : ℕ, ∀ f, ∀ a : ℝ, ∃ w, (normAdj G ^ k) *ᵥ w = scale G (fun v => L f v - a) ∧
      w ⬝ᵥ w ≤ (144:ℝ)^k * (scale G (fun v => L f v - a) ⬝ᵥ scale G (fun v => L f v - a)) := by
  have hs := (norm_adj_bounded G 1 (by norm_num)
    (fun v => by exact_mod_cast (show 1 ≤ G.degree v from hd v))).1
  obtain ⟨P,hid,hfix,hcomm,hhi,hinv⟩ := sample_projection _ hs
  let J := fun (f : V → ℝ) v => f v / Real.sqrt (G.degree v:ℝ)
  have hj (f : V → ℝ) : scale G (J f) = f := by
    funext v
    exact mul_div_cancel₀ _ (Real.sqrt_pos.mpr (show 0 < (G.degree v:ℝ) by exact_mod_cast hd v)).ne'
  let L := fun f => J (P *ᵥ scale G f)
  have hL (f : V → ℝ) : scale G (L f) = P *ᵥ scale G f := hj _
  refine ⟨L,⟨?_,?_,?_⟩,?_⟩
  · intro f g a
    have hm : scale G (f - a • g) = scale G f - a • scale G g := by
      funext i
      simp only [scale,Pi.sub_apply,Pi.smul_apply,smul_eq_mul]
      ring
    funext i
    simp only [L,J,hm,mulVec_sub,Matrix.mulVec_smul,
      Pi.sub_apply,Pi.smul_apply,smul_eq_mul]
    ring
  · intro f
    refine ⟨J (normAdj G *ᵥ scale G f),?_⟩
    rw [hL,hL,hj,hcomm]
  · intro w hw
    apply hhi
    intro z
    have h := hw (J z)
    rw [hL,hj] at h
    exact h
  · intro k f a
    apply hinv
    have h : scale G (fun v => L f v - a) = scale G (L f) - scale G (fun _ => a) := by
      funext i
      simp only [scale,Pi.sub_apply,mul_sub]
    rw [h,hL,mulVec_sub,hid,hfix _ (norm_constant G hd a)]

#print axioms get_band
end
end Erdos585.Common
