/- Apache-2.0. Scalar union bound for the choice of compulsory cuts. -/
import PairCover

namespace Erdos585.Switching
variable {u s A L : ℕ} {T K δ m : ℝ}

private lemma cover_test_count (hK : 16 ≤ K) (hT : 2 ≤ T) (hs : T^2 ≤ (s:ℝ)) :
    2*Real.exp T < K^s := by
  have he : Real.exp 1 ≤ K := by
    have h := Real.exp_bound' (show (0:ℝ) ≤ 1 by norm_num) le_rfl (by decide : 0 < 1)
    norm_num at h
    linarith only [h,hK]
  calc
    _ ≤ Real.exp 1 * Real.exp T :=
      mul_le_mul_of_nonneg_right (by linarith only [Real.add_one_le_exp 1]) (Real.exp_pos _).le
    _ < Real.exp ((s:ℝ)*1) := by
      rw [← Real.exp_add,Real.exp_lt_exp]
      nlinarith only [hT,hs,sq_nonneg (T-2)]
    _ ≤ K^s := by
      rw [Real.exp_natCast_mul]
      exact pow_le_pow_left₀ (Real.exp_pos _).le he _

theorem cover_risk_ratio (hK : 16 ≤ K) (hA : (A:ℝ)^u ≤ K^2)
    (hδ : 0 ≤ δ) (hd : δ^(2*u) ≤ 1/K) (hL : (L:ℝ) ≤ 2*K^500000) :
    forceRisk (4*L) A (4002*u) (10000000000*u) δ / (1/K^100000000) ≤ 1/K := by
  have hk : 1 ≤ K := by linarith only [hK]
  have hk' : 0 < K := by linarith only [hK]
  have hN : ((4*L+1:ℕ):ℝ) ≤ K^500001 := by
    push_cast
    rw [pow_succ]
    linarith only [hL,one_le_pow₀ hk (n:=500000),
      mul_le_mul_of_nonneg_left hK (pow_nonneg hk'.le 500000)]
  have ha : (A:ℝ)^(4002*u) ≤ K^8004 := by
    rw [Nat.mul_comm 4002 u,pow_mul,show (8004:ℕ) = 2*4002 by decide,pow_mul K]
    exact pow_le_pow_left₀ (by positivity) hA _
  have hd' : δ^(10000000000*u) ≤ 1/K^5000000000 := by
    rw [show 10000000000*u = 2*u*5000000000 by omega,pow_mul]
    exact (pow_le_pow_left₀ (by positivity) hd 5000000000).trans
      (by rw [div_pow,one_pow])
  apply (div_le_iff₀ (by positivity : 0 < 1/K^100000000)).mpr
  calc
    _ ≤ K^500001 * K^8004 * (1/K^5000000000) := by
      unfold forceRisk
      rw [Nat.cast_mul,Nat.cast_pow]
      exact mul_le_mul (mul_le_mul hN ha (by positivity) (by positivity)) hd'
        (by positivity) (by positivity)
    _ ≤ 1/K * (1/K^100000000) := by
      rw [← pow_add,← mul_div_assoc,mul_one,div_mul_div_comm,one_mul,← pow_succ',
        div_le_div_iff₀ (by positivity) (by positivity),← pow_add,one_mul]
      exact pow_le_pow_right₀ hk (by decide)

theorem cover_risk (hK : 16 ≤ K) (hT : 2 ≤ T) (_hu : 0 < u) (hs : T^2 ≤ (s:ℝ))
    (hA : (A:ℝ)^u ≤ K^2) (hδ : 0 ≤ δ) (hd : δ^(2*u) ≤ 1/K)
    (hm : 0 ≤ m) (hm' : m ≤ 2*Real.exp T) (hL : (L:ℝ) ≤ 2*K^500000) :
    m*(forceRisk (4*L) A (4002*u) (10000000000*u) δ/(1/K^100000000))^s < 1 := by
  have hk : 0 < K := by linarith only [hK]
  apply lt_of_le_of_lt (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (by unfold forceRisk; positivity) (cover_risk_ratio hK hA hδ hd hL) s) hm)
  rw [div_pow,one_pow,← mul_div_assoc,mul_one,div_lt_one (by positivity)]
  exact hm'.trans_lt (cover_test_count hK hT hs)

#print axioms cover_risk_ratio
#print axioms cover_risk
end Erdos585.Switching
