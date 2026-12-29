/- Apache-2.0. Erdős #585. The extremal function, its growth order and
   a sharp-order forcing threshold. See README.md for attribution.
   The finite inclusion-exclusion expression is expensive to evaluate. -/
import PickSample

open Filter Asymptotics SimpleGraph
namespace Erdos585
noncomputable section
open Erdos585.Dense Common Weave Pick

/-- The original joint sampling condition holds for every sufficiently large k. -/
theorem sample_at {η δ : ℝ} (he : 0 < η) (hle : η ≤ δ) (hδ : δ ≤ 1/10^9) :
    ∃ q : ℝ, 0 < q ∧ ∀ᶠ k : ℕ in atTop, SampleAt q k η δ := by
  obtain ⟨n,hq,ha,hi⟩ := pick_n he
  refine ⟨1/2^n,by positivity,?_⟩
  filter_upwards [steps_large n] with k hk
  obtain ⟨hd,hd',ε,hs⟩ := hk
  have hc : 1 ≤ gapCost := by norm_num [gapCost,stretch]
  obtain ⟨L,D,hD,h⟩ := sample_rule hc hd hd' he hle hδ hq ha hi hs
  refine ⟨L,D,hD,?_⟩
  filter_upwards [h] with T hT
  intro g hg V _ _ _ G _ a _ _ _
  exact hT g hg G a

/-- Two-sided asymptotic order, without a sampling or Hamiltonicity premise. -/
theorem order_585 :
    (fun n : ℕ => (maxEdges n : ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  apply order_of_sample (δ:=1/10^9) (by norm_num) (by norm_num)
  intro η he hle
  obtain ⟨q,hq,h⟩ := sample_at he hle le_rfl
  exact ⟨q,hq,h.frequently⟩

/-- Evaluation by inclusion-exclusion over unions of two edge-disjoint rims. -/
def erdos_585.answer (n : ℕ) : ℕ := value n

theorem erdos_585 : ∀ n, maxEdges n = erdos_585.answer n := exact_value

def erdos_585.variants.isTheta.answer : ℕ → ℝ :=
  fun n => (n:ℝ) * Real.log (Real.log n)

theorem erdos_585.variants.isTheta :
    (fun n ↦ (maxEdges n : ℝ)) =Θ[atTop] erdos_585.variants.isTheta.answer := order_585

#print axioms sample_at
#print axioms order_585
#print axioms erdos_585
#print axioms erdos_585.variants.isTheta

end
end Erdos585
