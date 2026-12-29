/- Apache-2.0. Each switch must be set to one of its alternating
   matchings. The list records the actual vertex and edge sets. -/
import WireBase
namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V : Type} [DecidableEq V] {H : SimpleGraph V}

abbrev Cells (V : Type) := List (Finset V × Ed V)

def sites : Cells V → Finset V
  | [] => ∅
  | (A,_) :: L => A ∪ sites L

/-- The input is any list of vertex-disjoint even simple cycles. -/
inductive Rings (H : SimpleGraph V) : Cells V → Prop
  | nil : Rings H []
  | add {L : Cells V} {v : V} (q : H.Walk v v) (hq : q.IsCycle)
    (he : Even q.length) (hl : 4 ≤ q.length) (hr : Rings H L)
    (hd : Disjoint q.support.toFinset (sites L)) :
    Rings H ((q.support.toFinset,q.edges.toFinset)::L)

inductive Built : Cells V → Prop
  | nil : Built []
  | add {A : Finset V} {D M E F : Ed V} {a b c d : V} {L : Cells V}
    (h : Gadget A D M E F a b c d) (hd : Disjoint A (sites L)) (hr : Built L) :
    Built ((A,D)::L)

/-- The two choices partition the edges of each individual cycle.
    The selected edge set is the union of the first choices in this witness. -/
inductive Setting : Cells V → Ed V → Prop
  | nil : Setting [] ∅
  | add {A : Finset V} {D E F X : Ed V} {L : Cells V}
    (he : Pairs A E) (hf : Pairs A F) (hj : E ∪ F = D) (hs : Disjoint E F)
    (hd : Disjoint A (sites L)) (h : Setting L X) :
    Setting ((A,D)::L) (E ∪ X)

variable {L : Cells V} {S : Finset V} {M E : Ed V}

lemma Setting.pairs (h : Setting L E) : Pairs (sites L) E := by
  induction h with
  | nil => exact Pairs.empty
  | add he _ _ _ hd _ ih => exact he.union ih hd

lemma Setting.edges [Fintype V] [DecidableRel H.Adj] (h : Setting L E) (hr : Rings H L) :
    E ⊆ H.edgeFinset := by
  induction h with
  | nil => exact empty_subset _
  | add he _ hj _ _ _ ih =>
    cases hr with
    | add q _ _ _ hr _ =>
      apply union_subset _ (ih hr)
      apply (subset_union_left.trans (le_of_eq hj)).trans
      intro e he'
      exact mem_edgeFinset.mpr (q.edges_subset_edgeSet (List.mem_toFinset.mp he'))

/-- The fixed matching is quantified before every possible exterior
    matching. Constancy for every two-color test expresses connectivity. -/
def Plan (S : Finset V) (L : Cells V) (M : Ed V) : Prop :=
  Pairs (S ∪ sites L) M ∧
  ∀ N : Ed V, Pairs S N → ∃ E, Setting L E ∧
    ∀ p, Flat M p → Flat N p → Flat E p → MonoOn (S ∪ sites L) p

theorem plan_base (hs : #S = 2) : ∃ M, Plan S [] M := by
  obtain ⟨a,b,h,rfl⟩ := card_eq_two.mp hs
  refine ⟨{s(a,b)},by simpa [sites] using Pairs.one h,?_⟩
  intro N _
  refine ⟨∅,Setting.nil,?_⟩
  intro p hp _ _ i hi j hj
  have h₁ := flat_one.mp hp
  simp only [sites,union_empty,mem_insert,mem_singleton] at hi hj
  grind

#print axioms Setting.pairs
#print axioms Setting.edges
#print axioms plan_base
end Erdos585.Wiring
