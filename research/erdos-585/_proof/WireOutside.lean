/- Apache-2.0. The exterior paths available for closing a switch network. -/
import Lemma72

namespace Erdos585.Wiring
open Router Finset
variable {V : Type} [Fintype V] [DecidableEq V]

def Outside (H : SimpleGraph V) (S B : Finset V) : Prop :=
  ∃ (J : Type) (_ : Fintype J) (w : J × Bool ≃ ↥S)
    (Q : ∀ i, H.Walk (w (i,false)).val (w (i,true)).val),
    (∀ i, (Q i).IsPath ∧ Disjoint (Link.interior (Q i)) (S ∪ B)) ∧
    (Set.univ : Set J).PairwiseDisjoint (fun i => Link.interior (Q i)) ∧
    S ∪ B ∪ core w Q = univ

end Erdos585.Wiring
