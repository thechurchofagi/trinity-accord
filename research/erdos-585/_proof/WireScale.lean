/- Apache-2.0. Uniform numeric bounds for packing and thinning cycles. -/
import WireSize
import WireSelect
namespace Erdos585.Wiring
open Finset
noncomputable section
variable {K T d : ℝ} {s N : ℕ}

def radius (T : ℝ) := ⌈4*T⌉₊
def width (K : ℝ) := ⌈2*K^6⌉₊

theorem rank_radius (ht : 2 ≤ T) (hn : (N:ℝ) ≤ Real.exp T) :
    N < 2 ^ (radius T) ∧ ((2 * radius T + 2:ℕ):ℝ) ≤ 12*T := by
  have h₁ : 1/2 ≤ Real.log 2 := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<(2:ℝ)⁻¹)
    rw [Real.log_inv] at h
    norm_num at h
    linarith only [h]
  have hr : 4*T ≤ (radius T:ℝ) := Nat.le_ceil _
  have ht₁ : 0 < T := by linarith only [ht]
  constructor
  · have ha : T < Real.log ((2:ℝ)^(radius T)) := by
      rw [Real.log_pow]
      linarith only [ht₁,hr,mul_le_mul_of_nonneg_left h₁ (Nat.cast_nonneg (α:=ℝ) (radius T))]
    have he := Real.exp_lt_exp.mpr ha
    rw [Real.exp_log (by positivity)] at he
    exact_mod_cast hn.trans_lt he
  · have hh : (radius T:ℝ) < 4*T+1 := Nat.ceil_lt_add_one (by positivity)
    push_cast
    linarith only [hh,ht]

theorem pool_budget (ht : 2 ≤ T) (hd : 1 ≤ d) (hd' : d ≤ T)
    (hk : T^10000 ≤ K) (hn : (N:ℝ) ≤ Real.exp T)
    (hs : (s:ℝ)*K^7 ≤ 2*(N:ℝ)) :
    (((s * width K) * (2 * radius T + 2):ℕ):ℝ) * d^2 ≤ (N:ℝ) := by
  have ht₁ := hd.trans hd'
  have ht₀ := zero_lt_one.trans_le ht₁
  have hk₁ := (one_le_pow₀ ht₁).trans hk
  have hk₀ := zero_lt_one.trans_le hk₁
  have hcost : 72*T^3 ≤ K := by
    have h : (72:ℝ) ≤ T^7 :=
      (by norm_num : (72:ℝ) ≤ 2^7).trans (pow_le_pow_left₀ (by norm_num) ht 7)
    refine (mul_le_mul_of_nonneg_right h (by positivity : 0 ≤ T^3)).trans ?_
    rw [← pow_add]
    exact (pow_le_pow_right₀ ht₁ (by decide : 7+3 ≤ 10000)).trans hk
  have hw : (width K:ℝ) ≤ 3*K^6 := by
    have he : (width K:ℝ) < 2*K^6+1 := Nat.ceil_lt_add_one (by positivity)
    linarith only [he,one_le_pow₀ (n:=6) hk₁]
  calc
    _ = (s:ℝ)*(width K:ℝ)*(((2 * radius T + 2:ℕ):ℝ))*d^2 := by rw [Nat.cast_mul,Nat.cast_mul]
    _ ≤ (s:ℝ)*(3*K^6)*(12*T)*T^2 := by
      have hr := (rank_radius ht hn).2
      gcongr
    _ = (s:ℝ)*K^6*(72*T^3)/2 := by ring
    _ ≤ (s:ℝ)*K^6*K/2 := by gcongr
    _ = (s:ℝ)*K^7/2 := by ring
    _ ≤ (N:ℝ) := by linarith only [hs]

theorem thin_budget (ht : 2 ≤ T) (hk : T^10000 ≤ K) :
    0 < width K ∧ 2/(width K:ℝ) + T^2 * (12*T*(1/K^43)) ≤ 2/K^6 := by
  have ht₁ : 1 ≤ T := by linarith only [ht]
  have ht₀ := zero_lt_one.trans_le ht₁
  have hk₁ := (one_le_pow₀ ht₁).trans hk
  have hk₀ := zero_lt_one.trans_le hk₁
  have hw : 2*K^6 ≤ (width K:ℝ) := Nat.le_ceil _
  have hw₀ := lt_of_lt_of_le (by positivity : 0 < 2*K^6) hw
  refine ⟨Nat.cast_pos.mp hw₀,?_⟩
  have hc : 12*T^3 ≤ K^37 := by
    have h := (by norm_num : (12:ℝ) ≤ 2^4).trans (pow_le_pow_left₀ (by norm_num) ht 4)
    refine (mul_le_mul_of_nonneg_right h (by positivity : 0 ≤ T^3)).trans ?_
    rw [← pow_add]
    exact ((pow_le_pow_right₀ ht₁ (by decide : 4+3 ≤ 10000)).trans hk).trans
      (le_self_pow₀ hk₁ (by decide))
  have h₁ : 2/(width K:ℝ) ≤ 1/K^6 := by
    rw [div_le_div_iff₀ hw₀ (by positivity),one_mul]
    exact hw
  have h₂ : T^2 * (12*T*(1/K^43)) ≤ 1/K^6 := by
    rw [← mul_assoc,← mul_assoc,mul_one_div,div_le_div_iff₀ (by positivity) (by positivity),one_mul]
    convert mul_le_mul_of_nonneg_right hc (by positivity : 0 ≤ K^6) using 1 <;> ring
  exact (add_le_add h₁ h₂).trans_eq (by ring)

#print axioms rank_radius
#print axioms pool_budget
#print axioms thin_budget
end
end Erdos585.Wiring
