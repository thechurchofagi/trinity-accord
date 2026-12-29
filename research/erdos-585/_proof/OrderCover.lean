/- Apache-2.0. The exact remaining hypothesis is displayed in
   order_of_cover_sequence. No Hamiltonicity claim is assumed globally. -/
import HamCover
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585
open Erdos585.Dense Common Switching
noncomputable section

def CoveredFailure (d C T : ℝ) (g : ℕ) : Prop :=
  ∃ (V : Type) (_ : Fintype V) (_ : DecidableEq V) (_ : Nonempty V)
    (G : SimpleGraph V) (_ : DecidableRel G.Adj),
    HamInput G d C T g ∧ WalkGap G (C⁻¹/T^2) ∧ Covered G d T ∧ ¬ G.IsHamiltonian

def CoverSequence (k : ℕ) : Prop :=
  ∃ (T : ℕ → ℝ) (g : ℕ → ℕ), Tendsto T atTop atTop ∧
    Tendsto (fun i => (g i : ℝ) / Real.log (T i)) atTop atTop ∧
    ∀ᶠ i in atTop, CoveredFailure (9*k) gapCost (T i) (g i)

theorem cover_sequence (hbad : ¬SharpOrder) : ∀ᶠ k : ℕ in atTop, CoverSequence k := by
  obtain ⟨M,hs⟩ := cover_from_input
  obtain ⟨N,hN⟩ := exists_nat_gt M
  filter_upwards [fixed_sequence hbad,eventually_ge_atTop N,eventually_gt_atTop 0] with k hk h₁ h₂
  have hd : M ≤ 9*(k:ℝ) := by
    have hn : (N:ℝ) ≤ k := by exact_mod_cast h₁
    linarith only [hn,hN,Nat.cast_nonneg (α:=ℝ) k]
  have hc : 0 < gapCost := by unfold gapCost stretch; positivity
  obtain ⟨A,L,_,_,hcover⟩ := hs _ hd gapCost hc
  obtain ⟨n,T,g,_,ht,hg,hj⟩ := hk
  refine ⟨T,g,ht,hg,?_⟩
  filter_upwards [ht.eventually (eventually_gt_atTop 1),ht.eventually (eventually_ge_atTop L),
    hg.eventually (eventually_ge_atTop A)] with i hi hl ha
  have hlog : 0 < Real.log (T i) := Real.log_pos hi
  have hu : A*Real.log (T i) ≤ (g i:ℝ) := (le_div_iff₀ hlog).mp ha
  obtain ⟨_,_,_,_,_,_,V,_,_,_,G,_,hg',hf⟩ := hj i
  have hp (v : V) : 0 < G.degree v := by
    obtain ⟨w,_,hw⟩ := hg'.2.2.2
    rw [← card_neighborFinset_eq_degree]
    by_contra! hzero
    have he := hw v
    rw [card_eq_zero.mp (Nat.eq_zero_of_le_zero hzero),sum_empty] at he
    exact (show (0:ℝ) < 9*k by positivity).ne he
  obtain ⟨p,_,hb,hgap⟩ := hg'.2.2.1
  exact ⟨V,inferInstance,inferInstance,inferInstance,G,inferInstance,hg',
    walk_gap G hc (zero_lt_one.trans hi) hb hp hgap,hcover _ hl _ hu G hg',hf⟩

theorem order_of_cover_sequence (join : ∃ᶠ k : ℕ in atTop, ¬CoverSequence k) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  by_contra h
  exact join (by simpa only [not_not] using cover_sequence h)

#print axioms cover_sequence
#print axioms order_of_cover_sequence
end
end Erdos585
