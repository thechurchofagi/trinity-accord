/- Apache-2.0. A symmetric stochastic kernel on an almost regular graph.
   The diagonal absorbs the missing degree. -/
import LinkSupply
namespace Erdos585.Link
open Finset SimpleGraph Common Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C : ℝ}

def poolStep (H : SimpleGraph V) [DecidableRel H.Adj] (d : ℝ) : Matrix V V ℝ :=
  Matrix.of fun x y => (if x = y then 1 - H.degree x/d else 0) +
    if H.Adj x y then 1/d else 0

lemma poolStep_symm (H : SimpleGraph V) [DecidableRel H.Adj] (d : ℝ) (x y : V) :
    poolStep H d x y = poolStep H d y x := by
  by_cases he : x = y
  · rw [he]
  · simp only [poolStep,Matrix.of_apply,ite_eq_right he,ite_eq_right (Ne.symm he),H.adj_comm x y]

lemma poolStep_nonneg (hd : 0 < d) (h : ∀ x, (H.degree x:ℝ) ≤ d) (x y : V) :
    0 ≤ poolStep H d x y := by
  rw [poolStep,Matrix.of_apply]
  apply add_nonneg
  · split
    · exact sub_nonneg.mpr ((div_le_one hd).mpr (h _))
    · exact le_rfl
  · split <;> positivity

lemma poolStep_rows (H : SimpleGraph V) [DecidableRel H.Adj] (d : ℝ) (x : V) :
    ∑ y, poolStep H d x y = 1 := by
  have ha : univ.filter (H.Adj x) = H.neighborFinset x := by ext; simp
  simp only [poolStep,Matrix.of_apply,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]
  rw [← sum_filter,ha,sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree]
  ring

lemma poolStep_energy (H : SimpleGraph V) [DecidableRel H.Adj] (d : ℝ)
    (f : V → ℝ) (x : V) :
    (∑ y, poolStep H d x y * (f x-f y)^2) =
      (∑ y ∈ H.neighborFinset x, (f x-f y)^2) / d := by
  have ha : univ.filter (H.Adj x) = H.neighborFinset x := by ext; simp
  simp only [poolStep,Matrix.of_apply,add_mul,ite_mul,zero_mul,sum_add_distrib,
    sum_ite_eq,mem_univ,ite_true,sub_self,zero_pow (by decide : 2 ≠ 0),mul_zero,zero_add]
  rw [← sum_filter,ha,← mul_sum]
  ring

theorem poolStep_poincare {p : V → Prop} [DecidablePred p]
    (hb : ∀ x y, H.Adj x y → (p x ↔ ¬p y))
    (hd : 0 < d) (hl : ∀ x, d/8 ≤ (H.degree x:ℝ))
    (hp : Gap H p C) (f : V → ℝ) :
    ∃ a : ℝ, (∑ x, (f x-a)^2) ≤ (4*C)*∑ x, ∑ y, poolStep H d x y * (f x-f y)^2 := by
  obtain ⟨a,ha⟩ := hp f
  refine ⟨a,?_⟩
  apply le_of_mul_le_mul_left _ (show 0 < d/8 by positivity)
  calc
    _ ≤ ∑ x, (H.degree x:ℝ)*(f x-a)^2 := by
      rw [mul_sum]
      exact sum_le_sum fun x _ => mul_le_mul_of_nonneg_right (hl x) (sq_nonneg _)
    _ ≤ _ := ha.trans_eq (by
      simp_rw [poolStep_energy]
      rw [← sum_div,energy_twice H p hb]
      field_simp
      ring)

#print axioms poolStep_rows
#print axioms poolStep_poincare
end
end Erdos585.Link
