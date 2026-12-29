/- Apache-2.0. Explicit degree-weighted Poincaré estimate on a dyadic core.
   Motivated by the application of Cheeger in Wang–Yu, Section 5. -/
import Coarea
import Median
import Core

open Finset
namespace Erdos585.Energy
noncomputable section
variable {V I : Type*} [DecidableEq V]
variable {F : Finset I} {x y : I → V} {A B : Finset V} {c D : ℝ}

/-- The variance with vertex weights equal to the number of incident edges
    is bounded by C times the edge energy. We give a witness for the centre. -/
def Poincare (F : Finset I) (x y : I → V) (C : ℝ) : Prop :=
  ∀ f : V → ℝ, ∃ a : ℝ, vol F x y (fun v => f v - a) ≤ C * en F x y f

theorem cheeger (hF : InSet F x y A) (h : Expands F x y A c)
    (hc : 0 ≤ c) (hd : 0 ≤ D) (hD : Cap F x y A D) (f : V → ℝ) :
    ∃ a : ℝ, c^2 * vol F x y (fun v => f v - a) ≤ 2 * D^2 * en F x y f := by
  obtain ⟨a,ha,hb⟩ := median A f
  let g := fun v => max (f v - a) 0
  let j := fun v => max (a - f v) 0
  have hg := half_cheeger hF h hc hd hD g (fun _ => le_max_right _ _)
    (by simpa [g,lt_max_iff] using ha)
  have hj := half_cheeger hF h hc hd hD j (fun _ => le_max_right _ _)
    (by simpa [j,lt_max_iff] using hb)
  have e₁ : mass A (fun v => f v - a) = mass A g + mass A j := by
    unfold mass
    rw [← sum_add_distrib]
    exact sum_congr rfl fun _ _ => split_mass _ _
  have e₂ : en F x y g + en F x y j ≤ en F x y f := by
    unfold en
    rw [← sum_add_distrib]
    exact sum_le_sum fun _ _ => split_energy _ _ _
  refine ⟨a,?_⟩
  apply (mul_le_mul_of_nonneg_left (hD _) (sq_nonneg c)).trans
  rw [e₁]
  have e₃ := mul_le_mul_of_nonneg_left e₂ (show 0 ≤ 2 * D by positivity)
  linarith only [mul_le_mul_of_nonneg_left hg hd, mul_le_mul_of_nonneg_left hj hd,
    mul_le_mul_of_nonneg_left e₃ hd]

/-- Each edge of the input is counted once. The density hypothesis is the
    edge-count bound of a D-regular graph, but regularity is not required. -/
theorem expanding_core (F : Finset I) (x y : I → V) {S : Finset V} {k : ℕ}
    (hD : 0 < D) (hS : S.Nonempty) (hsize : #S ≤ 2^k)
    (hdens : D / 2 * #S ≤ internal F x y S)
    (hcap : ∀ A ⊆ S, Cap (inside F x y A) x y A D) :
    ∃ A ⊆ S, A.Nonempty ∧ D / 3 * #A ≤ internal F x y A ∧
      (∀ B ⊆ A, D / 3 * #B ≤ internal F x y A - internal F x y (A \ B)) ∧
      Expands (inside F x y A) x y A (D / (6 * ((k:ℝ) + 1))) ∧
      Poincare (inside F x y A) x y (72 * ((k:ℝ) + 1)^2) := by
  let c := D / (6 * ((k:ℝ) + 1))
  have hc : 0 < c := by unfold c; positivity
  have hcm : c * (6 * ((k:ℝ) + 1)) = D := div_mul_cancel₀ D (by positivity)
  have hbase : (D / 3 + c * k) * #S ≤ internal F x y S := by
    exact (mul_le_mul_of_nonneg_right (show D / 3 + c * k ≤ D / 2 by linarith only [hcm,hc])
      (Nat.cast_nonneg _)).trans hdens
  obtain ⟨A,ha,hn,hs,hr,he⟩ := dense_core_general (internal F x y)
    (by simp [internal,bit]) hc.le hS hsize hbase
  have hexp : Expands (inside F x y A) x y A c := by
    intro B hb hl
    rw [cut_eq hb]
    exact he B hb hl
  have hinside : InSet (inside F x y A) x y A := fun _ hi => (mem_filter.mp hi).2
  refine ⟨A,ha,hn,hs,hr,hexp,?_⟩
  intro f
  obtain ⟨a,hw⟩ := cheeger hinside hexp hc.le hD.le (hcap A ha) f
  refine ⟨a,le_of_mul_le_mul_left ?_ (pow_pos hc 2)⟩
  apply hw.trans
  have heq : 2 * D^2 = c^2 * (72 * ((k:ℝ) + 1)^2) := by
    rw [← hcm]
    ring
  rw [heq,mul_assoc]

#print axioms cheeger
#print axioms expanding_core
end
end Erdos585.Energy
