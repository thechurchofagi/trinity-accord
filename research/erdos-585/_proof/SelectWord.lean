/- Apache-2.0. Simultaneous selection by summing the two moment costs. -/
import Rayleigh

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section

variable {I J : Type*} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]

lemma trace_even_nonneg (M : Matrix I I ℝ) (hM : Mᵀ = M) (n : ℕ) :
    0 ≤ Matrix.trace (M^(2*n)) := by
  have h : M^n * M^n = M^n * (M^n)ᵀ := by rw [transpose_pow, hM]
  rw [Nat.mul_comm 2 n, pow_mul, sq, h, Matrix.trace]
  apply sum_nonneg
  intro i _
  rw [diag_apply, Matrix.mul_apply]
  exact sum_nonneg fun j _ => mul_self_nonneg ((M^n) i j)

private lemma two_costs {W : Type*} [Fintype W] [Nonempty W]
    (f g : W → ℝ) {B t : ℝ}
    (hf : ∑ w, f w ≤ (Fintype.card W : ℝ) * B)
    (hg : ∑ w, g w ≤ (Fintype.card W : ℝ) * B)
    (ht : B < t / 2) : ∃ w, f w + g w < t := by
  by_contra! h
  have hs : ∑ _w : W, t ≤ ∑ w, (f w + g w) := sum_le_sum fun w _ => h w
  rw [sum_const, card_univ, nsmul_eq_mul, sum_add_distrib] at hs
  have hw : 0 < (Fintype.card W : ℝ) := by positivity
  linarith only [hs, hf, hg, mul_lt_mul_of_pos_left ht hw]

omit [DecidableEq I] in
private lemma scalar_moments (c : I → J → ℝ) (n : ℕ) (ρ : ℝ)
    (hc : ∀ r, ∑ j, (c r j)^2 ≤ ρ) :
    (∑ w : J → Bool, ∑ r, (∑ j, sgn w j * c r j)^(2*n)) ≤
      (Fintype.card (J → Bool) : ℝ) * (Fintype.card I * ((2*n : ℝ)*ρ)^n) := by
  rw [sum_comm]
  calc
    _ ≤ ∑ _r : I, (Fintype.card (J → Bool) : ℝ) * ((2*n : ℝ)*ρ)^n := by
      apply sum_le_sum
      intro r _
      apply (even_moment (c r) n).trans
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      apply pow_le_pow_left₀ _ (mul_le_mul_of_nonneg_left (hc r) (by positivity))
      exact mul_nonneg (by positivity) (sum_nonneg fun _ _ => sq_nonneg _)
    _ = _ := by rw [sum_const, card_univ, nsmul_eq_mul, mul_left_comm]

/-- A single word controls both the matrix quadratic form and all the
scalar forms when the two moment estimates fit the common budget. -/
theorem select_word (M : (J → Bool) → Matrix I I ℝ) (c : I → J → ℝ)
    (k : ℕ) (ρ ε β : ℝ) (_hρ : 0 ≤ ρ) (he : 0 < ε) (hb : 0 < β)
    (hs : ∀ w, (M w)ᵀ = M w) (hc : ∀ r, ∑ j, (c r j)^2 ≤ ρ)
    (ht : ∑ w, Matrix.trace ((M w)^(2*2^k)) ≤ (Fintype.card (J → Bool) : ℝ) *
      Fintype.card I * ((2*(↑(2^k : ℕ) : ℝ))*ρ)^(2^k : ℕ))
    (hbudget : (Fintype.card I : ℝ) * ((2*(↑(2^k : ℕ) : ℝ))*ρ)^(2^k : ℕ) <
      (min ε β)^(2*2^k : ℕ) / 2) :
    ∃ w, (∀ v : I → ℝ, |v ⬝ᵥ (M w *ᵥ v)| ≤ ε * (v ⬝ᵥ v)) ∧
      (∀ r, |∑ j, sgn w j * c r j| ≤ β) := by
  rw [mul_assoc] at ht
  obtain ⟨w, hw⟩ := two_costs _ _ ht (scalar_moments c (2^k) ρ hc) hbudget
  have hmin := le_min he.le hb.le
  have hn (r : I) (_ : r ∈ (univ : Finset I)) :
      0 ≤ (∑ j, sgn w j * c r j)^(2*2^k) := (even_two_mul _).pow_nonneg _
  refine ⟨w, of_trace (M w) (hs w) k he.le ?_, ?_⟩
  · exact ((le_add_of_nonneg_right (sum_nonneg hn)).trans hw.le).trans
      (pow_le_pow_left₀ hmin (min_le_left _ _) _)
  · intro r
    have h := (single_le_sum hn (mem_univ r)).trans
      (le_add_of_nonneg_left (trace_even_nonneg (M w) (hs w) (2^k)))
    have hl := (h.trans_lt hw).trans_le (pow_le_pow_left₀ hmin (min_le_right _ _) _)
    by_contra! hr
    exact hl.not_ge (by
      rw [← (even_two_mul (2^k : ℕ)).pow_abs (∑ j, sgn w j * c r j)]
      exact pow_le_pow_left₀ hb.le hr.le _)

#print axioms select_word

end
end Erdos585.Rademacher
