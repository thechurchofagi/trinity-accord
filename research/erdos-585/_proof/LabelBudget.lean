/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import Growth

namespace Erdos585.Dense
open Filter Finset

theorem groups_tendsto : Tendsto groups atTop atTop := by
  apply tendsto_atTop.mpr
  intro k
  filter_upwards [eventually_ge_atTop (2 ^ (2 ^ k) : ℕ)] with n hn
  have hc := Nat.clog_mono_right 2 (Nat.clog_mono_right 2 hn)
  rw [Nat.clog_pow 2 _ (by decide), Nat.clog_pow 2 _ (by decide)] at hc
  exact hc.trans (Nat.le_succ _)

private lemma log_le_clog_two (n : ℕ) (hn : 0 < n) :
    Real.log n ≤ (Nat.clog 2 n : ℝ) := by
  have he : (n : ℝ) ≤ 2 ^ Nat.clog 2 n := by exact_mod_cast Nat.le_pow_clog (by decide : 1 < 2) n
  have hl := Real.log_le_log (by positivity) he
  rw [Real.log_pow] at hl
  have h2 : Real.log 2 ≤ 1 := by
    linarith only [Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 2)]
  exact hl.trans (mul_le_of_le_one_right (by positivity) h2)

private lemma geom_bound {h : ℕ} (hh : 0 < h) (g : ℕ) :
    (∑ i ∈ range (g+1), (h^2)^i) ≤ (2*h^2)^g := by
  calc
    _ ≤ #(range (g+1)) • (h^2)^g := sum_le_card_nsmul _ _ _ fun i hi =>
      Nat.pow_le_pow_right (Nat.pow_pos hh) (Nat.le_of_lt_succ (mem_range.mp hi))
    _ ≤ _ := by
      rw [card_range, smul_eq_mul, Nat.mul_pow]
      exact Nat.mul_le_mul_right _ (Nat.succ_le_of_lt Nat.lt_two_pow_self)

/-- The cubic exponent pays for the geometric sum up to the quadratic cutoff. -/
private lemma cost_bound {h t : ℕ} (hh : 0 < h) (ht : 0 < t)
    (hk : 32*(18*h^3+1)*h + 2*h^2 ≤ t) :
    let B : ℕ := 2 ^ (t^3)
    (18*(h*B)^3 + B^3 * ∑ i ∈ range (t^2+1), (h^2)^i) * h * 32 ≤ B^4 := by
  intro B
  let C := 32*(18*h^3+1)*h
  let R := 2*h^2
  have hp : 0 < R^(t^2) := Nat.pow_pos (by unfold R; positivity)
  have hsum : 18*h^3 + (∑ i ∈ range (t^2+1), (h^2)^i) ≤ (18*h^3+1)*R^(t^2) := by
    rw [Nat.add_mul, Nat.one_mul]
    exact Nat.add_le_add (Nat.le_mul_of_pos_right _ hp) (geom_bound hh _)
  have hexp : C + R*t^2 ≤ t^3 := by
    calc
      _ ≤ C*t^2 + R*t^2 := Nat.add_le_add_right (Nat.le_mul_of_pos_right _ (Nat.pow_pos ht)) _
      _ = (C+R)*t^2 := (Nat.add_mul _ _ _).symm
      _ ≤ t*t^2 := Nat.mul_le_mul_right _ hk
      _ = _ := Nat.pow_succ'.symm
  have htop : C*R^(t^2) ≤ B := by
    calc
      _ ≤ 2^C * (2^R)^(t^2) := Nat.mul_le_mul Nat.lt_two_pow_self.le
        (Nat.pow_le_pow_left Nat.lt_two_pow_self.le _)
      _ = 2^(C+R*t^2) := by rw [Nat.pow_add, Nat.pow_mul 2 R]
      _ ≤ _ := Nat.pow_le_pow_right (by decide) hexp
  calc
    _ = B^3 * (32 * (18*h^3 + ∑ i ∈ range (t^2+1), (h^2)^i) * h) := by ring
    _ ≤ B^3 * (32 * ((18*h^3+1)*R^(t^2)) * h) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ hsum))
    _ = B^3 * (C*R^(t^2)) := by unfold C; ac_rfl
    _ ≤ B^3 * B := Nat.mul_le_mul_left _ htop
    _ = _ := (Nat.pow_succ B 3).symm

theorem label_budget (h : ℕ) (hh : 0 < h) (A L : ℝ) :
    ∀ᶠ n : ℕ in atTop,
      let t := groups n
      let B : ℕ := 2^(t^3)
      let q := B^4
      let c := B^3
      let D := h*B
      let g := t^2
      L ≤ Real.log n ∧ A * Real.log (Real.log n) ≤ (g:ℝ) ∧ h ≤ q ∧ 2 ≤ q ∧
      0 < c ∧ q*h ≤ D*c ∧
      (18*(D:ℝ)^3 + (c:ℝ)*∑ i ∈ range (g+1), ((h:ℝ)^2)^i) * ((h:ℝ)/q) ≤ 1/32 := by
  have logs : Tendsto (fun n : ℕ => Real.log n) atTop atTop :=
    Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  have tg : Tendsto (fun n => (groups n : ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp groups_tendsto
  filter_upwards [eventually_gt_atTop 1, logs.eventually (eventually_ge_atTop L),
    logs.eventually (eventually_ge_atTop 1), tg.eventually (eventually_ge_atTop A),
    groups_tendsto.eventually (eventually_ge_atTop (32*(18*h^3+1)*h + 2*h^2)),
    groups_tendsto.eventually (eventually_ge_atTop h)] with n hn hl hl' ha hk ht
  intro t B q c D g
  have hp : 0 < t := groups_pos n
  have hb : t < B := (Nat.le_self_pow (show 3 ≠ 0 by decide) t).trans_lt Nat.lt_two_pow_self
  have hq : B ≤ q := Nat.le_self_pow (by decide : 4 ≠ 0) B
  have hB : 0 < B := hp.trans hb
  have hq' : 0 < q := hB.trans_le hq
  refine ⟨hl, ?_, ht.trans (hb.le.trans hq), (show 2 ≤ B by omega).trans hq,
    Nat.pow_pos hB, ?_, ?_⟩
  · have hlog : Real.log (Real.log n) ≤ (t : ℝ) := by
      have hstep := Real.log_le_log (lt_of_lt_of_le zero_lt_one hl')
        (log_le_clog_two n (by omega))
      have hu : Nat.clog 2 (Nat.clog 2 n) ≤ t := Nat.le_succ _
      exact hstep.trans ((log_le_clog_two _ (Nat.clog_pos (by decide) hn)).trans
        (by exact_mod_cast hu))
    calc
      _ ≤ (t:ℝ) * Real.log (Real.log n) :=
        mul_le_mul_of_nonneg_right ha (Real.log_nonneg hl')
      _ ≤ (t:ℝ) * t := mul_le_mul_of_nonneg_left hlog (by positivity)
      _ = _ := by unfold g; push_cast; ring
  · unfold q D c
    rw [Nat.pow_succ B 3]
    exact le_of_eq (by ac_rfl)
  · rw [← mul_div_assoc, div_le_div_iff₀ (by positivity) (by norm_num), one_mul]
    have hc := cost_bound hh hp hk
    change (18*(h*B)^3 + B^3 * ∑ i ∈ range (g+1), (h^2)^i) * h * 32 ≤ B^4 at hc
    unfold D c q
    exact_mod_cast hc

#print axioms groups_tendsto
#print axioms label_budget
end Erdos585.Dense
