/- Apache-2.0. Uniform thresholds for the disjoint connections lemma. -/
import RoutePool
namespace Erdos585.Link
open Common Extra Finset Switching
noncomputable section

def radiusCost (d : ℝ) := 2000000 / Real.log d + 202

theorem girth_cost {d T : ℝ} {g : ℕ} (hd : 1 < d) (ht : Real.exp 1 ≤ T)
    (hg : radiusCost d * Real.log T ≤ (g:ℝ)) :
    2*(100*pairRadius d T)+2 ≤ g := by
  have ht₀ : 1 ≤ Real.log T := by
    simpa using Real.log_le_log (Real.exp_pos 1) ht
  have hd₀ := Real.log_pos hd
  have hh : (pairRadius d T:ℝ) < 10000 * Real.log T / Real.log d + 1 :=
    Nat.ceil_lt_add_one (div_nonneg (mul_nonneg (by norm_num) (zero_le_one.trans ht₀)) hd₀.le)
  unfold radiusCost at hg
  have hl : 2*(100*(pairRadius d T:ℝ))+2 ≤ (g:ℝ) := by
    rw [add_mul,div_mul_eq_mul_div] at hg
    rw [mul_div_assoc] at hh
    rw [mul_div_assoc] at hg
    linarith only [hh,hg,ht₀]
  exact_mod_cast hl

def floorDegree (δ D : ℝ) (n : ℕ) : ℝ :=
  max D (max (max (2^2000) ((32/δ)^16))
    (max ((4/tol n)^40) (max (((2:ℝ)^n)^2)
      (max (2^2000) ((1/tol n)^16) * 2^n))))

theorem floor_spec {d δ D : ℝ} {n : ℕ} (hd : floorDegree δ D n ≤ d) :
    D ≤ d ∧ max (2^2000) ((32/δ)^16) ≤ d ∧
    (4/tol n)^40 ≤ d ∧ ((2:ℝ)^n)^2 ≤ d ∧ 2^2000 ≤ d/2^n ∧
    (1/tol n)^16 ≤ d/2^n := by
  obtain ⟨hD,h⟩ := max_le_iff.mp hd
  obtain ⟨h₁,h⟩ := max_le_iff.mp h
  obtain ⟨h₂,h⟩ := max_le_iff.mp h
  obtain ⟨h₃,h₄⟩ := max_le_iff.mp h
  exact ⟨hD,h₁,h₂,h₃,max_le_iff.mp ((le_div_iff₀ (by positivity)).mpr h₄)⟩

#print axioms girth_cost
#print axioms floor_spec
end
end Erdos585.Link
