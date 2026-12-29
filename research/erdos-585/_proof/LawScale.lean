/- Apache-2.0. Choose a common mixing time and a bridge length while
   keeping the total cost of the exceptional events below one quarter. -/
import TurnStage

namespace Erdos585.Weave
variable {d T C : ℝ} {u : ℕ} {I : Type} [Fintype I]

theorem law_scale (hd : 2^400 ≤ d) (hu : 0 < u) (hT : 100 ≤ T) (hk : T^10000 ≤ d^u)
    (hC : 1 ≤ C) (hc : C ≤ T^4) (hi : (Fintype.card I:ℝ) ≤ Real.exp T) :
    ∃ k N : ℕ, 3*k ≤ N ∧ 32*(Fintype.card I:ℝ)^2 ≤ Real.exp ((k:ℝ)/(4*C)) ∧
      (T^2+4)*(128*((N:ℝ)+1)^2*(1/(d^u)^2)) ≤ 1/4 := by
  let k : ℕ := ⌈32*C*T⌉₊
  have ht : 1 ≤ T := by linarith only [hT]
  have ht' : 0 < T := zero_lt_one.trans_le ht
  have hc' : 0 < C := zero_lt_one.trans_le hC
  have hl : 32*C*T ≤ (k:ℝ) := Nat.le_ceil _
  have hr : (k:ℝ) < 32*C*T+1 := Nat.ceil_lt_add_one (by positivity)
  refine ⟨k,3*k,le_rfl,?_,?_⟩
  · have he : 32 ≤ Real.exp (6*T) := by linarith only [Real.add_one_le_exp (6*T),hT]
    calc
      _ ≤ Real.exp (6*T) * (Real.exp T)^2 :=
        mul_le_mul he (pow_le_pow_left₀ (by positivity) hi 2) (by positivity) (by positivity)
      _ = Real.exp (8*T) := by
        rw [sq,← Real.exp_add,← Real.exp_add]
        ring_nf
      _ ≤ _ := by
        apply Real.exp_le_exp.mpr
        rw [le_div_iff₀ (by positivity : 0 < 4*C)]
        linarith only [hl]
  · have hd₂ : 1 < d := (one_lt_pow₀ one_lt_two (by decide : 400 ≠ 0)).trans_le hd
    have hd' : 1 < d^u := one_lt_pow₀ hd₂ hu.ne'
    have hD := zero_lt_one.trans hd'
    have hN : (↑(3*k):ℝ)+1 ≤ T^6 := by
      push_cast
      linarith only [hr,mul_le_mul_of_nonneg_right hc ht'.le,one_le_pow₀ ht (n:=5),
        mul_le_mul_of_nonneg_right hT (pow_nonneg ht'.le 5)]
    have hs : 1024 ≤ T^2 := by
      linarith only [pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 100) hT 2]
    have h₂ : T^2+4 ≤ 2*T^2 := by linarith only [hs]
    rw [mul_one_div,← mul_div_assoc,div_le_div_iff₀ (pow_pos hD 2) (by norm_num),one_mul]
    calc
      _ ≤ (2*T^2)*(128*(T^6)^2)*4 := by gcongr
      _ = 1024*T^14 := by ring
      _ ≤ T^2*T^14 := mul_le_mul_of_nonneg_right hs (by positivity)
      _ = (T^8)^2 := by ring
      _ ≤ (d^u)^2 := pow_le_pow_left₀ (by positivity)
        ((pow_le_pow_right₀ ht (by decide : 8 ≤ 10000)).trans hk) 2

#print axioms law_scale
end Erdos585.Weave
