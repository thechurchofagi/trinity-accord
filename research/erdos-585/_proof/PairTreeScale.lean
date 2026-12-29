/- Apache-2.0. Enough mixing time for all graphs of size at most exp T
   while retaining simultaneous control of the two exposure sums. -/
import PairTreeRadius

namespace Erdos585.Switching
noncomputable section
variable {d C T : ℝ}

theorem pair_steps_size (hc : 0 < C) (hT : 4 ≤ T) (hl : 160*C+1 ≤ T) (hb : 1/C ≤ T) :
    1 ≤ pairSteps C T ∧ 1 ≤ 4*(C*T^2) ∧
    32*(Real.exp T)^2 ≤ Real.exp ((pairSteps C T:ℝ)/(4*(4*(C*T^2)))) ∧
    (pairSteps C T : ℝ) ≤ T^4 := by
  have htp : 0 < T := by linarith only [hT]
  have ht : 1 ≤ T := by linarith only [hT]
  have hl' : 160*C*T^3 ≤ (pairSteps C T:ℝ) := Nat.le_ceil _
  refine ⟨Nat.ceil_pos.mpr (by positivity),?_,?_,?_⟩
  · have h₁ := (div_le_iff₀ hc).mp hb
    linarith only [ht,mul_le_mul_of_nonneg_right h₁ htp.le]
  · calc
      _ ≤ Real.exp (8*T) * (Real.exp T)^2 :=
        mul_le_mul_of_nonneg_right
          ((show 32 ≤ 8*T+1 by linarith only [hT]).trans (Real.add_one_le_exp _))
          (sq_nonneg _)
      _ = Real.exp (10*T) := by rw [← Real.exp_natCast_mul,← Real.exp_add]; push_cast; ring_nf
      _ ≤ _ := Real.exp_le_exp.mpr ((le_div_iff₀ (by positivity : 0 < 4*(4*(C*T^2)))).mpr
        (by linarith only [hl']))
  · have h : (pairSteps C T:ℝ) < 160*C*T^3+1 := Nat.ceil_lt_add_one (by positivity)
    linarith only [h,one_le_pow₀ ht (n:=3),mul_le_mul_of_nonneg_right hl (by positivity : 0 ≤ T^3)]

theorem pair_scale_cost (hd : 16 ≤ d) (hT : 10^16 ≤ T)
    (hu : (pairRadius d T:ℝ) ≤ 20001*T) (ht : (pairSteps C T : ℝ) ≤ T^4) :
    (5*(pairSteps C T:ℝ))^3 * (1000*(pairRadius d T:ℝ)+1000)*(4/d)^pairRadius d T ≤
    1/100000 := by
  have htp : 0 < T := by linarith only [hT]
  have hd' : 0 < d := by linarith only [hd]
  have h₁ : 5*(pairSteps C T:ℝ) ≤ 5*T^4 := by linarith only [ht]
  have h₂ : 1000*(pairRadius d T:ℝ)+1000 ≤ 20002000*T := by linarith only [hu,hT]
  calc
    _ ≤ (5*T^4)^3 * (20002000*T) * (1/(T^14)) :=
      mul_le_mul (mul_le_mul (pow_le_pow_left₀ (by positivity) h₁ 3) h₂
        (by positivity) (by positivity))
        (pair_radius_decay hd (by linarith only [hT])) (by positivity) (by positivity)
    _ ≤ _ := by
      rw [← mul_div_assoc,mul_one,div_le_iff₀ (by positivity : 0 < T^14)]
      linarith only [mul_le_mul_of_nonneg_right hT (by positivity : 0 ≤ T^13),
        (by positivity : 0 ≤ T^13)]

theorem pair_scale_explicit (hd : 16 ≤ d) (hc : 0 < C)
    (hT : max (10^16) (max (160*C+1) (1/C)) ≤ T) (g : ℕ)
    (hg : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    let u := pairRadius d T
    let t := pairSteps C T
    1 ≤ u ∧ 1 ≤ t ∧ 4*u+4 ≤ g ∧ 1 ≤ 4*(C*T^2) ∧
    32*(Real.exp T)^2 ≤ Real.exp ((t:ℝ)/(4*(4*(C*T^2)))) ∧
    (5*(t:ℝ))^3 * (1000*(u:ℝ)+1000)*(4/d)^u ≤ 1/100000 := by
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hT
  obtain ⟨hl,hb⟩ := max_le_iff.mp h₂
  obtain ⟨hu,hg',hn⟩ := pair_radius_size (by linarith only [hd]) (by linarith only [h₁]) hg
  obtain ⟨ht,hm,he,ht'⟩ := pair_steps_size hc (by linarith only [h₁]) hl hb
  exact ⟨hu,ht,hg',hm,he,pair_scale_cost hd h₁ hn ht'⟩

theorem pair_scale (hd : 16 ≤ d) (hc : 0 < C) :
    ∃ B L : ℝ, 0 < B ∧ 1 ≤ L ∧ ∀ T : ℝ, L ≤ T →
    ∀ g : ℕ, B * Real.log T ≤ (g:ℝ) → ∃ u t : ℕ,
    1 ≤ u ∧ 1 ≤ t ∧ 4*u+4 ≤ g ∧ 1 ≤ 4*(C*T^2) ∧
    32*(Real.exp T)^2 ≤ Real.exp ((t:ℝ)/(4*(4*(C*T^2)))) ∧
    (5*(t:ℝ))^3 * (1000*(u:ℝ)+1000)*(4/d)^u ≤ 1/100000 := by
  have hdp : 0 < Real.log d := Real.log_pos (by linarith only [hd])
  exact ⟨40000/Real.log d + 16,max (10^16) (max (160*C+1) (1/C)),by positivity,
    (by norm_num : (1:ℝ) ≤ 10^16).trans (le_max_left ..),
    fun T hT g hg => ⟨pairRadius d T,pairSteps C T,pair_scale_explicit hd hc hT g hg⟩⟩

#print axioms pair_steps_size
#print axioms pair_scale_cost
#print axioms pair_scale_explicit
#print axioms pair_scale
end
end Erdos585.Switching
