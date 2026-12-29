/- Apache-2.0. Dense expanding sets via a dyadic density increment. -/
import Twin
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

open Finset

namespace Erdos585

variable {V : Type*} [DecidableEq V]

/-- A scale-dependent density threshold selects a set with both a deletion bound
and a cut bound. For an induced edge count, the deletion bound on singletons
gives minimum degree and the cut bound gives edge expansion. -/
theorem dense_core_general (e : Finset V → ℝ) (h0 : e ∅ = 0)
    {S : Finset V} {d c : ℝ} {k : ℕ} (hc : 0 ≤ c)
    (hS : S.Nonempty) (hsize : #S ≤ 2 ^ k) (hd : (d + c * k) * #S ≤ e S) :
    ∃ A ⊆ S, A.Nonempty ∧ d * #A ≤ e A ∧
      (∀ B ⊆ A, d * #B ≤ e A - e (A \ B)) ∧
      ∀ B ⊆ A, 2 * #B ≤ #A → c * #B ≤ e A - e B - e (A \ B) := by
  classical
  let F := S.powerset.filter fun A =>
    A.Nonempty ∧ ∃ m : ℕ, #A ≤ 2 ^ m ∧ (d + c * m) * #A ≤ e A
  have hs : S ∈ F := mem_filter.mpr ⟨mem_powerset.mpr (by rfl), hS, k, hsize, hd⟩
  obtain ⟨A,ha,hmin⟩ := F.exists_min_image card ⟨S,hs⟩
  obtain ⟨hA,hne,m,hm,hdens⟩ := mem_filter.mp ha
  have hsub := mem_powerset.mp hA
  -- Every smaller nonempty subset fails the threshold at every admissible scale.
  have small (B : Finset V) (hb : B ⊆ A) (hlt : #B < #A)
      (j : ℕ) (hj : #B ≤ 2 ^ j) : e B ≤ (d + c * j) * #B := by
    by_cases hz : B = ∅
    · simp [hz,h0]
    apply le_of_not_ge
    intro h
    exact hlt.not_ge (hmin B (mem_filter.mpr
      ⟨mem_powerset.mpr (hb.trans hsub), ne_empty_iff_nonempty.mp hz,j,hj,h⟩))
  have deletion (B : Finset V) (hb : B ⊆ A) :
      (d + c * m) * #B ≤ e A - e (A \ B) := by
    by_cases hz : B = ∅
    · simp [hz]
    have hpos := card_pos.mpr (ne_empty_iff_nonempty.mp hz)
    have hcard := card_sdiff_add_card_eq_card hb
    have h := small (A \ B) sdiff_subset (by omega) m (by omega)
    have hsum : (#(A \ B) : ℝ) + #B = #A := by exact_mod_cast hcard
    linarith only [h,hdens,congrArg (fun z : ℝ => (d + c * m) * z) hsum]
  have lower (B : Finset V) : d * #B ≤ (d + c * m) * #B :=
    mul_le_mul_of_nonneg_right (le_add_of_nonneg_right (by positivity)) (by positivity)
  refine ⟨A,hsub,hne,(lower A).trans hdens,fun B hb => (lower B).trans (deletion B hb),?_⟩
  intro B hb hhalf
  by_cases hz : B = ∅
  · simp [hz,h0]
  have hpos := card_pos.mpr (ne_empty_iff_nonempty.mp hz)
  have hdel := deletion B hb
  cases m with
  | zero => simp only [pow_zero] at hm; omega
  | succ j =>
    -- Halving the size lowers the admissible threshold by exactly c.
    rw [pow_succ] at hm
    have h := small B hb (by omega) j (by omega)
    rw [Nat.cast_succ] at hdel
    linarith only [h,hdel]

/-- Starting with at least D edges per vertex, keep at least half that
density while guaranteeing expansion at all cuts up to half the set. -/
theorem dense_core (e : Finset V → ℝ) (h0 : e ∅ = 0)
    {S : Finset V} {D : ℝ} {k : ℕ} (hD : 0 < D)
    (hS : S.Nonempty) (hsize : #S ≤ 2 ^ k) (hd : D * #S ≤ e S) :
    ∃ A ⊆ S, A.Nonempty ∧ D / 2 * #A ≤ e A ∧
      ∀ B ⊆ A, 2 * #B ≤ #A →
        D / (2 * ((k : ℝ) + 1)) * #B ≤ e A - e B - e (A \ B) := by
  let c := D / (2 * ((k : ℝ) + 1))
  have hc : 0 ≤ c := by unfold c; positivity
  have hmul : c * (2 * ((k : ℝ) + 1)) = D := div_mul_cancel₀ D (by positivity)
  have hle : D / 2 + c * k ≤ D := by linarith only [hmul,hc]
  obtain ⟨A,ha,hne,hden,_,hcut⟩ :=
    dense_core_general e h0 hc hS hsize ((mul_le_mul_of_nonneg_right hle (by positivity)).trans hd)
  exact ⟨A,ha,hne,hden,hcut⟩

#print axioms dense_core_general
#print axioms dense_core
end Erdos585
