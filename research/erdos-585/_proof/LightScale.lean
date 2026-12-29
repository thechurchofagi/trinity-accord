/- Apache-2.0. Absorb the terminal contribution at the pairing radius. -/
import Lemma71
namespace Erdos585.Link
open Switching
noncomputable section

private lemma light_radius {d T : ℝ} {n : ℕ} (hn : 1000000 ≤ n) (hd : (144:ℝ)^n ≤ d) (ht : d ≤ T) :
    (144:ℝ)^(100*pairRadius d T) ≤ T^2 := by
  have hd₁ : 1 < d := (one_lt_pow₀ (by norm_num : (1:ℝ) < 144)
    (by omega : n ≠ 0)).trans_le hd
  have ht₁ := hd₁.trans_le ht
  have ht₀ := zero_lt_one.trans ht₁
  have hld := Real.log_pos hd₁
  have hlt := Real.log_pos ht₁
  have hlo := Real.log_le_log (pow_pos (by norm_num : (0:ℝ) < 144) _) hd
  rw [Real.log_pow] at hlo
  have hn' : (1000000:ℝ) ≤ n := by exact_mod_cast hn
  have hld' := (mul_le_mul_of_nonneg_right hn'
    (Real.log_nonneg (by norm_num : (1:ℝ) ≤ 144))).trans hlo
  have hhi := Real.log_le_log (zero_lt_one.trans hd₁) ht
  have hu : (pairRadius d T:ℝ) < 10000 * Real.log T / Real.log d + 1 :=
    Nat.ceil_lt_add_one (by positivity)
  have hs := (lt_div_iff₀ hld).mp (show (pairRadius d T:ℝ)-1 < 10000*Real.log T / Real.log d
    by linarith only [hu])
  apply (Real.log_le_log_iff (by positivity) (by positivity)).mp
  rw [Real.log_pow,Real.log_pow]
  push_cast
  linarith only [hs,hhi,hlt,
    mul_le_mul_of_nonneg_right hld' (Nat.cast_nonneg (α:=ℝ) (pairRadius d T))]

theorem light_cost {η C d T : ℝ} (he : 0 < η) (hc : 0 < C)
    (hd : (144:ℝ)^1000000 ≤ d) (ht : d ≤ T) (hb : 16*C/η ≤ T) :
    4*(2/T^10)*(144:ℝ)^(100*pairRadius d T)*(C*T^2) ≤ η/2 := by
  have ht₁ : 1 ≤ T := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 144)).trans (hd.trans ht)
  have ht₀ := zero_lt_one.trans_le ht₁
  refine (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (light_radius le_rfl hd ht) (by positivity : 0 ≤ 4*(2/T^10)))
    (by positivity : 0 ≤ C*T^2)).trans ?_
  have hs := ((div_le_iff₀ he).mp hb).trans (mul_le_mul_of_nonneg_right
    (le_self_pow₀ ht₁ (by decide : (6:ℕ) ≠ 0)) he.le)
  field_simp
  linarith only [hs]

#print axioms light_cost
end
end Erdos585.Link
