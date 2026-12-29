/- Apache-2.0. Statement correspondence test against the definitions in
   google-deepmind/formal-conjectures, FormalConjectures/ErdosProblems/585.lean
   Copyright 2026 The Formal Conjectures Authors. Source blob
   de5b0cbcde9fa7c41d07167f12b80e6fd34d9614.
   Test in a separate namespace, using the original graph predicates.
   Only the answers are filled in. -/
import Submission

open SimpleGraph Filter Asymptotics
namespace Check585


/--
`G` contains two edge-disjoint cycles with the same vertex set: cycles `p` and `q` of `G` that
visit the same vertices and traverse no common edge.
-/
def HasTwoEdgeDisjointCyclesSameVertexSet {V : Type*} (G : SimpleGraph V) : Prop :=
  ∃ (u v : V) (p : G.Walk u u) (q : G.Walk v v), p.IsCycle ∧ q.IsCycle ∧
    {w | w ∈ p.support} = {w | w ∈ q.support} ∧ List.Disjoint p.edges q.edges

/--
`maxEdges n` is the maximum number of edges of a graph on `n` vertices that does not contain two
edge-disjoint cycles with the same vertex set. The set of edge counts contains `0` (the edgeless
graph) and is bounded by `n.choose 2`, so the supremum is attained.
-/
noncomputable def maxEdges (n : ℕ) : ℕ :=
  sSup {m | ∃ G : SimpleGraph (Fin n), ¬ HasTwoEdgeDisjointCyclesSameVertexSet G ∧
    G.edgeSet.ncard = m}


def erdos_585.answer : ℕ → ℕ := Erdos585.value
noncomputable def erdos_585.variants.isTheta.answer : ℕ → ℝ :=
  fun n => (n:ℝ) * Real.log (Real.log n)

theorem erdos_585 : ∀ n, maxEdges n = erdos_585.answer n :=
  Erdos585.erdos_585

theorem erdos_585.variants.isTheta :
    (fun n ↦ (maxEdges n : ℝ)) =Θ[atTop] erdos_585.variants.isTheta.answer :=
  Erdos585.erdos_585.variants.isTheta

theorem forcing :
    ∃ c : ℝ, 0 < c ∧ ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      c * (n : ℝ) * Real.log (Real.log n) ≤ G.edgeSet.ncard →
      HasTwoEdgeDisjointCyclesSameVertexSet G :=
  Erdos585.upper_sharp

theorem erdos_585.variants.lower_bound :
    ∃ c : ℝ, 0 < c ∧ ∀ᶠ n : ℕ in atTop, ∃ G : SimpleGraph (Fin n),
      ¬ HasTwoEdgeDisjointCyclesSameVertexSet G ∧
      c * (n : ℝ) * Real.log (Real.log n) ≤ G.edgeSet.ncard :=
  Erdos585.erdos_585.variants.lower_bound

theorem erdos_585.variants.upper_bound :
    ∃ t c : ℝ, 0 < c ∧ ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      c * (n : ℝ) * (Real.log n) ^ t ≤ G.edgeSet.ncard →
      HasTwoEdgeDisjointCyclesSameVertexSet G :=
  Erdos585.erdos_585.variants.upper_bound

#check Erdos585.sample_at
#check Erdos585.order_585
#check Erdos585.upper_sharp
#print Erdos585.erdos_585.variants.isTheta.answer
#print Erdos585.erdos_585.answer
#print axioms erdos_585
#print axioms erdos_585.variants.isTheta
#print axioms forcing
#print axioms erdos_585.variants.lower_bound
#print axioms erdos_585.variants.upper_bound
end Check585
