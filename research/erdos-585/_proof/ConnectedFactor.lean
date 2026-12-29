/- Apache-2.0. A connected spanning 2-factor supplies a Hamiltonian cycle. -/
import CycleCovers
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Subgraph

namespace Erdos585.Common
open Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]

/-- Close a prefix of a longest path using the second neighbor of its initial vertex. -/
private lemma exists_cycle_of_two_regular [Nonempty V] (hr : G.IsRegularOfDegree 2) :
    ∃ w, ∃ c : G.Walk w w, c.IsCycle := by
  obtain ⟨u,v,p,hp,hmax⟩ := Walk.exists_isPath_forall_isPath_length_le_length G
  have hu : 1 < (G.neighborSet u).ncard := by
    rw [G.ncard_neighborSet,hr.degree_eq]
    exact Nat.one_lt_two
  obtain ⟨w,hw,hne⟩ := Set.exists_ne_of_one_lt_ncard hu p.snd
  have hwu : G.Adj w u := (show G.Adj u w from hw).symm
  have hm : w ∈ p.support := by
    by_contra hn
    have h := hmax w v (p.cons hwu) (hp.cons hn)
    simp at h
  refine ⟨w,(p.takeUntil w hm).cons hwu,(Walk.cons_isCycle_iff ..).mpr
    ⟨hp.takeUntil hm,fun he => hne ?_⟩⟩
  have hadj : p.toSubgraph.Adj w u := Walk.adj_toSubgraph_iff_mem_edges.mpr
    (p.edges_takeUntil_subset_edges hm he)
  exact (hp.snd_of_toSubgraph_adj hadj.symm).symm

/-- A cycle in a 2-regular graph already contains its entire connected component. -/
theorem hamiltonian_of_connected_two_regular (hr : G.IsRegularOfDegree 2) (hc : G.Connected) :
    G.IsHamiltonian := by
  have := hc.nonempty
  obtain ⟨w,c,hc'⟩ := exists_cycle_of_two_regular hr
  refine Walk.IsHamiltonianCycle.isHamiltonian (p := c)
    (Walk.isHamiltonianCycle_iff_isCycle_and_forall_mem_support.mpr ⟨hc',fun v => ?_⟩)
  refine c.mem_verts_toSubgraph.mp ((hc w v).mem_subgraphVerts ?_ c.start_mem_verts_toSubgraph)
  intro x hx y hy
  have heq : c.toSubgraph.neighborSet x = G.neighborSet x := by
    apply Set.eq_of_subset_of_ncard_le (c.toSubgraph.neighborSet_subset x)
    rw [G.ncard_neighborSet,hr.degree_eq,
      hc'.ncard_neighborSet_toSubgraph_eq_two (c.mem_verts_toSubgraph.mp hx)]
  exact heq.symm.subset hy

theorem hamiltonian_of_connected_factor {U : Finset (Sym2 V)} (hu : U ⊆ G.edgeFinset)
    (hr : RegularEdges U 2) (hc : (Split.sub U).Connected) : G.IsHamiltonian := by
  classical
  exact IsHamiltonian.mono (Split.sub_le hu) (hamiltonian_of_connected_two_regular hr hc)

#print axioms hamiltonian_of_connected_two_regular
#print axioms hamiltonian_of_connected_factor
end Erdos585.Common
