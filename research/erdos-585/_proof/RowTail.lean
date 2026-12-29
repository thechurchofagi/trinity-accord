/- Apache-2.0. Even moments of bounded centered variables from the
   finite orthogonality identities for the sums with one term removed. -/
import RepairJoint

namespace Erdos585.Common
open Finset

private lemma tail_difference (x y : ℝ) (n : ℕ) :
    |x^(n+1) - y^(n+1)| ≤ (n+1:ℝ) * (max |x| |y|)^n * |x-y| := by
  let M := max |x| |y|
  have hx : |x| ≤ M := le_max_left _ _
  have hy : |y| ≤ M := le_max_right _ _
  have hm := (abs_nonneg x).trans hx
  induction n with
  | zero => simp
  | succ n ih =>
    have hid : x^(n+1+1) - y^(n+1+1) =
        x^(n+1) * (x-y) + y * (x^(n+1)-y^(n+1)) := by
      rw [pow_succ x (n+1), pow_succ y (n+1)]
      ring
    rw [hid]
    apply (abs_add_le _ _).trans
    rw [abs_mul,abs_mul,abs_pow]
    apply (add_le_add (mul_le_mul_of_nonneg_right
        (pow_le_pow_left₀ (abs_nonneg x) hx _) (abs_nonneg (x-y)))
      (mul_le_mul hy ih (abs_nonneg _) hm)).trans
    unfold M
    push_cast
    rw [pow_succ]
    exact le_of_eq (by ring)

private lemma positive_tangent (x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) (k : ℕ) :
    y^(k+1) + (k+1:ℝ)*y^k*(x-y) ≤ x^(k+1) := by
  induction k with
  | zero => simp
  | succ k ih =>
    have h : 0 ≤ (x-y)*(x^(k+1)-y^(k+1)) := by
      rcases _root_.le_total x y with h|h
      · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr h)
          (sub_nonpos.mpr (pow_le_pow_left₀ hx h _))
      · exact mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr (pow_le_pow_left₀ hy h _))
    push_cast
    simp only [pow_succ] at h ih ⊢
    linarith only [h,mul_le_mul_of_nonneg_left ih hy]

private lemma even_tangent (x y : ℝ) (k : ℕ) :
    y^(2*(k+1)) + (2*((k:ℝ)+1))*((x-y)*y^(2*k+1)) ≤ x^(2*(k+1)) := by
  have h := positive_tangent (x^2) (y^2) (sq_nonneg x) (sq_nonneg y) k
  have h' := mul_nonneg (show 0 ≤ ((k:ℝ)+1)*(y^2)^k by positivity) (sq_nonneg (x-y))
  rw [pow_succ _ (2*k),pow_mul,pow_mul,pow_mul]
  rw [pow_succ (y^2) k,pow_succ (x^2) k] at h ⊢
  linarith only [h,h']

variable {W : Type*} [Fintype W]

private lemma erase_power (a x y : W → ℝ)
    (h : ∀ w, x w - y w = a w)
    (hc : ∀ n : ℕ, ∑ w, a w * (y w)^n = 0) (k : ℕ) :
    ∑ w, (y w)^(2*k) ≤ ∑ w, (x w)^(2*k) := by
  cases k with
  | zero => simp
  | succ k =>
    have h' (w : W) (_ : w ∈ univ) := even_tangent (x w) (y w) k
    have ht := sum_le_sum h'
    simp_rw [h] at ht
    rwa [sum_add_distrib,← mul_sum,hc,mul_zero,add_zero] at ht

private lemma scalar_step (a x y : W → ℝ) (h : ∀ w, x w - y w = a w)
    (B : ℝ) (ha : ∀ w, |a w| ≤ B)
    (hc : ∀ n : ℕ, ∑ w, a w * (y w)^n = 0) (k : ℕ) :
    ∑ w, a w * (x w)^(2*k+1) ≤
      (2 * (2*k+1:ℝ) * B^2) * ∑ w, (x w)^(2*k) := by
  let c : ℝ := (2*k+1:ℝ)*B^2
  have hcn : 0 ≤ c := by unfold c; positivity
  have hs (w : W) (_ : w ∈ univ) :
      a w * (x w)^(2*k+1) - a w * (y w)^(2*k+1) ≤
        c * ((x w)^(2*k) + (y w)^(2*k)) := by
    have hn (z : ℝ) := (even_two_mul k).pow_nonneg z
    have hm : (max |x w| |y w|)^(2*k) ≤ (x w)^(2*k) + (y w)^(2*k) := by
      rcases _root_.le_total |x w| |y w| with hxy | hyx
      · rw [max_eq_right hxy,(even_two_mul k).pow_abs]
        exact le_add_of_nonneg_left (hn _)
      · rw [max_eq_left hyx,(even_two_mul k).pow_abs]
        exact le_add_of_nonneg_right (hn _)
    rw [← mul_sub]
    apply (le_abs_self _).trans
    rw [abs_mul]
    have hh := tail_difference (x w) (y w) (2*k)
    rw [h w] at hh
    push_cast at hh
    apply (mul_le_mul_of_nonneg_left hh (abs_nonneg _)).trans
    apply le_trans _ (mul_le_mul_of_nonneg_left hm hcn)
    unfold c
    have ha' := pow_le_pow_left₀ (abs_nonneg _) (ha w) 2
    linarith only [mul_le_mul_of_nonneg_left ha'
      (show 0 ≤ ((2:ℝ)*k+1)*(max |x w| |y w|)^(2*k) by positivity)]
  have ht := sum_le_sum hs
  rw [sum_sub_distrib,hc,sub_zero,← mul_sum,sum_add_distrib] at ht
  apply ht.trans
  rw [mul_assoc 2 _ (B^2)]
  linarith only [mul_le_mul_of_nonneg_left (erase_power a x y h hc k) hcn]

/-- The counting-measure bound only needs orthogonality to powers of the
sum of remaining variables. No assumption on the size of the probability
space or on the equality of the marginal distributions is required. -/
theorem independent_moment {V : Type*} [DecidableEq V] (a : V → W → ℝ)
    (S : Finset V) (B : ℝ) (hb : 0 ≤ B) (ha : ∀ i∈S, ∀ w, |a i w| ≤ B)
    (hc : ∀ i ∈ S, ∀ k : ℕ, ∑ w, a i w * (∑ j ∈ S.erase i, a j w)^k = 0)
    (p : ℕ) :
    ∑ w, (∑ i∈S, a i w)^(2*p) ≤
      (Fintype.card W:ℝ) * (16*(p:ℝ)*B^2*S.card)^p := by
  induction p with
  | zero => simp
  | succ k ih =>
    let x (w : W) := ∑ j ∈ S, a j w
    let c := 2 * (2*k+1:ℝ) * B^2
    let d := 16 * (↑(k+1):ℝ) * B^2 * (S.card : ℝ)
    have hi (i : V) (h : i ∈ S) :
        ∑ w, a i w * (x w)^(2*k+1) ≤ c * ∑ w, (x w)^(2*k) := by
      let y (w : W) := ∑ j ∈ S.erase i, a j w
      apply scalar_step (a i) x y _ B (ha i h) (hc i h)
      intro w
      exact sub_eq_iff_eq_add.mpr (add_sum_erase S (fun j => a j w) h).symm
    have hc' : (S.card:ℝ) * c ≤ d := by
      unfold c d
      push_cast
      have h : 2 * (2*k+1:ℝ) ≤ 16 * (k+1:ℝ) := by linarith only [Nat.cast_nonneg (α:=ℝ) k]
      exact (mul_comm _ _).le.trans
        (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right h (pow_nonneg hb 2)) (Nat.cast_nonneg _))
    have hd : 16*(k:ℝ)*B^2*S.card ≤ d := by
      unfold d
      push_cast
      gcongr
      linarith
    have hn : 0 ≤ d := by unfold d; positivity
    calc
      _ = ∑ i∈S, ∑ w, a i w * (x w)^(2*k+1) := by
        rw [sum_comm]
        apply sum_congr rfl
        intro w _
        rw [← sum_mul, show 2*(k+1) = 2*k+1+1 by omega, pow_succ']
      _ ≤ ∑ _i∈S, c * ∑ w, (x w)^(2*k) := sum_le_sum hi
      _ ≤ d*((Fintype.card W:ℝ) * d^k) := by
        rw [sum_const,nsmul_eq_mul,← mul_assoc]
        exact mul_le_mul hc' (ih.trans (mul_le_mul_of_nonneg_left
          (pow_le_pow_left₀ (by positivity) hd _) (Nat.cast_nonneg _)))
          (sum_nonneg fun _ _ => (even_two_mul k).pow_nonneg _) hn
      _ = _ := by unfold d; ring

#print axioms independent_moment
end Erdos585.Common
