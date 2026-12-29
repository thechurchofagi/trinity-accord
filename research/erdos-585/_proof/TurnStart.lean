/- Apache-2.0. Starting forest from the permutation cover. In maximum
   degree two a cycle would be an entire component without an endpoint. -/
import WireFinish

namespace Erdos585.Separate
open Wiring Router Finset Switching
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {S B W : Finset V} {Y : Ed V}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {K : ℝ} {u : ℕ}

/-- In maximum degree two, an endpoint in each nontrivial component
    rules out every cycle. It suffices to test Boolean colourings. -/
theorem no_cycle_of_flat (he : Y ⊆ H.edgeFinset)
    (hd : ∀ v, countAt Y v = if v ∈ S then 1 else if v ∈ B then 0 else 2)
    (hp : ∀ v, v ∉ S → v ∉ B → ∀ p, Flat Y p → ∃ w ∈ S, p w = p v) :
    ∀ ⦃v⦄ (c : (Split.sub Y).Walk v v), ¬ c.IsCycle := by
  classical
  let G := Split.sub Y
  have hY : G.edgeFinset = Y := by
    unfold G
    ext e
    induction e using Sym2.inductionOn with
    | _ x y =>
      rw [SimpleGraph.mem_edgeFinset,Split.sub,SimpleGraph.mem_edgeSet,
        SimpleGraph.fromEdgeSet_adj]
      exact ⟨And.left,fun h => ⟨h,(H.mem_edgeSet.mp (SimpleGraph.mem_edgeFinset.mp (he h))).ne⟩⟩
  have hdeg (v : V) : G.degree v = if v ∈ S then 1 else if v ∈ B then 0 else 2 := by
    rw [← SimpleGraph.card_incidenceFinset_eq_degree,SimpleGraph.incidenceFinset_eq_filter,hY]
    exact hd v
  intro v c hc
  have full (x : V) (hx : x ∈ c.support) :
      x ∉ S ∧ x ∉ B ∧ c.toSubgraph.neighborSet x = G.neighborSet x := by
    have hle := Set.ncard_le_ncard (c.toSubgraph.neighborSet_subset x)
    rw [G.ncard_neighborSet,hdeg,hc.ncard_neighborSet_toSubgraph_eq_two hx] at hle
    have hs : x ∉ S := by intro h; rw [ite_eq_left h] at hle; omega
    have hb : x ∉ B := by intro h; rw [ite_eq_right hs,ite_eq_left h] at hle; omega
    refine ⟨hs,hb,Set.eq_of_subset_of_ncard_le (c.toSubgraph.neighborSet_subset x) ?_⟩
    rw [G.ncard_neighborSet,hdeg,ite_eq_right hs,ite_eq_right hb,
      hc.ncard_neighborSet_toSubgraph_eq_two hx]
  have step (x y : V) (hx : x ∈ c.support) (h : G.Adj x y) : y ∈ c.support := by
    refine c.snd_mem_support_of_mem_edges (show s(x,y) ∈ c.edges from ?_)
    apply SimpleGraph.Walk.adj_toSubgraph_iff_mem_edges.mp
    change y ∈ c.toSubgraph.neighborSet x
    rw [(full x hx).2.2]
    exact h
  let p (x : V) := decide (x ∈ c.support)
  have hf : Flat Y p := by
    intro x y h
    have ha : G.Adj x y :=
      G.mem_edgeSet.mp (SimpleGraph.mem_edgeFinset.mp (hY.symm ▸ h))
    have hi : x ∈ c.support ↔ y ∈ c.support :=
      ⟨fun h => step x y h ha,fun h => step y x h ha.symm⟩
    simp only [p,hi]
  obtain ⟨hv,hv',_⟩ := full v c.start_mem_support
  obtain ⟨w,hw,h⟩ := hp v hv hv' p hf
  have hw' : w ∈ c.support := by simpa [p,c.start_mem_support] using h
  exact (full w hw').1 hw

theorem outside_forest (h : Outside H S B) : Forest H S B := by
  obtain ⟨J,inst,z,Q,hq,hd,hfull⟩ := h
  obtain ⟨M,_,hM⟩ := index_pairs z
  obtain ⟨he,hc,_⟩ := lay z hM Q
    (fun i => ⟨(hq i).1,(hq i).2.mono_right subset_union_left⟩) hd
  have his (v : V) : v ∈ core z Q ↔ v ∉ S ∧ v ∉ B := by
    constructor
    · intro hv
      obtain ⟨i,_,hi⟩ := mem_biUnion.mp hv
      exact not_or.mp (fun h => disjoint_left.mp (hq i).2 hi (mem_union.mpr h))
    · intro hv
      have h : v ∈ S ∪ B ∪ core z Q := by rw [hfull]; exact mem_univ _
      exact (mem_union.mp h).resolve_left (fun h => not_or.mpr hv (mem_union.mp h))
  have hdeg (v : V) : countAt (tracks z Q) v =
      if v ∈ S then 1 else if v ∈ B then 0 else 2 := by
    rw [hc.deg]
    simp only [his]
    split_ifs <;> grind
  refine ⟨tracks z Q,he,hdeg,no_cycle_of_flat he hdeg ?_⟩
  intro v hs hb p hf
  obtain ⟨i,_,hi⟩ := mem_biUnion.mp ((his v).mpr ⟨hs,hb⟩)
  have hsub : (Q i).edges.toFinset ⊆ tracks z Q :=
    fun _ h => mem_biUnion.mpr ⟨i,mem_univ _,h⟩
  exact ⟨(z (i,false)).val,(z (i,false)).property,wire_flat (Q i) (hf.restrict hsub)
    (List.mem_toFinset.mp (mem_sdiff.mp hi).1)⟩

theorem start_forest (h : BallCover H l r σ Z K u)
    (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ W ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) :
    Forest H (ExpCut.ends l (σ.toEmbedding.trans r) Z) (univ \ W) := by
  obtain ⟨m,_,hr,_⟩ := h.1
  exact outside_forest (runs_outside hr hsep hu)

#print axioms no_cycle_of_flat
#print axioms outside_forest
#print axioms start_forest
end Erdos585.Separate
