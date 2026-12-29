/- Apache-2.0. Strengthening the counterexample reduction after Lemma 7.1.
   The final Hamiltonicity implication is still required. -/
import OrderCover
import Lemma71Joint
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585
open Erdos585.Dense Common Switching Link
noncomputable section

def RoutedFailure (d C T : ℝ) (g : ℕ) (η δ : ℝ) : Prop :=
  ∃ (V : Type) (_ : Fintype V) (_ : DecidableEq V) (_ : Nonempty V)
    (G : SimpleGraph V) (_ : DecidableRel G.Adj),
    HamInput G d C T g ∧ WalkGap G (C⁻¹/T^2) ∧ Covered G d T ∧
      Routable G d T η δ ∧ Link.Joint G d T η δ ∧ ¬ G.IsHamiltonian

def RoutedSequence (k : ℕ) (η δ : ℝ) : Prop :=
  ∃ (T : ℕ → ℝ) (g : ℕ → ℕ), Tendsto T atTop atTop ∧
    Tendsto (fun i => (g i : ℝ) / Real.log (T i)) atTop atTop ∧
    ∀ᶠ i in atTop, RoutedFailure (9*k) gapCost (T i) (g i) η δ

theorem routed_sequence (hbad : ¬SharpOrder) {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/4) :
    ∃ η : ℝ, 0 < η ∧ ∀ᶠ k : ℕ in atTop, RoutedSequence k η δ := by
  obtain ⟨η,D,hη,_,h⟩ := lemma71_joint hδ hδ'
  obtain ⟨N,hN⟩ := exists_nat_gt D
  refine ⟨η,hη,?_⟩
  filter_upwards [cover_sequence hbad,eventually_ge_atTop N] with k hk h₁
  have hd : D ≤ 9*(k:ℝ) := by
    have hn : (N:ℝ) ≤ k := by exact_mod_cast h₁
    linarith only [hn,hN,Nat.cast_nonneg (α:=ℝ) k]
  obtain ⟨A,L,_,_,hr⟩ := h _ hd gapCost
  obtain ⟨T,g,ht,hg,hj⟩ := hk
  refine ⟨T,g,ht,hg,?_⟩
  filter_upwards [ht.eventually (eventually_gt_atTop 1),ht.eventually (eventually_ge_atTop L),
    hg.eventually (eventually_ge_atTop A),hj] with i hi hl ha hj'
  have hu : A*Real.log (T i) ≤ (g i:ℝ) := (le_div_iff₀ (Real.log_pos hi)).mp ha
  obtain ⟨V,_,_,_,G,_,a,hg',hc,hf⟩ := hj'
  exact ⟨V,inferInstance,inferInstance,inferInstance,G,inferInstance,a,hg',hc,(hr _ hl _ hu G a).1,(hr _ hl _ hu G a).2,hf⟩

theorem order_of_routed_sequence {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/4)
    (join : ∀ η : ℝ, 0 < η → ∃ᶠ k : ℕ in atTop, ¬RoutedSequence k η δ) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  by_contra h
  obtain ⟨η,hη,hk⟩ := routed_sequence h hδ hδ'
  exact join η hη (by simpa only [not_not] using hk)

#print axioms routed_sequence
#print axioms order_of_routed_sequence
end
end Erdos585
