/- Apache-2.0. Joint selection for finite families with varying moment orders. -/
import SelectWord

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section

variable {I J L R : Type*} [Fintype I] [DecidableEq I] [Fintype J]
  [Fintype L] [Fintype R]

/-- Upper bounds for the normalized moments, summed over all constraints.
The matrix size is m. Each constraint uses its own order and threshold. -/
def BudgetMany (m : ℕ) (c : R → J → ℝ) (k : L → ℕ) (p : R → ℕ)
    (ρ ε : L → ℝ) (b : R → ℝ) : Prop :=
  (∑ l, (m : ℝ) * ((2*(↑(2^(k l) : ℕ) : ℝ))*ρ l)^(2^(k l) : ℕ) /
    ((ε l)^(2*2^(k l) : ℕ))) +
  (∑ r, ((2*(p r) : ℝ) * ∑ j, (c r j)^2)^(p r) / ((b r)^(2*p r))) < 1

private lemma normalized_sum {W : Type*} [Fintype W] (f : L → W → ℝ)
    (B d : L → ℝ) (hd : ∀ l, 0 < d l)
    (hf : ∀ l, ∑ w, f l w ≤ (Fintype.card W : ℝ) * B l) :
    (∑ w, ∑ l, f l w / d l) ≤ (Fintype.card W : ℝ) * ∑ l, B l / d l := by
  rw [sum_comm, mul_sum]
  apply sum_le_sum
  intro l _
  simp only [div_eq_mul_inv]
  rw [← sum_mul, ← mul_assoc]
  exact mul_le_mul_of_nonneg_right (hf l) (inv_pos.mpr (hd l)).le

private lemma below_one {W : Type*} [Fintype W] [Nonempty W]
    (f : L → W → ℝ) (g : R → W → ℝ) {A B : ℝ}
    (hf : ∀ l w, 0 ≤ f l w) (hg : ∀ r w, 0 ≤ g r w)
    (hF : (∑ w, ∑ l, f l w) ≤ (Fintype.card W : ℝ) * A)
    (hG : (∑ w, ∑ r, g r w) ≤ (Fintype.card W : ℝ) * B)
    (hab : A+B < 1) : ∃ w, (∀ l, f l w < 1) ∧ ∀ r, g r w < 1 := by
  have h : ∃ w, (∑ l, f l w) + (∑ r, g r w) < 1 := by
    by_contra! hn
    have hs : ∑ _w : W, (1 : ℝ) ≤ ∑ w, ((∑ l, f l w) + (∑ r, g r w)) :=
      sum_le_sum fun w _ => hn w
    rw [sum_const, card_univ, nsmul_eq_mul, sum_add_distrib] at hs
    have hw : 0 < (Fintype.card W : ℝ) := by positivity
    have hlt := mul_lt_mul_of_pos_left hab hw
    rw [mul_add] at hlt
    exact hlt.not_ge (hs.trans (add_le_add hF hG))
  obtain ⟨w, hw⟩ := h
  have hf' (l : L) (_ : l ∈ (univ : Finset L)) := hf l w
  have hg' (r : R) (_ : r ∈ (univ : Finset R)) := hg r w
  exact ⟨w, fun l => ((single_le_sum hf' (mem_univ l)).trans
    (le_add_of_nonneg_right (sum_nonneg hg'))).trans_lt hw,
    fun r => ((single_le_sum hg' (mem_univ r)).trans
    (le_add_of_nonneg_left (sum_nonneg hf'))).trans_lt hw⟩

variable [DecidableEq J]

/-- Choose a common word satisfying every Rayleigh and scalar constraint
from their individual moment estimates, with no independence between tests. -/
theorem joint_choice (M : L → (J → Bool) → Matrix I I ℝ) (c : R → J → ℝ)
    (k : L → ℕ) (p : R → ℕ) (ρ ε : L → ℝ) (b : R → ℝ)
    (he : ∀ l, 0 < ε l) (hb : ∀ r, 0 < b r)
    (hs : ∀ l w, (M l w)ᵀ = M l w)
    (ht : ∀ l, ∑ w, Matrix.trace ((M l w)^(2*2^(k l))) ≤
      (Fintype.card (J → Bool) : ℝ) * Fintype.card I *
        ((2*(↑(2^(k l) : ℕ) : ℝ))*ρ l)^(2^(k l) : ℕ))
    (hbudget : BudgetMany (Fintype.card I) c k p ρ ε b) :
    ∃ w, (∀ l, ∀ v : I → ℝ, |v ⬝ᵥ (M l w *ᵥ v)| ≤ ε l * (v ⬝ᵥ v)) ∧
      (∀ r, |∑ j, sgn w j * c r j| ≤ b r) := by
  have hF := normalized_sum (fun l w => Matrix.trace ((M l w)^(2*2^(k l))))
    (fun l => (Fintype.card I : ℝ) * ((2*(↑(2^(k l) : ℕ) : ℝ))*ρ l)^(2^(k l) : ℕ))
    (fun l => (ε l)^(2*2^(k l) : ℕ)) (fun l => pow_pos (he l) _)
    (fun l => by rw [← mul_assoc]; exact ht l)
  have hG := normalized_sum
    (fun r (w : J → Bool) => (∑ j, sgn w j * c r j)^(2*p r))
    (fun r => ((2*(p r) : ℝ) * ∑ j, (c r j)^2)^(p r))
    (fun r => (b r)^(2*p r)) (fun r => pow_pos (hb r) _)
    (fun r => even_moment (c r) (p r))
  obtain ⟨w, hw, hw'⟩ := below_one _ _
    (fun l w => div_nonneg (trace_even_nonneg (M l w) (hs l w) (2^(k l)))
      (pow_pos (he l) _).le)
    (fun r w => div_nonneg ((even_two_mul (p r)).pow_nonneg
      (∑ j, sgn w j * c r j)) (pow_pos (hb r) _).le) hF hG hbudget
  refine ⟨w, ?_, ?_⟩
  · intro l
    have h := (div_lt_one (pow_pos (he l) _)).mp (hw l)
    exact of_trace (M l w) (hs l w) (k l) (he l).le h.le
  · intro r
    have h := (div_lt_one (pow_pos (hb r) _)).mp (hw' r)
    by_contra! hr
    exact h.not_ge (by
      rw [← (even_two_mul (p r)).pow_abs (∑ j, sgn w j * c r j)]
      exact pow_le_pow_left₀ (hb r).le hr.le _)

#print axioms joint_choice

end
end Erdos585.Rademacher
