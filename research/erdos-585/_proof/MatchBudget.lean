/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import LabelBudget

namespace Erdos585.Dense
open Filter

/-- The extra unit in the definition of groups absorbs rounding the first logarithm. -/
private lemma first_log_budget (n : ℕ) : Nat.clog 2 n + 1 ≤ 2^(groups n) := by
  rw [groups, Nat.pow_succ, Nat.mul_two]
  exact Nat.add_le_add (Nat.le_pow_clog (by decide : 1 < 2) _) (Nat.pow_pos (by decide))

/-- The matching threshold and fixed uniformity cost together use at most
56 copies of the cubic exponent, eventually within the sixth-power budget. -/
theorem match_budget (h : ℕ) (hh : 0 < h) :
    ∀ᶠ n : ℕ in atTop,
      let t := groups n
      let B := (2 : ℕ)^(t^3)
      let q := B^4
      let K := (4*(2*q*(Nat.clog 2 n + 1))^2)^2
      ((2*K+2)*(6*h)^h)^2 ≤ 2^(t^6) := by
  filter_upwards [groups_tendsto.eventually (eventually_ge_atTop (56*(6*h)^h))] with n hn
  intro t B q K
  have ht : 56 ≤ t := (Nat.le_mul_of_pos_right 56 (by positivity : 0 < (6*h)^h)).trans hn
  have ht3 : t ≤ t^3 := Nat.le_self_pow (by decide) _
  have htB : t ≤ B := ht3.trans Nat.lt_two_pow_self.le
  have hb : 4 ≤ B := (show 4 ≤ 56 by decide).trans (ht.trans htB)
  have hb' : 2 ≤ B := (show 2 ≤ 4 by decide).trans hb
  have hc : (6*h)^h ≤ B := (Nat.le_mul_of_pos_left _ (by decide : 0 < 56)).trans
    (hn.trans htB)
  have hl : Nat.clog 2 n + 1 ≤ B :=
    (first_log_budget n).trans (Nat.pow_le_pow_right (by decide) ht3)
  have hk : K ≤ B^26 := by
    calc
      _ ≤ (B*(B*q*B)^2)^2 := Nat.pow_le_pow_left (Nat.mul_le_mul hb
        (Nat.pow_le_pow_left (Nat.mul_le_mul (Nat.mul_le_mul_right q hb') hl) _)) _
      _ = _ := by unfold q; ring
  have hk' : 2*K+2 ≤ B^27 := by
    have hp : 0 < B^26 := Nat.pow_pos (lt_of_lt_of_le (by decide : 0 < 4) hb)
    calc
      _ ≤ 4*B^26 := by omega
      _ ≤ B*B^26 := Nat.mul_le_mul_right _ hb
      _ = _ := Nat.pow_succ'.symm
  calc
    _ ≤ (B^27*B)^2 := Nat.pow_le_pow_left (Nat.mul_le_mul hk' hc) _
    _ = B^56 := by rw [← Nat.pow_succ, ← Nat.pow_mul]
    _ = 2^(t^3*56) := (Nat.pow_mul 2 (t^3) 56).symm
    _ ≤ 2^(t^3*t^3) := Nat.pow_le_pow_right (by decide)
      (Nat.mul_le_mul_left _ (ht.trans ht3))
    _ = _ := by rw [← Nat.pow_add]

#print axioms match_budget
end Erdos585.Dense
