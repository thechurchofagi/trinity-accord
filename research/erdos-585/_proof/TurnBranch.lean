/- Apache-2.0. A two-edge branching relation in a high-girth graph. -/
import WireFinish
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
def Branch (H : SimpleGraph V) (b : ℕ) (C : V → Prop) :=
  ∀ x, C x → ∀ a, ∃ P : Finset V, b ≤ #P ∧
    ∀ v ∈ P, H.Adj x v ∧ v ≠ a ∧ ∃ z, H.Adj v z ∧ x ≠ z ∧ C z

def Fan (H : SimpleGraph V) (C : V → Prop) (D : Finset V) (b t k : ℕ) :=
  ∀ x, C x → ∀ a, ∃ F : Finset V, b^t ≤ k * #F ∧ ∀ y ∈ F, C y ∧ y ∉ D ∧
    ∃ p : H.Walk x y, p.IsPath ∧ p.length = 2*t ∧ (H.Adj x a → a ∉ p.support)
end Erdos585.Separate
