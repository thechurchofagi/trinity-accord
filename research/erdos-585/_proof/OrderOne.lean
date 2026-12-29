/- Apache-2.0. Final checked implication and precise remaining premise.
   NoStandoff, or alternatively HamiltonCriterion, is an argument here. -/
import OneBridge
open Filter Finset SimpleGraph Asymptotics

namespace Erdos585
open Erdos585.Dense
noncomputable section

/-- It suffices to forbid the obstruction at arbitrarily large fixed h.
    In particular the proof never takes the host degree to grow with n. -/
def SparseCriterion : Prop :=
  ∀ H : ℕ, ∃ h : ℕ, H ≤ h ∧ ∃ A L : ℝ, ∀ n : ℕ, ∀ G : SimpleGraph (Fin n),
    ¬AtScale A L (Standoff G h)

theorem threshold_one (ham : SparseCriterion) :
    ∃ h : ℕ, ∀ᶠ n : ℕ in atTop, maxEdges n < 4*n*width h n := by
  obtain ⟨H,_,hs⟩ := joint_reduction
  obtain ⟨h,hh,A,L,hex⟩ := ham H
  refine ⟨h,?_⟩
  filter_upwards [hs h hh A L] with n hn
  obtain ⟨G,hG,he⟩ := attainable n
  by_contra! hbound
  exact hex n G (hn G (hbound.trans_eq he.symm) hG)

theorem upper_one (ham : SparseCriterion) :
    (fun n:ℕ => (maxEdges n:ℝ)) =O[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  obtain ⟨h,ht⟩ := threshold_one ham
  apply IsBigO.of_bound (384*(h:ℝ)^2)
  filter_upwards [ht,groups_le] with n hn hg
  rw [Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ maxEdges n)]
  have H : (maxEdges n:ℝ) ≤ 4*(n:ℝ)*(12*(h:ℝ)^2*groups n) := by
    unfold width at hn
    exact_mod_cast hn.le
  refine H.trans (le_trans ?_ (mul_le_mul_of_nonneg_left (Real.le_norm_self _) (by positivity)))
  linarith only [mul_le_mul_of_nonneg_left hg (by positivity : (0:ℝ) ≤ (n:ℝ)*(h:ℝ)^2)]

theorem order_of_sparse (ham : SparseCriterion) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  ⟨upper_one ham,lower_order⟩

theorem order_of_one_input (ham : NoStandoff) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  apply order_of_sparse
  intro H
  exact ((eventually_ge_atTop H).and ham).exists

theorem order_of_hamilton (ham : Common.HamiltonCriterion.{0}) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  order_of_one_input (no_standoff_of_hamilton ham)

#print axioms threshold_one
#print axioms upper_one
#print axioms order_of_sparse
#print axioms order_of_one_input
#print axioms order_of_hamilton
end
end Erdos585
