/- Apache-2.0. The deterministic energy estimate in Wang–Yu, Lemma 5.4.
   The hypotheses isolate the low, high and mixed estimates. -/
import Twin
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

open Finset
namespace Erdos585.Sign
noncomputable section

variable {α : Type*} {E R : Finset α} {u v σ : α → ℝ} {β ξ N : ℝ}

/-- Energy of a gradient indexed by the edges in E. -/
def Eop (E : Finset α) (u : α → ℝ) : ℝ := ∑ i ∈ E, u i ^ 2

/-- Quadratic form with the given edge signs. -/
def Q (E : Finset α) (σ u : α → ℝ) : ℝ := ∑ i ∈ E, σ i * u i ^ 2

/-- Mixed term of the signed quadratic form. -/
def M (E : Finset α) (σ u v : α → ℝ) : ℝ := ∑ i ∈ E, σ i * u i * v i

lemma Eop_nonneg (E : Finset α) (u : α → ℝ) : 0 ≤ Eop E u :=
  sum_nonneg fun _ _ => sq_nonneg _

lemma Q_add (E : Finset α) (σ u v : α → ℝ) :
    Q E σ (u + v) = Q E σ u + Q E σ v + 2 * M E σ u v := by
  unfold Q M
  rw [mul_sum, ← sum_add_distrib, ← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  rw [Pi.add_apply]
  ring

/-- The squared estimate implies the needed bound without dividing by any energy. -/
lemma mixed_bound (hβ : 0 ≤ β) (hN : 0 ≤ N)
    (hmixed : (M E σ u v) ^ 2 ≤ β ^ 2 * N * Eop E u) :
    |2 * M E σ u v| ≤ β * (Eop E u + N) := by
  have hu := Eop_nonneg E u
  apply le_of_sq_le_sq _ (by positivity)
  rw [sq_abs]
  linarith only [hmixed, sq_nonneg (β * (Eop E u - N))]

/-- Orthogonal low and high gradients combine with error at most 4β + 8ξ. -/
theorem low_high_bound (hβ : 0 ≤ β) (hξ : 0 ≤ ξ) (hN : 0 ≤ N)
    (hNv : N ≤ 2 * Eop E v)
    (hsplit : Eop E (u + v) = Eop E u + Eop E v)
    (hlow : |Q E σ u| ≤ β * Eop E u)
    (hhigh : |Q E σ v| ≤ (β + 4 * ξ) * N)
    (hmixed : (M E σ u v) ^ 2 ≤ β ^ 2 * N * Eop E u) :
    |Q E σ (u + v)| ≤ (4 * β + 8 * ξ) * Eop E (u + v) := by
  rw [Q_add, hsplit]
  have hcross := mixed_bound hβ hN hmixed
  have hu := Eop_nonneg E u
  calc
    _ ≤ |Q E σ u + Q E σ v| + |2 * M E σ u v| := abs_add_le _ _
    _ ≤ |Q E σ u| + |Q E σ v| + |2 * M E σ u v| :=
      add_le_add_left (abs_add_le _ _) _
    _ ≤ β * Eop E u + (β + 4 * ξ) * N + β * (Eop E u + N) :=
      add_le_add (add_le_add hlow hhigh) hcross
    _ ≤ _ := by
      linarith only [mul_le_mul_of_nonneg_left hNv (show 0 ≤ 2 * β + 4 * ξ by positivity),
        mul_nonneg (show 0 ≤ 2 * β + 8 * ξ by positivity) hu]

variable [DecidableEq α]

lemma Q_eq_twice_sub (hR : R ⊆ E) (hpos : ∀ i ∈ R, σ i = 1)
    (hneg : ∀ i ∈ E \ R, σ i = -1) (u : α → ℝ) :
    Q E σ u = 2 * Eop R u - Eop E u := by
  have hp : Q R σ u = Eop R u := by
    apply sum_congr rfl
    intro i hi
    rw [hpos i hi, one_mul]
  have hn : Q (E \ R) σ u = -Eop (E \ R) u := by
    unfold Q Eop
    rw [← sum_neg_distrib]
    apply sum_congr rfl
    intro i hi
    rw [hneg i hi, neg_one_mul]
  have hq : Q (E \ R) σ u + Q R σ u = Q E σ u := sum_sdiff hR
  have he : Eop (E \ R) u + Eop R u = Eop E u := sum_sdiff hR
  rw [hn, hp] at hq
  linarith only [hq, he]

/-- Convert a signed energy bound into lower and upper bounds on the positive edges. -/
lemma of_signed_bound {δ : ℝ} (hR : R ⊆ E) (hpos : ∀ i ∈ R, σ i = 1)
    (hneg : ∀ i ∈ E \ R, σ i = -1) (h : |Q E σ u| ≤ δ * Eop E u) :
    (1 - δ) / 2 * Eop E u ≤ Eop R u ∧ Eop R u ≤ (1 + δ) / 2 * Eop E u := by
  rw [Q_eq_twice_sub hR hpos hneg, abs_le] at h
  constructor <;> linarith only [h.1, h.2]

theorem subenergy_bounds (hR : R ⊆ E) (hpos : ∀ i ∈ R, σ i = 1)
    (hneg : ∀ i ∈ E \ R, σ i = -1)
    (hβ : 0 ≤ β) (hξ : 0 ≤ ξ) (hN : 0 ≤ N) (hNv : N ≤ 2 * Eop E v)
    (hsplit : Eop E (u + v) = Eop E u + Eop E v)
    (hlow : |Q E σ u| ≤ β * Eop E u)
    (hhigh : |Q E σ v| ≤ (β + 4 * ξ) * N)
    (hmixed : (M E σ u v) ^ 2 ≤ β ^ 2 * N * Eop E u) :
    (1 - (4 * β + 8 * ξ)) / 2 * Eop E (u + v) ≤ Eop R (u + v) ∧
    Eop R (u + v) ≤ (1 + (4 * β + 8 * ξ)) / 2 * Eop E (u + v) :=
  of_signed_bound hR hpos hneg (low_high_bound hβ hξ hN hNv hsplit hlow hhigh hmixed)

#print axioms low_high_bound
#print axioms subenergy_bounds

end
end Erdos585.Sign
