/- Apache-2.0. Input for the small-ball reduction. -/
import DenseBands
open SimpleGraph
namespace Erdos585.Dense

def Nearly {V : Type} (G : SimpleGraph V) (q : ℕ) : Prop :=
  ∃ (U : Type) (_ : Fintype U) (_ : DecidableEq U) (_ : Nonempty U)
    (J : SimpleGraph U) (_ : DecidableRel J.Adj) (r : U → Prop),
    J ⊑ G ∧ (∀ u v, J.Adj u v → (r u ↔ ¬r v)) ∧ (∀ u, J.degree u ≤ q) ∧
    1023*Fintype.card U*q ≤ 2048*J.edgeFinset.card
end Erdos585.Dense
