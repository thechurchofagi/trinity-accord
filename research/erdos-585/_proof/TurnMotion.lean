/- Apache-2.0. Record the actual sequence of updates to the edge set.
   Each update is an endpoint rotation or a join with an isolated vertex. -/
import TurnCut
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}


def Acyclic (Y : Ed V) := ∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle

inductive Motion (H : SimpleGraph V) (W : Finset V) (Y₀ : Ed V) : Ed V → Prop
  | start : Motion H W Y₀ Y₀
  | rotate {Y : Ed V} {x v z : V} (prior : Motion H W Y₀ Y)
    (hx : x ∈ W) (hv : v ∈ W) (hc : countAt Y x ≤ 1) (h : H.Adj x v)
    (fresh : s(x,v) ∉ Y) (cut : s(v,z) ∈ Y)
    (ha : Acyclic (insert s(x,v) (Y.erase s(v,z)))) :
    Motion H W Y₀ (insert s(x,v) (Y.erase s(v,z)))
  | join {Y : Ed V} {x v : V} (prior : Motion H W Y₀ Y)
    (hx : x ∈ W) (hv : v ∈ W) (hc : countAt Y x ≤ 1) (h : H.Adj x v)
    (fresh : s(x,v) ∉ Y) (iso : countAt Y v = 0)
    (ha : Acyclic (insert s(x,v) Y)) :
    Motion H W Y₀ (insert s(x,v) Y)

def Shape (H : SimpleGraph V) [DecidableRel H.Adj] (W S : Finset V) (Y : Ed V) :=
  Y ⊆ H.edgeFinset ∧ (∀ i, countAt Y i = if i ∈ S then 1 else if i ∈ univ \ W then 0 else 2) ∧
    Acyclic Y

theorem Shape.forest (h : Shape H W S Y) : Forest H S (univ \ W) := ⟨Y,h⟩

end Erdos585.Separate
