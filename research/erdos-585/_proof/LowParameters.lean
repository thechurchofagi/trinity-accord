/- Apache-2.0. Nested sizes for two localizations. -/
import LowCost
open Filter
namespace Erdos585.Dense.Scale
noncomputable section

theorem choose_low {h : ℕ} (hh : 256 ≤ h) (K : ℕ) (hK : 0 < K)
    (A L : ℝ) (ha : 0 < A) (hl : 1 ≤ L) :
    ∀ᶠ n : ℕ in atTop, ∃ z : ℕ, let t := groups n
      let q := (z^K)^10
      let d := 9*h*level h n
      let s := width h n
      0 < z ∧ (2^40 + 16*h^2) ≤ z ∧ z ≤ t ∧ 3*A ≤ z ∧ L ≤ (z:ℝ) ∧
      t ≤ 2^z ∧ q+1 ≤ t ∧ d ≤ 2^(z^2) ∧ 64*(3*q*z^2)*q ≤ s ∧
      64*(3*q*z^2)*s ≤ q*2^(q^4) ∧ (2*(8*q)^q*(1024*q))^2 < 2^(q^4) ∧
      2^100*(9*q*q^4+1)^12*q^10 ≤ s/2 := by
  let f n := Nat.clog 2 (groups n)
  have hf : Tendsto f atTop atTop := by
    apply tendsto_atTop.mpr
    intro i
    filter_upwards [groups_grow.eventually (eventually_gt_atTop (2^i))] with n hn
    exact ((Nat.lt_clog_iff_pow_lt (by decide : 1 < 2)).mpr hn).le
  have hr := tendsto_natCast_atTop_atTop (R:=ℝ) |>.comp hf
  filter_upwards [hf.eventually (powers (K*10*100)),hr.eventually (eventually_ge_atTop (3*A+L)),
    hf.eventually (eventually_ge_atTop (2^40 + 16*h^2 + 9*h*(1+144*h^3) + 12*h^2)),
    groups_grow.eventually (eventually_gt_atTop 1)] with n hpow hc hb ht
  let t := groups n
  let z := f n
  let q := (z^K)^10
  let s := width h n
  have hz : 2^40 + 16*h^2 + 9*h*(1+144*h^3) + 12*h^2 ≤ z := hb
  have hz' : 0 < z := by omega
  change 3*A+L ≤ (z:ℝ) at hc
  change 1 < t at ht
  have hzt : z ≤ t := by
    have h : 2^z.pred < t := Nat.pow_pred_clog_lt_self 2 ht
    have := Nat.lt_two_pow_self (n:=z.pred)
    have h1 : z.pred+1 = z := Nat.succ_pred_eq_of_pos hz'
    omega
  have ht' : t ≤ 2^z := Nat.le_pow_clog (by decide) _
  have hzq : z ≤ q := (Nat.le_pow hK).trans (Nat.le_pow (by decide))
  have hq : 3000 ≤ q := by omega
  have hq' : q^100 ≤ 2^z := by
    unfold q
    rw [← pow_mul,← pow_mul]
    rw [← Nat.mul_assoc K]; exact hpow
  have hsk : 2^z ≤ 2*t := by
    have hp : 2^z.pred < t := Nat.pow_pred_clog_lt_self 2 ht
    calc
      _ = 2^(z.pred+1) := congrArg (fun i : ℕ => 2^i) (Nat.succ_pred_eq_of_pos hz').symm
      _ ≤ _ := by rw [pow_succ,mul_comm]; exact Nat.mul_le_mul_left _ hp.le
  have hs : 2^z ≤ s := hsk.trans (Nat.mul_le_mul_right _ (by
    have : 1 ≤ h^2 := Nat.one_le_pow 2 h (by omega)
    omega : 2 ≤ 12*h^2))
  have hs' : s ≤ 2^(2*z) := by
    rw [two_mul z,pow_add]
    exact Nat.mul_le_mul ((by omega : 12*h^2 ≤ z).trans Nat.lt_two_pow_self.le) ht'
  have hqt : q+1 ≤ t := by
    have hq2 := (Nat.pow_le_pow_right (by omega : 0 < q) (by decide : 2 ≤ 100)).trans (hq'.trans hsk)
    nlinarith only [hq,hq2]
  have hd : 9*h*level h n ≤ 2^(z^2) := by
    have hx : 9*h*(1+144*h^3) ≤ 2^z :=
      (by omega : 9*h*(1+144*h^3) ≤ z).trans Nat.lt_two_pow_self.le
    have hz2 : z+z*6 ≤ z^2 := by nlinarith only [Nat.mul_le_mul_left z (by omega : 7 ≤ z)]
    unfold level
    rw [← mul_assoc]
    exact (Nat.mul_le_mul hx (Nat.pow_le_pow_left ht' 6)).trans
      (by rw [← pow_mul,← pow_add]; exact Nat.pow_le_pow_right (by decide) hz2)
  obtain ⟨h₁,h₂,h₃⟩ := small_cost hs hq hq' hzq
  exact ⟨z,hz',by omega,hzt,by linarith,by linarith,ht',hqt,hd,h₁,band_cost hq hzq hs',h₃,h₂⟩

#print axioms choose_low
end
end Erdos585.Dense.Scale
