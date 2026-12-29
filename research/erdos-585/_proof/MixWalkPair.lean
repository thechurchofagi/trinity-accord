/- Apache-2.0. Normalize weighted matching moves, retaining the same
   Poincare constant after contracting both ends of each pair. -/
import MixWalk
import RevPair
import SlideWindow

namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {p : Matrix I I ℝ} {a C : ℝ}

omit [Fintype I] in
private lemma Q_formula (hu : ∀ i j, p i j < 1) (σ : Equiv.Perm I) (i j : I) :
    (1 - p i (σ i))*Q p σ i j = p i (σ j) - (if i = j then p i (σ j) else 0) := by
  simp only [Q,Matrix.of_apply]
  by_cases hij : i = j
  · simp [hij]
  · rw [ite_eq_right hij, ite_eq_right hij, sub_zero, mul_div_cancel₀ _ (sub_pos.mpr (hu i (σ i))).ne']

theorem Q_props (hp : ∀ i j, 0 ≤ p i j ∧ p i j ≤ a/2)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (ha : a ≤ 1/1000000) (hC : 1 ≤ C)
    (hg : ∀ f g : I → ℝ, ∃ z : ℝ, (∑ i, (f i-z)^2) ≤ C * ∑ i, ∑ j, p i j * (f i-g j)^2)
    (σ : Equiv.Perm I) :
    (∀ i j, 0 ≤ Q p σ i j ∧ Q p σ i j ≤ a) ∧
    (∀ i, Q p σ i i = 0) ∧
    (∀ i, ∑ j, Q p σ i j = 1) ∧
    (∀ i, 1/2 ≤ 1 - p i (σ i) ∧ 1 - p i (σ i) ≤ 1) ∧
    (∀ j, ∑ i, (1 - p i (σ i)) * Q p σ i j = 1 - p j (σ j)) ∧
    (∀ f : I → ℝ, ∃ z : ℝ, (∑ i, (1 - p i (σ i))*(f i-z)^2) ≤
      C * ∑ i, ∑ j, (1 - p i (σ i)) * Q p σ i j * (f i-f j)^2) := by
  have hu (i j : I) : p i j < 1 := by linarith only [ha,(hp i j).2]
  have hm (i : I) : 1/2 ≤ 1 - p i (σ i) ∧ 1 - p i (σ i) ≤ 1 := by
    constructor <;> linarith only [ha,(hp i (σ i)).1,(hp i (σ i)).2]
  refine ⟨?_,?_,?_,hm,?_,?_⟩
  · intro i j
    refine ⟨Q_nonneg (fun i j => (hp i j).1) hu σ _ _,?_⟩
    have ha' : 0 ≤ a := by linarith only [(hp i j).1,(hp i j).2]
    rw [Q,Matrix.of_apply]
    split
    · exact ha'
    · rw [div_le_iff₀ (sub_pos.mpr (hu i (σ i)))]
      linarith only [(hp i (σ j)).2,mul_le_mul_of_nonneg_left (hm i).1 ha']
  · intro i
    simp [Q]
  · intro i
    apply mul_left_cancel₀ (sub_pos.mpr (hu i (σ i))).ne'
    rw [mul_sum]
    simp only [Q_formula hu,sum_sub_distrib,sum_ite_eq,mem_univ,ite_true,mul_one]
    rw [Equiv.sum_comp σ (p i),hr]
  · intro j
    simp only [Q_formula hu,sum_sub_distrib,sum_ite_eq',mem_univ,ite_true,hc]
  · intro f
    obtain ⟨z,hz⟩ := hg f (fun j => f (σ.symm j))
    refine ⟨z,le_trans ?_ (hz.trans (mul_le_mul_of_nonneg_left ?_ (by linarith only [hC])))⟩
    · apply sum_le_sum
      intro i _
      exact mul_le_of_le_one_left (sq_nonneg _) (hm i).2
    · apply sum_le_sum
      intro i _
      rw [← Equiv.sum_comp σ (fun j => p i j * (f i - f (σ.symm j))^2)]
      apply sum_le_sum
      intro j _
      rw [Q_formula hu,Equiv.symm_apply_apply]
      by_cases hij : i = j
      · simp [hij]
      · simp [hij]

variable [Nonempty I]

theorem Q_mixed (hp : ∀ i j, 0 ≤ p i j ∧ p i j ≤ a/2)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (ha : a ≤ 1/1000000) (hC : 1 ≤ C)
    (hg : ∀ f g : I → ℝ, ∃ z : ℝ, (∑ i, (f i-z)^2) ≤ C * ∑ i, ∑ j, p i j * (f i-g j)^2)
    {t : ℕ} (ht : 32*(Fintype.card I : ℝ)^2 ≤ Real.exp ((t:ℝ)/(4*C)))
    (σ : Equiv.Perm I) : Mixed (Q p σ) t := by
  obtain ⟨hu,_,hv,hw,hs,hgap⟩ := Q_props hp hr hc ha hC hg σ
  exact lazy_mix (fun i j => (hu i j).1) hv hw hs hC hgap ht le_rfl

#print axioms Q_props
#print axioms Q_mixed
end
end Erdos585.Switching
