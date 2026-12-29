/- Apache-2.0. Reduction for the two-cycle case of Proposition 2.1. -/
import HamiltonInput

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w

theorem regular_dichotomy :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, 1 < (2:ℕ)^a →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    ∀ n : ℕ, (n:ℝ) = d*2^a*16 → G.IsRegularOfDegree n →
    HasTwoEdgeDisjointCyclesSameVertexSet G ∨
      HamFailure.{u} d (stretch a (2*(32*1080000))) T g₀ := by
  obtain ⟨M,hM,hm⟩ := regular_common.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a ha
  obtain ⟨A,L,hA,hL,h⟩ := hm d hd a
  refine ⟨A,L,hA,hL,?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H n hn hreg
  by_cases hp : HasTwoEdgeDisjointCyclesSameVertexSet G
  · exact .inl hp
  obtain ⟨W,_,hk,_,_,hf⟩ := h T ht g₀ hg G right b H n hn hreg
  obtain ⟨S,_,_,hs⟩ := hf.stuck ha (fun hh =>
    hp (transfer_pair hh ⟨SimpleGraph.Copy.induce G (↑W : Set V)⟩))
  exact .inr (hs.failure (hk.restrict S).size (hk.restrict S).sides)

/-- This statement is an outstanding mathematical requirement.
    No declaration assumes it globally. The threshold is uniform in the graph. -/
def HamiltonCriterion : Prop :=
  ∃ M : ℝ, ∀ d : ℝ, M ≤ d → ∀ C : ℝ, 0 < C →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
      ¬ HamFailure.{u} d C T g₀

/-- The k=2 instance uses four final classes. The block bound below
    permits four, so an input with bound three suffices as well. -/
theorem pair_of_criterion (hham : HamiltonCriterion.{u}) :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b 4 g₀ T →
    ∀ n : ℕ, (n:ℝ) = 64*d → G.IsRegularOfDegree n →
    HasTwoEdgeDisjointCyclesSameVertexSet G := by
  obtain ⟨M,hM,hm⟩ := regular_dichotomy.{u,w}
  obtain ⟨M',hm'⟩ := hham
  refine ⟨max M M',hM.trans (le_max_left _ _),?_⟩
  intro d hd
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  obtain ⟨A,L,hA,hL,h⟩ := hm d hd₁ 2 (by decide)
  obtain ⟨E,S,_,_,hh⟩ := hm' d hd₂ (stretch 2 (2*(32*1080000))) (by unfold stretch; positivity)
  refine ⟨max A E,max L S,hA.trans_le (le_max_left _ _),hL.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H n hn hreg
  obtain ⟨hl,hs⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hL.trans hl)
  have ha := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have he := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  exact (h T hl g₀ ha G right b H n (by rw [hn]; ring) hreg).resolve_right (hh T hs g₀ he)

#print axioms regular_dichotomy
#print axioms pair_of_criterion
end
end Erdos585.Common
