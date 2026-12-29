/- Apache-2.0. Decay of centered columns without a reversibility hypothesis. -/
import MixWalkBase
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]
    {Q : Matrix I I ℝ} {μ : I → ℝ} {C : ℝ}

omit [DecidableEq I] in
private lemma norm_min (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (f : I → ℝ)
    (hf : ∑ i, μ i * f i = 0) (a : ℝ) :
    ∑ i, μ i * (f i)^2 ≤ ∑ i, μ i * (f i-a)^2 := by
  calc
    _ = ∑ i, (μ i * (f i)^2 - μ i * f i * (2*a)) := by
      rw [sum_sub_distrib,← sum_mul,hf,zero_mul,sub_zero]
    _ ≤ _ := by
      apply sum_le_sum
      intro i _
      linarith only [mul_nonneg (show 0 ≤ μ i by linarith [(hm i).1]) (sq_nonneg a)]

theorem lazyQ_contract (hq : ∀ i j, 0 ≤ Q i j) (hr : ∀ i, ∑ j, Q i j = 1)
    (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (hs : ∀ j, ∑ i, μ i * Q i j = μ j)
    (hc : 1 ≤ C) (hp : ∀ f : I → ℝ, ∃ a : ℝ, (∑ i, μ i*(f i-a)^2) ≤
      C * ∑ i, ∑ j, μ i * Q i j * (f i-f j)^2)
    (f : I → ℝ) (hf : ∑ i, μ i * f i = 0) :
    (∑ i, μ i * (∑ j, lazyQ Q i j * f j)^2) ≤
      Real.exp (-(1/(4*C))) * ∑ i, μ i*(f i)^2 := by
  have hc' : 0 < C := by linarith
  obtain ⟨a,ha⟩ := hp f
  have hg := (div_le_iff₀' hc').mpr ((norm_min hm f hf a).trans ha)
  have ht : 0 ≤ ∑ i, μ i * (f i)^2 :=
    sum_nonneg fun i _ => mul_nonneg (by linarith [(hm i).1]) (sq_nonneg _)
  have hw := lazyQ_dissipation hq hr hm hs f
  refine le_trans ?_ (mul_le_mul_of_nonneg_right (Real.add_one_le_exp (-(1/(4*C)))) ht)
  rw [show (-(1/(4*C))+1) * ∑ i, μ i*(f i)^2 =
    (∑ i, μ i*(f i)^2) - ((∑ i, μ i*(f i)^2)/C)/4 by field_simp; ring]
  linarith only [hw,hg]

def deviation (Q : Matrix I I ℝ) (μ : I → ℝ) (y : I) (m : ℕ) (i : I) : ℝ :=
  (lazyQ Q ^ m) i y - μ y / (∑ j, μ j)

lemma deviation_next (hr : ∀ i, ∑ j, Q i j = 1) (μ : I → ℝ) (y : I) (m : ℕ) (i : I) :
    deviation Q μ y (m+1) i = ∑ j, lazyQ Q i j * deviation Q μ y m j := by
  simp only [deviation,pow_succ',Matrix.mul_apply,mul_sub,sum_sub_distrib,← sum_mul,
    lazyQ_rows hr,one_mul]

variable [Nonempty I]

omit [DecidableEq I] [Nonempty I] in
lemma mass_bounds (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) :
    (Fintype.card I:ℝ)/2 ≤ ∑ i, μ i ∧ ∑ i, μ i ≤ (Fintype.card I:ℝ) := by
  have h₁ := sum_le_sum (s:=univ) (fun i _ => (hm i).1)
  have h₂ := sum_le_sum (s:=univ) (fun i _ => (hm i).2)
  rw [sum_const,card_univ,nsmul_eq_mul] at h₁ h₂
  constructor <;> linarith

omit [DecidableEq I] in
lemma mass_pos (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) : 0 < ∑ i, μ i :=
  lt_of_lt_of_le (by positivity) (mass_bounds hm).1

lemma deviation_mean (hr : ∀ i, ∑ j, Q i j = 1) (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1)
    (hs : ∀ j, ∑ i, μ i * Q i j = μ j) (y : I) (m : ℕ) :
    ∑ i, μ i * deviation Q μ y m i = 0 := by
  induction m with
  | zero =>
    simp only [deviation,pow_zero,Matrix.one_apply,mul_sub,sum_sub_distrib,mul_ite,mul_zero,
      mul_one,sum_ite_eq',mem_univ,ite_true,← sum_mul,mul_div_cancel₀ _ (mass_pos hm).ne',
      sub_self]
  | succ m ih =>
    simp only [deviation_next hr]
    exact (lazyQ_mean hs _).trans ih

theorem deviation_bound (hq : ∀ i j, 0 ≤ Q i j) (hr : ∀ i, ∑ j, Q i j = 1)
    (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (hs : ∀ j, ∑ i, μ i * Q i j = μ j)
    (hc : 1 ≤ C) (hp : ∀ f : I → ℝ, ∃ a : ℝ, (∑ i, μ i*(f i-a)^2) ≤
      C * ∑ i, ∑ j, μ i * Q i j * (f i-f j)^2)
    (y : I) (m : ℕ) :
    (∑ i, μ i * (deviation Q μ y m i)^2) ≤ Real.exp (-((m:ℝ)/(4*C))) := by
  induction m with
  | zero =>
    have hb := norm_min hm _ (deviation_mean hr hm hs y 0) (-(μ y / ∑ j, μ j))
    refine hb.trans ?_
    simp only [deviation,pow_zero,Matrix.one_apply,sub_neg_eq_add,sub_add_cancel,
      ite_pow,one_pow,zero_pow (by decide : 2 ≠ 0),mul_ite,mul_one,mul_zero,sum_ite_eq',
      mem_univ,ite_true,Nat.cast_zero,zero_div,neg_zero,Real.exp_zero]
    exact (hm y).2
  | succ m ih =>
    have hh := lazyQ_contract hq hr hm hs hc hp _ (deviation_mean hr hm hs y m)
    simp only [deviation_next hr]
    refine hh.trans ((mul_le_mul_of_nonneg_left ih (Real.exp_pos _).le).trans_eq ?_)
    rw [← Real.exp_add, Nat.cast_succ,add_div]
    ring_nf

#print axioms lazyQ_contract
#print axioms deviation_bound
end
end Erdos585.Switching
