/- Apache-2.0. Even moments of finite Rademacher sums. -/
import Sign

open Finset
namespace Erdos585.Rademacher
noncomputable section

private def geom (x y : ℝ) (n : ℕ) : ℝ :=
  ∑ i ∈ range (n + 1), x ^ i * y ^ (n - i)

private lemma geom_identity (x y : ℝ) (n : ℕ) :
    x ^ (n + 1) - y ^ (n + 1) = (x - y) * geom x y n := by
  let f (i : ℕ) := x ^ i * y ^ (n + 1 - i)
  calc
    _ = f (n + 1) - f 0 := by simp [f]
    _ = ∑ i ∈ range (n + 1), (f (i + 1) - f i) := (sum_range_sub f _).symm
    _ = _ := by
      unfold geom
      rw [mul_sum]
      apply sum_congr rfl
      intro i hi
      have := mem_range.mp hi
      simp only [f, show n + 1 - (i + 1) = n - i by omega,
        show n + 1 - i = n - i + 1 by omega, pow_succ]
      ring

private lemma paired_powers (x y : ℝ) (i j : ℕ) :
    x ^ i * y ^ j + y ^ i * x ^ j ≤ |x| ^ (i+j) + |y| ^ (i+j) := by
  have h : 0 ≤ (|x|^i - |y|^i) * (|x|^j - |y|^j) := by
    rcases _root_.le_total |x| |y| with hxy | hyx
    · exact mul_nonneg_of_nonpos_of_nonpos
        (sub_nonpos.mpr (pow_le_pow_left₀ (abs_nonneg _) hxy _))
        (sub_nonpos.mpr (pow_le_pow_left₀ (abs_nonneg _) hxy _))
    · exact mul_nonneg
        (sub_nonneg.mpr (pow_le_pow_left₀ (abs_nonneg _) hyx _))
        (sub_nonneg.mpr (pow_le_pow_left₀ (abs_nonneg _) hyx _))
  apply le_trans (add_le_add (le_abs_self _) (le_abs_self _))
  simp only [abs_mul, abs_pow, pow_add]
  linarith only [h]

private lemma geom_bound (x y : ℝ) (k : ℕ) :
    geom x y (2*k) + geom y x (2*k) ≤
    (2*k+1 : ℝ) * (x ^ (2*k) + y ^ (2*k)) := by
  unfold geom
  rw [← sum_add_distrib]
  calc
    _ ≤ ∑ _i ∈ range (2*k+1), (x ^ (2*k) + y ^ (2*k)) := by
      apply sum_le_sum
      intro i hi
      have h := paired_powers x y i (2*k-i)
      rw [Nat.add_sub_of_le (Nat.le_of_lt_succ (mem_range.mp hi)),
        (even_two_mul k).pow_abs, (even_two_mul k).pow_abs] at h
      exact h
    _ = _ := by simp [nsmul_eq_mul]

private lemma odd_difference (x y d : ℝ) (h : x-y = 2*d) (k : ℕ) :
    d * (x^(2*k+1) - y^(2*k+1)) ≤
    (2*k+1 : ℝ) * d^2 * (x^(2*k) + y^(2*k)) := by
  have h₁ := geom_identity x y (2*k)
  have h₂ := geom_identity y x (2*k)
  rw [h] at h₁
  rw [show y-x = -(2*d) by linarith only [h]] at h₂
  calc
    _ = d^2 * (geom x y (2*k) + geom y x (2*k)) := by
      linarith only [congrArg (d * ·) h₁, congrArg (d * ·) h₂]
    _ ≤ _ := by
      linarith only [mul_le_mul_of_nonneg_left (geom_bound x y k) (sq_nonneg d)]

variable {J : Type*}

/-- The independent uniform signs are the coordinates of a Boolean word. -/
def sgn (w : J → Bool) (j : J) : ℝ := if w j then 1 else -1

lemma sgn_sq (w : J → Bool) (j : J) : sgn w j ^ 2 = 1 := by
  unfold sgn
  split <;> norm_num

variable [DecidableEq J]

def toggle (j : J) (w : J → Bool) : J → Bool :=
  fun i => if i = j then !(w i) else w i

private lemma toggle_twice (j : J) (w : J → Bool) : toggle j (toggle j w) = w := by
  funext i
  by_cases h : i = j <;> simp [toggle, h]

def flipAt (j : J) : Equiv.Perm (J → Bool) :=
  ⟨toggle j, toggle j, toggle_twice j, toggle_twice j⟩

lemma sgn_flip (j : J) (w : J → Bool) : sgn (flipAt j w) j = -sgn w j := by
  change sgn (toggle j w) j = _
  cases h : w j <;> simp [sgn, toggle, h]

variable [Fintype J]

lemma sum_flip (j : J) (a : J → ℝ) (w : J → Bool) :
    (∑ i, sgn w i * a i) - (∑ i, sgn (flipAt j w) i * a i) = 2 * (sgn w j * a j) := by
  rw [← sum_sub_distrib, sum_eq_single j]
  · rw [sgn_flip]; ring
  · intro i _ hi
    change sgn w i * a i - sgn (toggle j w) i * a i = 0
    simp [sgn, toggle, hi]
  · simp

lemma sum_paired_le {α : Type*} [Fintype α] (e : Equiv.Perm α)
    (f g : α → ℝ) (h : ∀ w, f w + f (e w) ≤ g w + g (e w)) :
    ∑ w, f w ≤ ∑ w, g w := by
  have hs := sum_le_sum (s := univ) fun w _ => h w
  rw [sum_add_distrib, sum_add_distrib, Equiv.sum_comp e f, Equiv.sum_comp e g] at hs
  linarith only [hs]

private lemma coord_moment (a : J → ℝ) (k : ℕ) (j : J) :
    (∑ w : J → Bool, sgn w j * a j * (∑ i, sgn w i * a i) ^ (2*k+1)) ≤
    (2*k+1 : ℝ) * (a j)^2 * ∑ w : J → Bool, (∑ i, sgn w i * a i) ^ (2*k) := by
  rw [mul_sum]
  apply sum_paired_le (flipAt j)
  intro w
  have h := odd_difference _ _ _ (sum_flip j a w) k
  rw [mul_pow, sgn_sq, one_mul, mul_add] at h
  rw [sgn_flip, neg_mul, neg_mul, ← sub_eq_add_neg, ← mul_sub]
  exact h

/-- Pairing words differing at a single coordinate gives the Gaussian
recurrence as an upper bound on the even moments. -/
theorem moment_step (a : J → ℝ) (k : ℕ) :
    (∑ w : J → Bool, (∑ j, sgn w j * a j) ^ (2*(k+1))) ≤
    ((2*k+1 : ℝ) * ∑ j, (a j)^2) * ∑ w : J → Bool, (∑ j, sgn w j * a j) ^ (2*k) := by
  calc
    _ = ∑ w : J → Bool, ∑ j, sgn w j * a j * (∑ i, sgn w i * a i) ^ (2*k+1) := by
      apply sum_congr rfl
      intro w _
      rw [← sum_mul, show 2*(k+1) = 2*k+1+1 by omega, pow_succ', mul_comm]
    _ ≤ _ := by
      rw [sum_comm, mul_sum _ (fun j => (a j)^2), sum_mul]
      exact sum_le_sum fun j _ => coord_moment a k j

/-- A finite even-moment estimate in unnormalized counting measure. -/
theorem even_moment (a : J → ℝ) (k : ℕ) :
    (∑ w : J → Bool, (∑ j, sgn w j * a j) ^ (2*k)) ≤
    (Fintype.card (J → Bool) : ℝ) * ((2*k : ℝ) * ∑ j, (a j)^2)^k := by
  induction k with
  | zero => simp
  | succ k ih =>
    have h : 0 ≤ ∑ j, (a j)^2 := sum_nonneg fun _ _ => sq_nonneg _
    have h₁ : (2*k+1 : ℝ) ≤ 2*(↑(k+1) : ℝ) := by push_cast; linarith
    have h₂ : (2*k : ℝ) ≤ 2*(↑(k+1) : ℝ) := by push_cast; linarith
    apply (moment_step a k).trans
    rw [pow_succ, ← mul_assoc, mul_comm _ ((2*(↑(k+1) : ℝ)) * ∑ j, (a j)^2)]
    exact mul_le_mul (mul_le_mul_of_nonneg_right h₁ h)
      (ih.trans (mul_le_mul_of_nonneg_left
        (pow_le_pow_left₀ (by positivity) (mul_le_mul_of_nonneg_right h₂ h) k)
        (by positivity)))
      (sum_nonneg fun _ _ => (even_two_mul k).pow_nonneg _) (by positivity)

#print axioms even_moment

end
end Erdos585.Rademacher
