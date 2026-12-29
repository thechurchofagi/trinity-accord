/- Apache-2.0. An explicit choice of scales for screening large loads.
   Take t = groups n, g = t² and T = 2^t.  An exponential in g suffices
   for the fourth root of q, and is negligible compared with 2^(t^6). -/
import HeavyScreen
open Filter

namespace Erdos585.Dense

theorem groups_grow : Tendsto groups atTop atTop := by
  apply tendsto_atTop.2
  intro m
  filter_upwards [eventually_gt_atTop (2^(2^m))] with n hn
  have hc : m < Nat.clog 2 (Nat.clog 2 n) :=
    (Nat.lt_clog_iff_pow_lt (by decide : 1 < 2)).mpr
      ((Nat.lt_clog_iff_pow_lt (by decide : 1 < 2)).mpr hn)
  unfold groups
  omega

lemma size_groups (n : ℕ) : (n:ℝ) ≤ Real.exp ((2:ℝ)^groups n) := by
  have h₁ : (n:ℝ) ≤ (2:ℝ)^Nat.clog 2 n := by
    exact_mod_cast Nat.le_pow_clog (by decide : 1 < 2) n
  have h₂ : (2:ℝ) ≤ Real.exp 1 := by
    linarith only [Real.add_one_le_exp 1]
  have h₃ : (Nat.clog 2 n:ℝ) ≤ (2:ℝ)^groups n := by
    exact_mod_cast ((Nat.le_pow_clog (by decide : 1 < 2) (Nat.clog 2 n)).trans
      (Nat.pow_le_pow_right (by decide) (Nat.le_succ _)))
  apply h₁.trans
  apply (pow_le_pow_left₀ (by norm_num) h₂ _).trans
  rw [← Real.exp_natCast_mul,mul_one]
  exact Real.exp_le_exp.mpr h₃

namespace Heavy

def scale (h : ℕ) := 32 * 193 * (2 * h^4)

theorem scale_large {h : ℕ} (hh : 1 ≤ h) (g : ℕ) :
    32*(192*h^4 + (g+1)*h^(2*g+2)) ≤ (scale h)^(g+1) := by
  let W := 2*h^4
  have hW : h^4 ≤ W := Nat.le_mul_of_pos_left _ (by decide)
  have h₁ : h^4 ≤ W^(g+1) := hW.trans (Nat.le_pow (Nat.succ_pos _))
  have h₂ : (g+1)*h^(2*g+2) ≤ W^(g+1) := by
    unfold W
    rw [mul_pow,← pow_mul]
    exact Nat.mul_le_mul Nat.lt_two_pow_self.le (Nat.pow_le_pow_right hh (by omega))
  have h₃ : 192*h^4 + (g+1)*h^(2*g+2) ≤ 193*W^(g+1) := by omega
  unfold scale
  rw [mul_pow (32*193)]
  apply (Nat.mul_le_mul_left 32 h₃).trans
  rw [← mul_assoc]
  exact Nat.mul_le_mul_right _ (Nat.le_pow (Nat.succ_pos _))

lemma cost {h P g : ℕ} (hp : 0 < P)
    (hP : 32*(192*h^4 + (g+1)*h^(2*g+2)) ≤ P) :
    3*(4*(↑(P*h:ℕ):ℝ))^3*h / (↑(P^4:ℕ):ℝ) +
      (g+1:ℝ)*(h:ℝ)^(2*g+2)*(↑(P^3:ℕ):ℝ)/(↑(P^4:ℕ):ℝ) ≤ 1/32 := by
  have hp' : (0:ℝ) < P := by exact_mod_cast hp
  have hP' : 32*(192*(h:ℝ)^4 + ((g:ℝ)+1)*(h:ℝ)^(2*g+2)) ≤ (P:ℝ) := by
    exact_mod_cast hP
  push_cast
  calc
    _ = (192*(h:ℝ)^4 + ((g:ℝ)+1)*(h:ℝ)^(2*g+2)) / P := by field_simp; ring
    _ ≤ _ := by rw [div_le_div_iff₀ hp' (by norm_num),one_mul,mul_comm]; exact hP'

/-- The size restriction for extracting near-regular labels is met
    eventually, for each fixed h. -/
theorem scale_limit (h : ℕ) :
    ∀ᶠ t : ℕ in atTop,
      (2*(8*h)^h*(1024*((scale h)^(t^2+1))^4))^2 < 2^(t^6) := by
  let a := 2*(8*h)^h*1024
  let B := a * (scale h)^4
  filter_upwards [eventually_gt_atTop (4*B),eventually_ge_atTop 1] with t ht ht'
  have hs : 0 < t^2 := pow_pos ht' 2
  have hexp : B * ((t^2+1)*2) < t^6 := by
    calc
      _ ≤ B * (4*t^2) := Nat.mul_le_mul_left _ (by omega)
      _ = 4*B*t^2 := by ring
      _ < t*t^2 := Nat.mul_lt_mul_of_pos_right ht hs
      _ ≤ t^6 := by
        rw [← pow_succ']
        exact Nat.pow_le_pow_right ht' (by decide)
  have ha : a ≤ a^(t^2+1) := Nat.le_pow (Nat.succ_pos _)
  have hb : a * ((scale h)^(t^2+1))^4 ≤ B^(t^2+1) := by
    unfold B
    rw [mul_pow,← pow_mul,← pow_mul, Nat.mul_comm 4]
    exact Nat.mul_le_mul_right _ ha
  apply lt_of_le_of_lt (Nat.pow_le_pow_left _ 2)
  · apply lt_of_le_of_lt (Nat.pow_le_pow_left (Nat.pow_le_pow_left
      (Nat.lt_two_pow_self (n:=B)).le (t^2+1)) 2)
    rw [← pow_mul,← pow_mul]
    exact Nat.pow_lt_pow_right (by decide) hexp
  · rw [← mul_assoc]
    exact hb

end Heavy

theorem high_parameters {h : ℕ} (hh : 256 ≤ h) (A L : ℝ) (ha : 0 < A) (hl : 1 ≤ L) :
    ∀ᶠ n : ℕ in atTop, ∃ (T : ℝ) (g q r D : ℕ), L ≤ T ∧ (n:ℝ) ≤ Real.exp T ∧
      A * Real.log T ≤ (g:ℝ) ∧ h ≤ q ∧ 0 < r ∧ q*h ≤ D*r ∧
      (2*(8*h)^h*(1024*q))^2 < 2 ^ ((groups n)^6) ∧
      (3*(4*(D:ℝ))^3*h / q + (g+1:ℝ)*(h:ℝ)^(2*g+2)*r/q) ≤ 1/32 := by
  have ht : Tendsto (fun n => (groups n:ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp groups_grow
  filter_upwards [ht.eventually (eventually_ge_atTop (L+A)),
    groups_grow.eventually (Heavy.scale_limit h)] with n htn hsize
  let t := groups n
  let g := t^2
  let P := Heavy.scale h ^ (g+1)
  change L+A ≤ (t:ℝ) at htn
  have hh' : 1 ≤ h := by omega
  have hs : 32*(192*h^4 + (g+1)*h^(2*g+2)) ≤ P := Heavy.scale_large hh' g
  have hp : h ≤ P := by
    have h4 : h ≤ h^4 := Nat.le_pow (by decide : 0 < 4)
    omega
  have hpos : 0 < P := hh'.trans hp
  refine ⟨(2:ℝ)^t,g,P^4,P^3,P*h,?_,size_groups n,?_,hp.trans (Nat.le_pow (by decide)),
    by positivity,?_,hsize,Heavy.cost hpos hs⟩
  · have he : (t:ℝ) ≤ (2:ℝ)^t := by exact_mod_cast (Nat.lt_two_pow_self (n:=t)).le
    exact le_trans (by linarith only [htn,ha]) he
  · unfold g
    rw [Real.log_pow,Nat.cast_pow,sq,← mul_assoc]
    have hlog : Real.log 2 ≤ 1 := by
      linarith only [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<2)]
    exact (mul_le_of_le_one_right (by positivity) hlog).trans
      (mul_le_mul_of_nonneg_right (by linarith only [htn,hl]) (Nat.cast_nonneg _))
  · exact le_of_eq (by ring)

#print axioms high_parameters
end Erdos585.Dense
