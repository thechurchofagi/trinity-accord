/- Apache-2.0. A dyadic sufficient condition for the local matrix budget. -/
import SignPattern

namespace Erdos585.Bands

private lemma cost_loss {s k : ℕ} {r d D C : ℝ} (hr : 0 ≤ r) (hd : 1 ≤ d)
    (hD : 0 ≤ D) (hc : 0 ≤ C) (hC : C ≤ ((2:ℝ)^s)^3)
    (hbase : 4*r*D*(1/d)^2 * 4 ≤ 1/2) :
    loss k r d D C ≤ (2:ℝ)^(2 + s*3) / 2^k := by
  rw [loss, ← mul_pow]
  calc
    _ ≤ 4 * ((4*r*D*(1/d)^2 * 4)^k * C) :=
      mul_le_mul_of_nonneg_left (div_le_self (by positivity) hd) (by norm_num)
    _ ≤ 4 * ((1/2:ℝ)^k * ((2:ℝ)^s)^3) :=
      mul_le_mul_of_nonneg_left (mul_le_mul
        (pow_le_pow_left₀ (by positivity) hbase k) hC hc (by positivity)) (by norm_num)
    _ = _ := by
      rw [one_div_pow, div_mul_eq_mul_div, ← mul_div_assoc, pow_add, pow_mul]
      ring

private lemma cost_patches {s t N ℓ n : ℕ} (hN : N+1 ≤ 2^t) (hl : ℓ ≤ 2^s) :
    (↑(4*ℓ*N*(N+1)^n : ℕ) : ℝ) ≤ (2:ℝ)^(2+s+t*(n+1)) ∧
    (↑(4*N*(N+1)^n : ℕ) : ℝ) ≤ (2:ℝ)^(2+t*(n+1)) := by
  have h : N * (N+1)^n ≤ 2^(t*(n+1)) := by
    rw [pow_mul, pow_succ']
    exact Nat.mul_le_mul (Nat.le_of_succ_le hN) (Nat.pow_le_pow_left hN _)
  constructor
  · have hh : 4*ℓ*N*(N+1)^n ≤ 2^(2+s+t*(n+1)) := by
      rw [pow_add, pow_add, Nat.mul_assoc (4*ℓ)]
      exact Nat.mul_le_mul (Nat.mul_le_mul_left 4 hl) h
    exact_mod_cast hh
  · have hh : 4*N*(N+1)^n ≤ 2^(2+t*(n+1)) := by
      rw [pow_add, Nat.mul_assoc 4]
      exact Nat.mul_le_mul_left 4 h
    exact_mod_cast hh

private lemma cost_column (s : ℕ) : 2+(↑(8*s : ℕ) : ℝ)^2 ≤ (2:ℝ)^(7+s*2) := by
  have h : (s:ℝ) ≤ (2:ℝ)^s := by exact_mod_cast (Nat.lt_two_pow_self (n := s)).le
  have h1 : 1 ≤ ((2:ℝ)^s)^2 := one_le_pow₀ (one_le_pow₀ (by norm_num))
  rw [pow_add, pow_mul, Nat.cast_mul, Nat.cast_ofNat]
  linarith only [h1, pow_le_pow_left₀ (Nat.cast_nonneg s) h 2]

/-- With order index s+4 and smoothing radius 8s, the projection radius
(32t+64)s compensates for the size and overlap of all patches. -/
theorem cost_rate {s t N ℓ : ℕ} {r d D C β : ℝ} (hs : 8 ≤ s)
    (hN : N+1 ≤ 2^t) (hl : ℓ ≤ 2^s) (hr : 0 ≤ r) (hd : 1 ≤ d)
    (hD : 0 ≤ D) (hc : 0 ≤ C) (hC : C ≤ ((2:ℝ)^s)^3)
    (hb : 1/(2:ℝ)^s ≤ β) (hbase : 4*r*D*(1/d)^2 * 4 ≤ 1/2) :
    let K := s+4
    let n := 8*s
    let k := (32*t+64)*s
    8 * (↑(2^K:ℕ):ℝ) *
      ((↑(4*ℓ*N*(N+1)^n:ℕ):ℝ) * (↑(4*N*(N+1)^n:ℕ):ℝ) *
        ((2+(n:ℝ)^2)^2 * loss k r d D C)) ≤ (β^2/2)^2 := by
  intro K n k
  let A := 2+s+t*(n+1)
  let B := 2+t*(n+1)
  let E := 7+s*2
  let H := 2+s*3
  have hp : 8 * (↑(2^K:ℕ):ℝ) = (2:ℝ)^(7+s) := by
    unfold K
    rw [Nat.cast_pow, Nat.cast_ofNat, pow_add, pow_add]
    ring
  have hpos : 0 < d := zero_lt_one.trans_le hd
  have hz : 0 ≤ loss k r d D C := by unfold loss; positivity
  obtain ⟨ha, hb'⟩ := cost_patches (n := n) hN hl
  have hcol := pow_le_pow_left₀ (by positivity) (cost_column s) 2
  have hexp : 7+s + (A+B + (E*2 + H)) + (s*4 + 2) ≤ k := by
    unfold A B E H n k
    nlinarith [Nat.mul_le_mul_left t hs]
  rw [hp]
  calc
    _ ≤ (2:ℝ)^(7+s) * (2^A * 2^B * ((2^E)^2 * (2^H / 2^k))) := by
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      exact mul_le_mul (mul_le_mul ha hb' (by positivity) (by positivity))
        (mul_le_mul hcol (cost_loss hr hd hD hc hC hbase) hz (by positivity))
        (by positivity) (by positivity)
    _ ≤ 1 / (2:ℝ)^(s*4 + 2) := by
      rw [← mul_div_assoc, ← mul_div_assoc, ← mul_div_assoc,
        div_le_div_iff₀ (by positivity) (by positivity), one_mul, ← pow_mul]
      simp only [← pow_add]
      exact pow_le_pow_right₀ (by norm_num) hexp
    _ = ((1/(2:ℝ)^s)^2 / 2)^2 := by
      rw [pow_add, pow_mul, div_pow, ← pow_mul (1/(2:ℝ)^s), one_div_pow, div_div]
    _ ≤ _ := by
      apply pow_le_pow_left₀ (by positivity)
      exact div_le_div_of_nonneg_right (pow_le_pow_left₀ (by positivity) hb 2) (by norm_num)

#print axioms cost_rate
end Erdos585.Bands
