/- Apache-2.0. One restricted sequential application of Wang-Yu, Thm 1.2.
   This file supplies the graphs and the spectral estimate. The sequential
   Hamiltonicity assertion is still a hypothesis of order_of_walk_sequence. -/
import WalkBound
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585
open Erdos585.Dense Common
noncomputable section

def WalkFailure (d κ T : ℝ) (g : ℕ) : Prop :=
  ∃ (V : Type) (_ : Fintype V) (_ : DecidableEq V) (_ : Nonempty V)
    (G : SimpleGraph V) (_ : DecidableRel G.Adj),
    (Fintype.card V : ℝ) ≤ Real.exp T ∧
    (∃ p : V → Prop, ∀ i j, G.Adj i j → (p i ↔ ¬p j)) ∧
    Split.NoShort G g ∧ (∀ v, 0 < G.degree v) ∧ WalkGap G (κ/T^2) ∧
    (∃ w : Sym2 V → ℝ, (∀ i ∈ G.edgeFinset, |w i - 1| ≤ d^(-(1:ℝ)/40)) ∧
      ∀ v, ∑ u ∈ G.neighborFinset v, w s(v,u) = d) ∧
    ¬ G.IsHamiltonian

theorem to_walk_failure {d C T : ℝ} {g : ℕ} (hd : 0 < d) (hc : 0 < C)
    (ht : 0 < T) (h : HamFailure.{0} d C T g) : WalkFailure d C⁻¹ T g := by
  obtain ⟨V,_,_,_,G,_,⟨hV,hg,⟨p,_,hb,hgap⟩,w,hw,hs⟩,hn⟩ := h
  have hp (v : V) : 0 < G.degree v := by
    rw [← card_neighborFinset_eq_degree]
    by_contra! hzero
    have hem := card_eq_zero.mp (Nat.eq_zero_of_le_zero hzero)
    have he := hs v
    rw [hem,sum_empty] at he
    exact hd.ne he
  exact ⟨V,inferInstance,inferInstance,inferInstance,G,inferInstance,
    hV,⟨p,hb⟩,hg,hp,walk_gap G hc ht hb hp hgap,⟨w,hw,hs⟩,hn⟩

/-- A sequence need only be ruled out for unboundedly many positive integers k,
    with d = 9 k fixed along the sequence and just one positive gap coefficient. -/
def WalkSequence (k : ℕ) : Prop :=
  ∃ (T : ℕ → ℝ) (g : ℕ → ℕ), Tendsto T atTop atTop ∧
    Tendsto (fun i => (g i : ℝ) / Real.log (T i)) atTop atTop ∧
    ∀ᶠ i in atTop, WalkFailure (9*k) gapCost⁻¹ (T i) (g i)

theorem countersequence (hbad : ¬SharpOrder) : ∀ᶠ k : ℕ in atTop, WalkSequence k := by
  filter_upwards [fixed_sequence hbad,eventually_gt_atTop 0] with k hk hk'
  obtain ⟨n,T,g,_,ht,hg,hj⟩ := hk
  refine ⟨T,g,ht,hg,?_⟩
  filter_upwards [ht.eventually (eventually_gt_atTop 0)] with i hi
  obtain ⟨_,_,_,_,_,_,hf⟩ := hj i
  exact to_walk_failure (by positivity) (by unfold gapCost stretch; positivity) hi hf

theorem order_of_walk_sequence (wy : ∃ᶠ k : ℕ in atTop, ¬WalkSequence k) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  by_contra h
  exact wy (by simpa only [not_not] using countersequence h)

#print axioms to_walk_failure
#print axioms countersequence
#print axioms order_of_walk_sequence
end
end Erdos585
