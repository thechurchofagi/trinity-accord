/- Apache-2.0. Explicit error margins for exposed vertices and returns. -/
import PairTreeTail

namespace Erdos585.Switching
open Finset
variable {a : ℝ} {t u : ℕ}

lemma short_decay (ha : 0 ≤ a) (ha' : a ≤ 1/1000000) (k : ℕ) :
    10*(4*(↑(k+1) : ℝ)+1)*a^(k+1) ≤ (1/2:ℝ)^k * (50*a) := by
  induction k with
  | zero => norm_num
  | succ k ih =>
    rw [pow_succ a (k+1),pow_succ (1/2:ℝ)]
    have hz : 0 ≤ 10*(4*(↑(k+1) : ℝ)+1)*a^(k+1) := by positivity
    have ha₁ : 4*a ≤ 1 := by linarith only [ha']
    have hh : 10*(4*(↑(k+1+1) : ℝ)+1) ≤ 2*(10*(4*(↑(k+1) : ℝ)+1)) := by
      push_cast
      linarith only [Nat.cast_nonneg (α:=ℝ) k]
    linarith only [mul_le_mul_of_nonneg_right hh (by positivity : 0 ≤ a^(k+1)*a),
      mul_le_mul_of_nonneg_left ha₁ hz,ih]

private lemma half_series (n : ℕ) :
    (∑ k ∈ range n, (1/2:ℝ)^k) ≤ 2 := by
  have : (∑ k ∈ range n, (1/2:ℝ)^k) + 2*(1/2:ℝ)^n = 2 := by
    induction n with
    | zero => norm_num
    | succ n ih =>
      rw [sum_range_succ,pow_succ]
      linarith only [ih]
  exact le_trans (le_add_of_nonneg_right (by positivity)) this.le

lemma exposure_total (ha : 0 ≤ a) (ha' : a ≤ 1/1000000) (ht : 1 ≤ t)
    (hsmall : (5*(t:ℝ))^3 * (1000*(u:ℝ)+1000)*a^u ≤ 1/100000) :
    (∑ k ∈ range (5*t), ((1/2:ℝ)^k * (50*a) + (20*(4*(u:ℝ)+1)*a^u + a^u))) ≤ 1/1000 := by
  rw [sum_add_distrib, ← sum_mul, sum_const, card_range, nsmul_eq_mul]
  have h₁ := mul_le_mul_of_nonneg_right (half_series (5*t)) (by positivity : 0 ≤ 50*a)
  have htt : (1:ℝ) ≤ 5*t := by
    have ht' : (1:ℝ) ≤ t := by exact_mod_cast ht
    linarith only [ht']
  have h₂ : 5*(t:ℝ) ≤ (5*(t:ℝ))^3 := by
    simpa using (pow_le_pow_right₀ htt (by decide : 1 ≤ 3))
  have h₃ : 20*(4*(u:ℝ)+1)+1 ≤ 1000*u+1000 := by
    linarith only [Nat.cast_nonneg (α:=ℝ) u]
  have hz := mul_le_mul_of_nonneg_right (mul_le_mul h₂ h₃ (by positivity) (by positivity))
    (pow_nonneg ha u)
  rw [Nat.cast_mul,Nat.cast_ofNat]
  linarith only [h₁,hz,hsmall,ha']

#print axioms exposure_total
end Erdos585.Switching
