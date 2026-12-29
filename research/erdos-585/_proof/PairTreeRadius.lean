/- Apache-2.0. Explicit scales for the alternating matching walk. -/
import PairTreeSum
namespace Erdos585.Switching
noncomputable section

def pairRadius (d T : ℝ) := ⌈10000 * Real.log T / Real.log d⌉₊
def pairSteps (C T : ℝ) := ⌈160*C*T^3⌉₊

variable {d C T : ℝ}
private lemma log_half (hx : 2 ≤ T) : 1/2 ≤ Real.log T := by
  apply le_trans _ (Real.log_le_log (by norm_num) hx)
  have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<(2:ℝ)⁻¹)
  rw [Real.log_inv] at h
  norm_num at h
  linarith only [h]

theorem pair_radius_lower (hd : 2 ≤ d) (hT : 2 ≤ T) :
    T^(10000:ℕ) ≤ d^pairRadius d T := by
  have hd' : 0 < d := by linarith only [hd]
  have hT' : 0 < T := by linarith only [hT]
  apply (Real.log_le_log_iff (by positivity) (by positivity)).mp
  rw [Real.log_pow,Real.log_pow]
  have hdp : 0 < Real.log d := by linarith only [log_half hd]
  exact (div_le_iff₀ hdp).mp (by simpa [pairRadius] using
    (Nat.le_ceil (10000 * Real.log T / Real.log d)))

theorem pair_radius_decay (hd : 16 ≤ d) (hT : 2 ≤ T) :
    (4/d)^pairRadius d T ≤ 1/(T^14) := by
  have hd' : 0 < d := by linarith only [hd]
  have hT' : 0 < T := by linarith only [hT]
  apply (Real.log_le_log_iff (by positivity) (by positivity)).mp
  rw [Real.log_pow,Real.log_div (by norm_num) hd'.ne',
    Real.log_div one_ne_zero (by positivity),Real.log_one,Real.log_pow]
  have hlog : 2 * Real.log 4 ≤ Real.log d := by
    have h := Real.log_le_log (by norm_num : (0:ℝ)<4^2) ((by norm_num : (4:ℝ)^2 ≤ 16).trans hd)
    rw [Real.log_pow] at h
    simpa using h
  have hdp : 0 < Real.log d := by linarith only [log_half (show 2 ≤ d by linarith only [hd])]
  have hlo := (div_le_iff₀ hdp).mp (Nat.le_ceil (10000 * Real.log T / Real.log d))
  change 10000 * Real.log T ≤ (pairRadius d T:ℝ) * Real.log d at hlo
  push_cast
  linarith only [hlo,mul_le_mul_of_nonneg_left hlog (Nat.cast_nonneg (α:=ℝ) (pairRadius d T)),
    log_half hT]

theorem pair_radius_size (hd : 2 ≤ d) (hT : 2 ≤ T) {g : ℕ}
    (hg : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    1 ≤ pairRadius d T ∧ 4*pairRadius d T + 4 ≤ g ∧ (pairRadius d T : ℝ) ≤ 20001*T := by
  have hdp : 0 < Real.log d := by linarith only [log_half hd]
  have htp : 0 < Real.log T := by linarith only [log_half hT]
  have hT' : 0 < T := by linarith only [hT]
  have hv : 0 < 10000 * Real.log T / Real.log d := by positivity
  have hl : (pairRadius d T:ℝ) < 10000 * Real.log T / Real.log d + 1 :=
    Nat.ceil_lt_add_one hv.le
  refine ⟨Nat.ceil_pos.mpr hv,?_,?_⟩
  · rw [show (40000/Real.log d + 16) * Real.log T =
        4*(10000*Real.log T/Real.log d) + 16*Real.log T by ring] at hg
    have h : (4:ℝ)*pairRadius d T+4 ≤ g := by linarith only [hl,hg,log_half hT]
    exact_mod_cast h
  · have hb : 10000 * Real.log T / Real.log d ≤ 20000 * T := by
      rw [div_le_iff₀ hdp]
      linarith only [Real.log_le_sub_one_of_pos hT',mul_le_mul_of_nonneg_left (log_half hd) hT'.le]
    linarith only [hl,hb,hT]

#print axioms pair_radius_lower
#print axioms pair_radius_decay
#print axioms pair_radius_size
end
end Erdos585.Switching
