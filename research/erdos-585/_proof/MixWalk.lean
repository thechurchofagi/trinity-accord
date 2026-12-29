/- Apache-2.0. Pointwise mixing at every time above a common threshold.
   Masses need not have total one. Reversibility is not required. -/
import MixWalkDecay
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] [Nonempty I]
    {Q : Matrix I I ℝ} {μ : I → ℝ} {C : ℝ}

private lemma error_radius {N d : ℝ} (hn : 0 < N)
    (hd : (1/2:ℝ) * d^2 ≤ (32*N^2)⁻¹) : |d| ≤ 1/(4*N) := by
  have he : (32*N^2)⁻¹ = 1/2 * (1/(4*N))^2 := by field_simp; ring
  rw [he,← sq_abs d] at hd
  exact le_of_sq_le_sq (by linarith only [hd]) (by positivity)

omit [DecidableEq I] in
theorem stationary_bounds (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (y : I) :
    1/(2*(Fintype.card I:ℝ)) ≤ μ y / (∑ j, μ j) ∧
    μ y / (∑ j, μ j) ≤ 2/(Fintype.card I:ℝ) := by
  have hn : (0:ℝ) < Fintype.card I := by positivity
  obtain ⟨ha,hb⟩ := mass_bounds hm
  constructor
  · rw [div_le_div_iff₀ (by positivity) (mass_pos hm)]
    linarith only [hb,mul_le_mul_of_nonneg_right (hm y).1 hn.le]
  · rw [div_le_div_iff₀ (mass_pos hm) hn]
    linarith only [ha,mul_le_mul_of_nonneg_right (hm y).2 hn.le]

theorem lazy_mix (hq : ∀ i j, 0 ≤ Q i j) (hr : ∀ i, ∑ j, Q i j = 1)
    (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (hs : ∀ j, ∑ i, μ i * Q i j = μ j)
    (hc : 1 ≤ C) (hp : ∀ f : I → ℝ, ∃ a : ℝ, (∑ i, μ i*(f i-a)^2) ≤
      C * ∑ i, ∑ j, μ i * Q i j * (f i-f j)^2)
    {τ m : ℕ} (ht : 32*(Fintype.card I : ℝ)^2 ≤ Real.exp ((τ:ℝ)/(4*C)))
    (hl : τ ≤ m) (x y : I) :
    1/(4*(Fintype.card I:ℝ)) ≤ ((lazyQ Q)^m) x y ∧
    ((lazyQ Q)^m) x y ≤ 4/(Fintype.card I:ℝ) := by
  have hn : (0:ℝ) < Fintype.card I := by positivity
  have ht' : 32*(Fintype.card I : ℝ)^2 ≤ Real.exp ((m:ℝ)/(4*C)) := by
    apply ht.trans
    apply Real.exp_le_exp.mpr
    exact div_le_div_of_nonneg_right (Nat.cast_le.mpr hl) (by linarith only [hc])
  have hdev := deviation_bound hq hr hm hs hc hp y m
  rw [Real.exp_neg] at hdev
  have hpoint : (1/2:ℝ)*(deviation Q μ y m x)^2 ≤ (32*(Fintype.card I:ℝ)^2)⁻¹ := by
    apply le_trans (mul_le_mul_of_nonneg_right (hm x).1 (sq_nonneg _))
    apply le_trans _ (hdev.trans (inv_anti₀ (by positivity) ht'))
    exact single_le_sum (f:=fun i => μ i * (deviation Q μ y m i)^2)
      (fun i _ => mul_nonneg (by linarith only [(hm i).1]) (sq_nonneg _)) (mem_univ x)
  have h := error_radius hn hpoint
  rw [deviation,abs_le] at h
  obtain ⟨ha,hb⟩ := stationary_bounds hm y
  have h₁ : 1/(2*(Fintype.card I:ℝ)) = 2*(1/(4*(Fintype.card I:ℝ))) := by field_simp; ring
  have h₂ : 2/(Fintype.card I:ℝ) = 8*(1/(4*(Fintype.card I:ℝ))) := by field_simp; ring
  have h₃ : 4/(Fintype.card I:ℝ) = 16*(1/(4*(Fintype.card I:ℝ))) := by field_simp; ring
  constructor <;> linarith only [ha,hb,h.1,h.2,h₁,h₂,h₃,show 0 < 1/(4*(Fintype.card I:ℝ)) by positivity]

#print axioms lazy_mix
end
end Erdos585.Switching
