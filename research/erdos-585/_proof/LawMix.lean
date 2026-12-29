/- Apache-2.0. Mixing of the original transition matrix from the
   two-function Poincare inequality on a bipartite graph. -/
import TurnStage

namespace Erdos585.Weave
open Finset
noncomputable section

variable {I : Type} [Fintype I] {P : Matrix I I ℝ} {C : ℝ}

private lemma law_integrate (hc : ∀ j, ∑ i, P i j = 1) (g : I → ℝ) :
    (∑ i, ∑ j, P i j * g j) = ∑ j, g j := by
  rw [sum_comm]
  simp only [← sum_mul,hc,one_mul]

private lemma law_center (f : I → ℝ) (hf : ∑ i, f i = 0) (z : ℝ) :
    (∑ i, (f i)^2) ≤ ∑ i, (f i-z)^2 := by
  calc
    _ = ∑ i, ((f i)^2 - f i * (2*z)) := by
      rw [sum_sub_distrib,← sum_mul,hf,zero_mul,sub_zero]
    _ ≤ _ := by
      apply sum_le_sum
      intro i _
      linarith only [sq_nonneg z]

/-- With f = Pg the energy is the exact drop of the squared norm. -/
private lemma law_dissipation (hr : ∀ i, ∑ j, P i j = 1) (hc : ∀ j, ∑ i, P i j = 1)
    (f g : I → ℝ) (hf : ∀ i, f i = ∑ j, P i j * g j) :
    (∑ i, ∑ j, P i j * (f i-g j)^2) = (∑ j, (g j)^2) - ∑ i, (f i)^2 := by
  rw [← law_integrate hc (fun j => (g j)^2),← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  have he (j) : P i j * (f i-g j)^2 =
      P i j * (g j)^2 - 2*f i * (P i j * g j) + P i j * (f i)^2 := by ring
  simp only [he,sum_sub_distrib,sum_add_distrib,← sum_mul,hr,← mul_sum,← hf]
  ring

private lemma law_contract (hn : ∀ i j, 0 ≤ P i j)
    (hr : ∀ i, ∑ j, P i j = 1) (hc : ∀ j, ∑ i, P i j = 1)
    (hC : 1 ≤ C) (hgap : ∀ f g : I → ℝ, ∃ z : ℝ,
      (∑ i, (f i-z)^2) ≤ C * ∑ i, ∑ j, P i j * (f i-g j)^2)
    (f g : I → ℝ) (hf : ∀ i, f i = ∑ j, P i j * g j) (hm : ∑ i, f i = 0) :
    (∑ i, (f i)^2) ≤ Real.exp (-(1/(4*C))) * ∑ i, (g i)^2 := by
  have hC' : 0 < C := zero_lt_one.trans_le hC
  obtain ⟨z,hz⟩ := hgap f g
  have hh := (law_center f hm z).trans hz
  have hd : 0 ≤ ∑ i, ∑ j, P i j * (f i-g j)^2 :=
    sum_nonneg fun i _ => sum_nonneg fun j _ => mul_nonneg (hn i j) (sq_nonneg _)
  rw [law_dissipation hr hc f g hf] at hh hd
  have ht : (∑ i, (g i)^2)/(4*C) ≤ (∑ i, (g i)^2) - ∑ i, (f i)^2 := by
    rw [div_le_iff₀' (by positivity : 0 < 4*C)]
    linarith only [hh,hd,mul_le_mul_of_nonneg_right hC hd]
  refine le_trans ?_ (mul_le_mul_of_nonneg_right (Real.add_one_le_exp (-(1/(4*C))))
    (sum_nonneg fun i _ => sq_nonneg (g i)))
  rw [add_mul,neg_mul,one_mul,one_div,inv_mul_eq_div]
  linarith only [ht]

variable [DecidableEq I] [Nonempty I]

private def lawDev (P : Matrix I I ℝ) (y : I) (m : ℕ) (i : I) : ℝ :=
  (P^m) i y - 1 / (Fintype.card I:ℝ)

private lemma law_decay (hn : ∀ i j, 0 ≤ P i j)
    (hr : ∀ i, ∑ j, P i j = 1) (hc : ∀ j, ∑ i, P i j = 1)
    (hC : 1 ≤ C) (hgap : ∀ f g : I → ℝ, ∃ z : ℝ,
      (∑ i, (f i-z)^2) ≤ C * ∑ i, ∑ j, P i j * (f i-g j)^2)
    (y : I) (m : ℕ) :
    (∑ i, lawDev P y m i) = 0 ∧
      (∑ i, (lawDev P y m i)^2) ≤ Real.exp (-((m:ℝ)/(4*C))) := by
  induction m with
  | zero =>
    have hcard : (0:ℝ) < Fintype.card I := by positivity
    have hm : (∑ i, lawDev P y 0 i) = 0 := by
      simp only [lawDev,pow_zero,Matrix.one_apply,sum_sub_distrib,sum_const,card_univ,
        nsmul_eq_mul,sum_ite_eq',mem_univ,ite_true,mul_div_cancel₀ _ hcard.ne',sub_self]
    refine ⟨hm,(law_center _ hm (-(1 / (Fintype.card I:ℝ)))).trans ?_⟩
    simp only [lawDev,pow_zero,Matrix.one_apply,sub_neg_eq_add,sub_add_cancel,
      ite_pow,one_pow,zero_pow (by decide : 2 ≠ 0),sum_ite_eq',mem_univ,ite_true,
      Nat.cast_zero,zero_div,neg_zero,Real.exp_zero,le_refl]
  | succ m ih =>
    have hf (i) : lawDev P y (m+1) i = ∑ j, P i j * lawDev P y m j := by
      simp only [lawDev,pow_succ',Matrix.mul_apply,mul_sub,sum_sub_distrib,← sum_mul,hr,one_mul]
    have hm : (∑ i, lawDev P y (m+1) i) = 0 := by
      simp only [hf,law_integrate hc,ih.1]
    refine ⟨hm,(law_contract hn hr hc hC hgap _ _ hf hm).trans
      ((mul_le_mul_of_nonneg_left ih.2 (Real.exp_pos _).le).trans_eq ?_)⟩
    rw [← Real.exp_add,Nat.cast_succ,add_div]
    ring_nf

/-- After the mixing threshold any two entries, even at different times
    and with different endpoints, are positive and comparable. -/
theorem law_mix (hn : ∀ i j, 0 ≤ P i j)
    (hr : ∀ i, ∑ j, P i j = 1) (hc : ∀ j, ∑ i, P i j = 1)
    (hC : 1 ≤ C) (hgap : ∀ f g : I → ℝ, ∃ z : ℝ,
      (∑ i, (f i-z)^2) ≤ C * ∑ i, ∑ j, P i j * (f i-g j)^2)
    {k N : ℕ} (ht : 32*(Fintype.card I:ℝ)^2 ≤ Real.exp ((k:ℝ)/(4*C))) (hN : k ≤ N) :
    ∀ t : ℕ, k ≤ t → ∀ i j u v, 0 < (P^N) u v ∧ (P^t) i j ≤ 16*(P^N) u v := by
  have hcard : (0:ℝ) < Fintype.card I := by positivity
  have error (m : ℕ) (hm : k ≤ m) (x y : I) :
      |(P^m) x y - 1/(Fintype.card I:ℝ)| ≤ 1/(Fintype.card I:ℝ)/4 := by
    have he : 32*(Fintype.card I:ℝ)^2 ≤ Real.exp ((m:ℝ)/(4*C)) :=
      ht.trans (Real.exp_le_exp.mpr
        (div_le_div_of_nonneg_right (Nat.cast_le.mpr hm) (by linarith only [hC])))
    have hd := (law_decay hn hr hc hC hgap y m).2
    rw [Real.exp_neg] at hd
    have hx : (lawDev P y m x)^2 ≤ (32*(Fintype.card I:ℝ)^2)⁻¹ := by
      refine le_trans ?_ (hd.trans (inv_anti₀ (by positivity) he))
      exact single_le_sum (f := fun i => (lawDev P y m i)^2) (fun i _ => sq_nonneg _)
        (mem_univ x)
    have hs : (32*(Fintype.card I:ℝ)^2)⁻¹ = 1/2 * (1/(Fintype.card I:ℝ)/4)^2 := by
      field_simp
      ring
    rw [hs,← sq_abs] at hx
    apply le_of_sq_le_sq _ (by positivity)
    change |lawDev P y m x|^2 ≤ _
    linarith only [hx,sq_nonneg |lawDev P y m x|]
  intro t hkt i j u v
  have h₁ := (abs_le.mp (error N hN u v)).1
  have h₂ := (abs_le.mp (error t hkt i j)).2
  constructor <;> linarith only [h₁,h₂,show 0 < 1/(Fintype.card I:ℝ) by positivity]

#print axioms law_mix
end
end Erdos585.Weave
