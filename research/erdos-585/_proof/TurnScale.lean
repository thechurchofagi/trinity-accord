/- Apache-2.0. Scalar estimates for the branching trees in Section 8.1.
   Group powers into fourth powers before comparing the two depth scales. -/
import WireFinish

namespace Erdos585.Separate
open Finset

private lemma turn_large {d : ℝ} (hd : 2^400 ≤ d) : 4096 ≤ d :=
  ((by norm_num : (4096:ℝ) ≤ 2^12).trans
    (pow_le_pow_right₀ (by norm_num) (by decide : 12 ≤ 400))).trans hd

private lemma turn_gain {d b : ℝ} (hd : 0 ≤ d) (h : d^3 ≤ b^4) (u m : ℕ) :
    (d^u)^(3*m) ≤ b^(4*m*u) := by
  rw [← pow_mul,Nat.mul_comm u,Nat.mul_assoc 3 m u,Nat.mul_assoc 4 m u,
    pow_mul d 3,pow_mul b 4]
  exact pow_le_pow_left₀ (by positivity) h _

private lemma turn_small {K B : ℝ} (hk : 1 ≤ K) (hb : 0 < B) (r t : ℕ)
    (h : r+(2000+40000)+1 ≤ t) (hbt : K^t ≤ B) :
    K^r/B * (K^2000*K^40000*K) ≤ 1 := by
  rw [div_mul_eq_mul_div,div_le_iff₀ hb,one_mul,← pow_add,← pow_succ,← pow_add]
  exact (pow_le_pow_right₀ hk (by omega)).trans hbt

private lemma turn_cost {x y K : ℝ} (hk : 64 ≤ K)
    (hx : x * (K^2000*K^40000*K) ≤ 1) (hy : y * (K^2000*K^40000*K) ≤ 1) :
    2*(x+y)*K^2000*K^40000 ≤ 1/16 := by
  have hk' : 0 < K := by linarith only [hk]
  apply le_of_mul_le_mul_right _ hk'
  linarith only [hx,hy,hk]

theorem turn_scale {d T : ℝ} {u : ℕ} (hd : 2^400 ≤ d) (ht : 2 ≤ T) (hu : 0 < u)
    (hk : T^10000 ≤ d^u) :
    let b := ⌊d/5⌋₊
    let K := d^u
    let s := 10000*u
    0 < b ∧ (b:ℝ)+2 ≤ d/2 ∧ 1 ≤ K ∧ 1 ≤ (b:ℝ)^s ∧
    T < ((b:ℝ)^s / 4) / K^2000 ∧
    2 * ((K^25000 / (b:ℝ)^(100000*u)) + (K^2500000 / (b:ℝ)^(10000000*u))) *
      K^2000 * K^40000 ≤ 1/16 := by
  intro b K s
  have h := turn_large hd
  have hd' : 0 < d := by linarith only [h]
  have hK : 64 ≤ K := le_trans (by linarith only [h] : 64 ≤ d)
    (le_self_pow₀ (by linarith only [h]) hu.ne')
  have hK' : 1 ≤ K := by linarith only [hK]
  have hT : T ≤ K := (le_self_pow₀ (by linarith only [ht] : 1 ≤ T)
    (by decide : 10000 ≠ 0)).trans hk
  have hf : d/5 < (b:ℝ)+1 := Nat.lt_floor_add_one _
  have hb : d/8 ≤ (b:ℝ) := by linarith only [h,hf]
  have hb' : 1 ≤ (b:ℝ) := by linarith only [h,hb]
  have hb₀ := zero_lt_one.trans_le hb'
  have hb₄ : d^3 ≤ (b:ℝ)^4 := by
    apply le_trans _ (pow_le_pow_left₀ (by positivity) hb 4)
    rw [div_pow,le_div_iff₀ (by norm_num : (0:ℝ) < 8^4),pow_succ d 3]
    exact mul_le_mul_of_nonneg_left (by norm_num; exact h) (by positivity)
  have hgain := turn_gain hd'.le hb₄ u
  have hgin : K^(3*2500) ≤ (b:ℝ)^s := by
    unfold s
    simpa only [show (4:ℕ)*2500 = 10000 by rfl] using hgain 2500
  refine ⟨Nat.cast_pos.mp hb₀,?_,hK',one_le_pow₀ hb',?_,
    turn_cost hK ?_ ?_⟩
  · have hf' : (b:ℝ) ≤ d/5 := Nat.floor_le (by positivity)
    linarith only [h,hf']
  · have hk' : 0 < K := zero_lt_one.trans_le hK'
    rw [lt_div_iff₀ (pow_pos hk' _),lt_div_iff₀ (by norm_num : (0:ℝ) < 4)]
    calc
      _ ≤ K*K^2000*4 := mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right hT (by positivity)) (by norm_num)
      _ < K*K^2000*K := mul_lt_mul_of_pos_left (by linarith only [hK]) (by positivity)
      _ = K^2002 := by rw [← pow_succ',← pow_succ]
      _ ≤ _ := (pow_le_pow_right₀ hK' (by decide : 2002 ≤ 3*2500)).trans hgin
  · apply turn_small hK' (by positivity) 25000 (3*25000) (by decide)
    simpa only [show (4:ℕ)*25000 = 100000 by rfl] using hgain 25000
  · apply turn_small hK' (by positivity) 2500000 (3*2500000) (by decide)
    simpa only [show (4:ℕ)*2500000 = 10000000 by rfl] using hgain 2500000

theorem turn_ball {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d : ℝ} (hd : 2^400 ≤ d) (hu : ∀ v, (H.degree v:ℝ) ≤ 2*d)
    (u : ℕ) (v : V) :
    (#(Energy.ball H v (2*(10000*u))):ℝ) ≤ (d^u)^40000 := by
  have h := turn_large hd
  have hd' : 0 < d := by linarith only [h]
  have hA (v : V) : H.degree v ≤ ⌈2*d⌉₊ :=
    Nat.cast_le (α:=ℝ) |>.mp ((hu v).trans (Nat.le_ceil _))
  have hcap : ((⌈2*d⌉₊+1:ℕ):ℝ) ≤ d^2 := by
    push_cast
    nlinarith only [h,Nat.ceil_lt_add_one (show 0 ≤ 2*d by positivity),sq_nonneg (d-16)]
  have hpow : ((⌈2*d⌉₊+1:ℕ):ℝ)^u ≤ (d^u)^2 := by
    rw [← pow_mul,Nat.mul_comm u,pow_mul]
    exact pow_le_pow_left₀ (by positivity) hcap _
  rw [← Nat.mul_assoc]
  exact (Nat.cast_le.mpr (Common.zone_ball_cap H _ hA v _)).trans
    (Switching.cover_two_mass hpow 10000)

#print axioms turn_scale
#print axioms turn_ball
end Erdos585.Separate
