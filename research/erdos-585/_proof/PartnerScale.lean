/- Apache-2.0. The reference degree d determines the exposure radius.
   The actual degree D can be smaller than d by a fixed factor. -/
import PairTreeScale
namespace Erdos585.Switching
noncomputable section
variable {d D T C : ℝ}

theorem half_radius (hd : 16 ≤ d) (hdT : d ≤ T) :
    1 ≤ pairRadius d T / 2 ∧ T^28 ≤ d^(pairRadius d T / 2) := by
  have ht : 0 < T := by linarith
  have hd' : 0 < d := by linarith
  have hlog : 0 < Real.log d := Real.log_pos (by linarith)
  have hl := Real.log_le_log hd' hdT
  have hh : 10000 * Real.log T ≤ (pairRadius d T:ℝ) * Real.log d :=
    (div_le_iff₀ hlog).mp (Nat.le_ceil _)
  have h1 : 2 ≤ pairRadius d T := by
    by_contra! h
    have hb : (pairRadius d T:ℝ) < 2 := by exact_mod_cast h
    linarith [mul_lt_mul_of_pos_right hb hlog]
  refine ⟨by omega,?_⟩
  apply (Real.log_le_log_iff (by positivity) (by positivity)).mp
  rw [Real.log_pow,Real.log_pow]
  have h2 : (pairRadius d T:ℝ) ≤ 3 * (↑(pairRadius d T / 2) : ℝ) := by
    exact_mod_cast (show pairRadius d T ≤ 3*(pairRadius d T/2) by omega)
  push_cast
  linarith only [hh,hl,hlog,mul_le_mul_of_nonneg_right h2 hlog.le]

theorem partner_decay (hd : 16 ≤ d) (hD : 0 < D) (hcomp : 16*d ≤ D^2) (hdT : d ≤ T) :
    (4/D)^(pairRadius d T / 2) ≤ 1/(T^14) := by
  have ht : 0 < T := by linarith
  have hd' : 0 < d := by linarith
  have ha : (4/D)^2 ≤ 1/d := by
    rw [div_pow,div_le_div_iff₀ (by positivity) hd']
    linarith only [hcomp]
  have hu := (half_radius hd hdT).2
  have h₁ := pow_le_pow_left₀ (by positivity) ha (pairRadius d T / 2)
  rw [← pow_mul,Nat.mul_comm, pow_mul,div_pow (1:ℝ) d,one_pow] at h₁
  have h₂ : (T^14)^2 ≤ d^(pairRadius d T / 2) := by rw [← pow_mul]; exact hu
  have h₃ := h₁.trans (one_div_le_one_div_of_le (by positivity) h₂)
  apply le_of_sq_le_sq _ (by positivity)
  rw [div_pow (1:ℝ) (T^14),one_pow]
  exact h₃

theorem partner_cost {D : ℝ} (hdT : d ≤ T) (hd : 16 ≤ d) (hD : 0 < D) (hcomp : 16*d ≤ D^2) (hT : 10^16 ≤ T)
    (hu : (pairRadius d T:ℝ) ≤ 20001*T) (ht : (pairSteps C T : ℝ) ≤ T^4) :
    (5*(pairSteps C T:ℝ))^3 * (1000*(↑(pairRadius d T / 2):ℝ)+1000)*(4/D)^(pairRadius d T / 2) ≤
    1/100000 := by
  have htp : 0 < T := by linarith only [hT]
  have hd' : 0 < d := by linarith only [hd]
  have h₁ : 5*(pairSteps C T:ℝ) ≤ 5*T^4 := by linarith only [ht]
  have hhalf : (↑(pairRadius d T / 2):ℝ) ≤ pairRadius d T :=
    Nat.cast_le.mpr (Nat.div_le_self _ _)
  have h₂ : 1000*(↑(pairRadius d T / 2):ℝ)+1000 ≤ 20002000*T := by linarith only [hu,hT,hhalf]
  calc
    _ ≤ (5*T^4)^3 * (20002000*T) * (1/(T^14)) :=
      mul_le_mul (mul_le_mul (pow_le_pow_left₀ (by positivity) h₁ 3) h₂
        (by positivity) (by positivity))
        (partner_decay hd hD hcomp hdT) (by positivity) (by positivity)
    _ ≤ _ := by
      rw [← mul_div_assoc,mul_one,div_le_iff₀ (by positivity : 0 < T^14)]
      linarith only [mul_le_mul_of_nonneg_right hT (by positivity : 0 ≤ T^13),
        (by positivity : 0 ≤ T^13)]


#print axioms partner_decay
#print axioms partner_cost
end
end Erdos585.Switching
