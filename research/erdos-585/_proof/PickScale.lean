/- Apache-2.0. Fix the number of bisections before increasing the
   degree. The exponent margin 1/40 - 1/48 pays all accumulated errors. -/
import OrderWeave
namespace Erdos585.Pick
open Filter
noncomputable section

def Steps (d : ℝ) (n : ℕ) (ε : ℝ) :=
  2^6000 ≤ d/2^n ∧ 2*d ≤ (d/2^n)^2 ∧ 0 < ε ∧ 4^n*ε ≤ 1/8 ∧
  d^(-(1:ℝ)/40) ≤ ε/4 ∧ (d/2^n)^(-(1:ℝ)/16) ≤ ε ∧
  4^n*ε ≤ (d/2^n)^(-(1:ℝ)/48)/2

private lemma steps_rate {D : ℝ} {n : ℕ} (h₁ : 1 ≤ D)
    (h : (8*4^n)^240 ≤ D) :
    4^n*(4*D^(-(1:ℝ)/40)) ≤ D^(-(1:ℝ)/48)/2 ∧ D^(-(1:ℝ)/48)/2 ≤ 1/8 := by
  have hp := zero_lt_one.trans_le h₁
  have hx : 8*4^n ≤ D^((1:ℝ)/240) := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) h (by norm_num : (0:ℝ) ≤ 1/240))
    rw [← Real.rpow_natCast_mul (by positivity)]
    norm_num
  have hy : 4 ≤ D^((1:ℝ)/48) := by
    refine le_trans ?_ (hx.trans (Real.rpow_le_rpow_of_exponent_le h₁ (by norm_num)))
    linarith only [one_le_pow₀ (by norm_num : (1:ℝ) ≤ 4) (n:=n)]
  constructor
  · have ht := mul_le_mul_of_nonneg_right hx
      (show (0:ℝ) ≤ D^(-(1:ℝ)/40) by positivity)
    rw [← Real.rpow_add hp,show (1:ℝ)/240 + -1/40 = -1/48 by norm_num] at ht
    linarith only [ht]
  · rw [neg_div,Real.rpow_neg hp.le,← one_div]
    linarith only [one_div_le_one_div_of_le (by norm_num : (0:ℝ) < 4) hy]

private lemma steps_of_large {d : ℝ} {n : ℕ} (hD : 2^6000 ≤ d/2^n)
    (h : (8*4^n)^240 ≤ d/2^n) (h₂ : 2*2^n ≤ d/2^n) : ∃ ε, Steps d n ε := by
  let D := d / 2^n
  have h₁ : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hD
  have hp := zero_lt_one.trans_le h₁
  have hd : D * 2^n = d := div_mul_cancel₀ _ (by positivity)
  have hle : D ≤ d := (le_mul_of_one_le_right hp.le (one_le_pow₀ (by norm_num))).trans_eq hd
  obtain ⟨ha,hb⟩ := steps_rate h₁ h
  refine ⟨4*D^(-(1:ℝ)/40),hD,?_,by positivity,ha.trans hb,?_,?_,ha⟩
  · change 2*d ≤ D^2
    rw [sq,← hd,mul_left_comm]
    exact mul_le_mul_of_nonneg_left h₂ hp.le
  · rw [mul_div_cancel_left₀ _ (by norm_num : (4:ℝ) ≠ 0)]
    exact Real.rpow_le_rpow_of_nonpos hp hle (by norm_num)
  · exact (Real.rpow_le_rpow_of_exponent_le h₁ (by norm_num : -(1:ℝ)/16 ≤ -1/40)).trans
      (le_mul_of_one_le_left (by positivity) (by norm_num))

lemma steps_large (n : ℕ) : ∀ᶠ k : ℕ in atTop, 2^400 ≤ (9*(k:ℝ)) ∧
    (144:ℝ)^1000000 ≤ 9*(k:ℝ) ∧ ∃ ε, Steps (9*k) n ε := by
  have hd : Tendsto (fun k : ℕ => 9*(k:ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.const_mul_atTop (by norm_num)
  have hD := hd.atTop_div_const (by positivity : (0:ℝ) < 2^n)
  filter_upwards [hd.eventually_ge_atTop (2^400),hd.eventually_ge_atTop (144^1000000),
    hD.eventually_ge_atTop (2^6000),hD.eventually_ge_atTop ((8*4^n)^240),
    hD.eventually_ge_atTop (2*2^n)] with k h₁ h₂ h₃ h₄ h₅
  exact ⟨h₁,h₂,steps_of_large h₃ h₄ h₅⟩

lemma pick_n {η : ℝ} (he : 0 < η) :
    ∃ n : ℕ, 1/(2:ℝ)^n ≤ η/8 ∧ 2*((2:ℝ)/3)^n ≤ η/4 ∧
      ((3:ℝ)/8)^n ≤ (1/(2:ℝ)^n)/200000 := by
  have ht {r t : ℝ} (h : 0 ≤ r) (h' : r < 1) (hp : 0 < t) :
      ∀ᶠ n : ℕ in atTop, r^n ≤ t :=
    (tendsto_pow_atTop_nhds_zero_of_lt_one h h').eventually_le_const hp
  obtain ⟨n,h₁,h₂,h₃⟩ := ((ht (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num)
    (by positivity : (0:ℝ) < η/8)).and ((ht (by norm_num : (0:ℝ) ≤ 2/3)
    (by norm_num) (by positivity : (0:ℝ) < η/8)).and (ht
    (by norm_num : (0:ℝ) ≤ 3/4) (by norm_num) (by norm_num : (0:ℝ) < 1/200000)))).exists
  rw [div_pow,one_pow] at h₁
  refine ⟨n,h₁,by linarith only [h₂],?_⟩
  rw [show (3:ℝ)/8 = (3/4)*(1/2) by norm_num,mul_pow,div_pow (1:ℝ),one_pow]
  exact (mul_le_mul_of_nonneg_right h₃ (by positivity : (0:ℝ) ≤ 1/2^n)).trans_eq
    (by ring)

#print axioms steps_large
#print axioms pick_n
end
end Erdos585.Pick
