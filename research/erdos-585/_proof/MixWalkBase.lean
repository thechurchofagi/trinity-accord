/- Apache-2.0. Weighted L² contraction for a lazy nonreversible chain. -/
import WalkSequence
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]
    {Q : Matrix I I ℝ} {μ : I → ℝ} {C : ℝ}

def lazyQ (Q : Matrix I I ℝ) : Matrix I I ℝ := (1/2:ℝ) • (1+Q)

omit [Fintype I] in
lemma lazyQ_apply (Q : Matrix I I ℝ) (i j : I) :
    lazyQ Q i j = (1/2:ℝ) * ((if i = j then 1 else 0) + Q i j) := by
  simp [lazyQ,Matrix.one_apply]

omit [Fintype I] in
lemma lazyQ_nonneg (hq : ∀ i j, 0 ≤ Q i j) (i j : I) : 0 ≤ lazyQ Q i j := by
  rw [lazyQ_apply]
  have := hq i j
  split <;> positivity

lemma lazyQ_rows (hr : ∀ i, ∑ j, Q i j = 1) (i : I) :
    ∑ j, lazyQ Q i j = 1 := by
  simp only [lazyQ_apply,← mul_sum,sum_add_distrib,hr]
  simp
  norm_num

lemma lazyQ_stationary (hs : ∀ j, ∑ i, μ i * Q i j = μ j) (j : I) :
    ∑ i, μ i * lazyQ Q i j = μ j := by
  simp only [lazyQ_apply,← mul_assoc, mul_comm (μ _) (1/2:ℝ)]
  simp only [mul_assoc, mul_add (μ _),← mul_sum,sum_add_distrib,hs]
  simp
  ring

omit [DecidableEq I] in
private lemma integrate {A : Matrix I I ℝ}
    (hs : ∀ j, ∑ i, μ i * A i j = μ j) (f : I → ℝ) :
    (∑ i, ∑ j, μ i * A i j * f j) = ∑ j, μ j * f j := by
  rw [sum_comm]
  simp only [← sum_mul,hs]

lemma lazyQ_mean (hs : ∀ j, ∑ i, μ i * Q i j = μ j) (f : I → ℝ) :
    (∑ i, μ i * ∑ j, lazyQ Q i j * f j) = ∑ j, μ j * f j := by
  simpa only [mul_assoc,mul_sum] using integrate (lazyQ_stationary hs) f

private lemma row_bound (hq : ∀ i j, 0 ≤ Q i j) (hr : ∀ i, ∑ j, Q i j = 1)
    (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (f : I → ℝ) (i : I) :
    μ i * (∑ j, lazyQ Q i j * f j)^2 + 1/4 * (∑ j, μ i * Q i j * (f i-f j)^2) ≤
    1/2 * (μ i * (f i)^2 + ∑ j, μ i * Q i j * (f j)^2) := by
  let b := ∑ j, lazyQ Q i j * f j
  have hb : b = ∑ j, Q i j * ((f i+f j)/2) := by
    unfold b
    simp only [lazyQ_apply,mul_assoc,add_mul,← mul_sum,sum_add_distrib,ite_mul,one_mul,zero_mul,
      sum_ite_eq,mem_univ,ite_true,mul_div_assoc',mul_add,← sum_div,← sum_mul,hr]
    ring
  have hi : 0 ≤ μ i := by linarith [(hm i).1]
  have hh : 0 ≤ ∑ j, μ i * Q i j * (((f i+f j)/2)-b)^2 :=
    sum_nonneg fun j _ => mul_nonneg (mul_nonneg hi (hq _ _)) (sq_nonneg _)
  have he : ∀ j, μ i * Q i j * (((f i+f j)/2)-b)^2 =
      Q i j * (μ i * (f i)^2/2 + μ i*b^2) + (μ i * Q i j * (f j)^2)/2 -
      (μ i * Q i j * (f i-f j)^2)/4 - (2*μ i*b) * (Q i j * ((f i+f j)/2)) := by
    intro j
    ring
  simp only [he,sum_sub_distrib,sum_add_distrib,← sum_mul,hr,← mul_sum,← sum_div,← hb] at hh
  change μ i * b^2 + _ ≤ _
  linarith only [hh]

theorem lazyQ_dissipation (hq : ∀ i j, 0 ≤ Q i j) (hr : ∀ i, ∑ j, Q i j = 1)
    (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (hs : ∀ j, ∑ i, μ i * Q i j = μ j)
    (f : I → ℝ) :
    (∑ i, μ i * (∑ j, lazyQ Q i j * f j)^2) +
      1/4 * (∑ i, ∑ j, μ i * Q i j * (f i-f j)^2) ≤ ∑ i, μ i*(f i)^2 := by
  have hh := sum_le_sum (s:=univ) (fun i _ => row_bound hq hr hm f i)
  rw [sum_add_distrib,← mul_sum,← mul_sum,sum_add_distrib,integrate hs (fun i => f i ^ 2)] at hh
  exact hh.trans_eq (by ring)

#print axioms lazyQ_dissipation
end
end Erdos585.Switching
