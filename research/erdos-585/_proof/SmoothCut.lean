/- Apache-2.0. Clipped tests for flows across a cut, with an energy-weighted estimate. -/
import Transfer

open Finset
namespace Erdos585.Rademacher
open Erdos585.Energy
noncomputable section

def ramp (t : ℝ) : ℝ := max 0 (min 1 (2*t-1/2))

private lemma ramp_eq (a t : ℝ) (ht : t=0 ∨ t=1) (ha : |a-t| ≤ 1/4) : ramp a = t := by
  rw [abs_le] at ha
  unfold ramp
  rcases ht with rfl | rfl
  · exact max_eq_left (min_le_of_right_le (by linarith))
  · rw [min_eq_left (by linarith : (1:ℝ) ≤ 2*a-1/2), max_eq_right zero_le_one]

theorem ramp_error (a t : ℝ) (ht : t=0 ∨ t=1) : |ramp a - t| ≤ 16*(a-t)^2 := by
  by_cases ha : |a-t| ≤ 1/4
  · rw [ramp_eq a t ht ha, sub_self, abs_zero]
    positivity
  calc
    _ ≤ (1:ℝ) := by
      have hl : 0 ≤ ramp a := le_max_left _ _
      have hu : ramp a ≤ 1 := max_le zero_le_one (min_le_left _ _)
      rcases ht with rfl | rfl <;> rw [abs_le] <;> constructor <;> linarith
    _ ≤ _ := by
      have hh := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 1/4) (le_of_not_ge ha) 2
      rw [sq_abs] at hh
      linarith only [hh]

theorem ramp_grad (a b t : ℝ) (ht : t=0 ∨ t=1) :
    |ramp a-ramp b| ≤ 8 * |a-b| * (|a-t| + |a-b|) := by
  by_cases h : |a-t| + |a-b| ≤ 1/4
  · have ha : |a-t| ≤ 1/4 := (le_add_of_nonneg_right (abs_nonneg _)).trans h
    have hb : |b-t| ≤ 1/4 := by
      apply (abs_sub_le b a t).trans
      rwa [abs_sub_comm b a, add_comm]
    rw [ramp_eq a t ht ha, ramp_eq b t ht hb, sub_self, abs_zero]
    positivity
  have hh : |ramp a-ramp b| ≤ 2 * |a-b| := by
    unfold ramp
    apply (abs_max_sub_max_le_max _ _ _ _).trans
    refine max_le (by rw [sub_self, abs_zero]; positivity) ?_
    apply (abs_min_sub_min_le_max _ _ _ _).trans
    refine max_le (by rw [sub_self, abs_zero]; positivity) ?_
    rw [show (2*a-1/2)-(2*b-1/2) = 2*(a-b) by ring, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  apply hh.trans
  linarith only [mul_le_mul_of_nonneg_left (le_of_not_ge h) (abs_nonneg (a-b))]

theorem ramp_flux {V I : Type*} (F : Finset I) (x y : I → V) (f g u : V → ℝ)
    (hf : ∀v, f v=0 ∨ f v=1) :
    (∑ i∈F, grad x y (fun v => ramp (g v)) i * grad x y u i)^2 ≤
      256 * (∑ i∈F, ((u (x i))^2+(u (y i))^2) * (grad x y g i)^2) *
        (vol F x y (fun v => g v - f v) + en F x y g) := by
  let p := fun i => |grad x y u i| * |grad x y g i|
  let q := fun i => |g (x i)-f (x i)| + |grad x y g i|
  have hsum : |∑ i∈F, grad x y (fun v => ramp (g v)) i * grad x y u i| ≤
      8 * ∑ i∈F, p i * q i := by
    apply (abs_sum_le_sum_abs _ _).trans
    rw [mul_sum]
    apply sum_le_sum
    intro i _
    rw [abs_mul]
    apply (mul_le_mul_of_nonneg_right
      (ramp_grad (g (x i)) (g (y i)) (f (x i)) (hf _)) (abs_nonneg _)).trans
    unfold p q grad
    exact le_of_eq (by ring)
  have hp : ∑ i∈F, (p i)^2 ≤
      2 * ∑ i∈F, ((u (x i))^2+(u (y i))^2) * (grad x y g i)^2 := by
    rw [mul_sum]
    apply sum_le_sum
    intro i _
    dsimp only [p]
    rw [mul_pow, sq_abs, sq_abs, ← mul_assoc]
    apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
    unfold grad
    linarith only [sq_nonneg (u (x i)+u (y i))]
  have hq : ∑ i∈F, (q i)^2 ≤ 2 * (vol F x y (fun v => g v - f v) + en F x y g) := by
    unfold vol en
    rw [← sum_add_distrib, mul_sum]
    apply sum_le_sum
    intro i _
    dsimp only [q, grad]
    have h := sq_nonneg (|g (x i)-f (x i)| - |g (x i)-g (y i)|)
    rw [sub_sq, sq_abs, sq_abs] at h
    rw [add_sq, sq_abs, sq_abs]
    linarith only [h, sq_nonneg (g (y i)-f (y i))]
  have hb := pow_le_pow_left₀ (abs_nonneg _) hsum 2
  rw [sq_abs, mul_pow] at hb
  apply hb.trans
  have hmul := mul_le_mul hp hq (sum_nonneg fun _ _ => sq_nonneg _)
    ((sum_nonneg fun _ _ => sq_nonneg _).trans hp)
  apply (mul_le_mul_of_nonneg_left ((sum_mul_sq_le_sq_mul_sq F p q).trans hmul)
    (sq_nonneg 8)).trans
  exact le_of_eq (by ring)

#print axioms ramp_error
#print axioms ramp_grad
#print axioms ramp_flux
end
end Erdos585.Rademacher
