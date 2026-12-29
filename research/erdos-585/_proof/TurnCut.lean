/- Apache-2.0. Acyclicity under endpoint insertion and incident-edge exchange. -/
import WireFinish

namespace Erdos585.Separate
open Wiring Router Finset SimpleGraph
variable {V : Type} [DecidableEq V] {Y Z : Ed V} {x v : V}

/-- An inserted edge across components is a bridge. Any cycle avoiding
    this edge would already have been present before the exchange. -/
private lemma across_components
    (ha : ∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle)
    (hs : Z ⊆ Y) (hr : ¬ (Split.sub Z).Reachable x v) :
    ∀ ⦃u⦄ (p : (Split.sub (insert s(x,v) Z)).Walk u u), ¬p.IsCycle := by
  let G := Split.sub (insert s(x,v) Z)
  have hdel : G.deleteEdges {s(x,v)} ≤ Split.sub Z := by
    intro a b hab
    obtain ⟨hadj,hne⟩ := deleteEdges_adj.mp hab
    obtain ⟨he,hd⟩ := (fromEdgeSet_adj _).mp hadj
    exact (fromEdgeSet_adj _).mpr ⟨(mem_insert.mp he).resolve_left hne,hd⟩
  have hb : G.IsBridge s(x,v) := isBridge_iff.mpr fun h => hr (h.mono hdel)
  intro u p hp
  have hno := hb.notMem_edges_of_isCycle hp
  have he : ∀ e ∈ p.edges, e ∈ (Split.sub Y).edgeSet := by
    intro e he
    have h := p.edges_subset_edgeSet he
    rw [Split.sub,edgeSet_fromEdgeSet] at h ⊢
    exact ⟨hs ((mem_insert.mp h.1).resolve_left (fun heq => hno (heq ▸ he))),h.2⟩
  exact ha (p.transfer _ he) (hp.transfer _)

/-- If there is a path from v to x, take its first edge. Its deletion
    separates v from the entire tail of that path, in particular from x. -/
private lemma cut_to_disconnect
    (ha : ∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle)
    (hne : x ≠ v) (hr : (Split.sub Y).Reachable v x) :
    ∃ z, s(v,z) ∈ Y ∧ ¬ (Split.sub (Y.erase s(v,z))).Reachable x v := by
  obtain ⟨p,hp⟩ := hr.exists_isPath
  have hn := hp.nil_iff_eq.not.mpr hne.symm
  have hadj := p.adj_snd hn
  have hb : (Split.sub Y).IsBridge s(v,p.snd) :=
    (isBridge_iff_forall_cycle_notMem ((Split.sub Y).mem_edgeSet.mpr hadj)).mpr
      (fun _ c hc => (ha c hc).elim)
  have hn' : v ∉ p.tail.support := by
    rw [p.support_tail_of_not_nil hn]
    have h := hp.support_nodup
    rw [← p.cons_tail_support,List.nodup_cons] at h
    exact h.1
  have ht : ((Split.sub Y).deleteEdges {s(v,p.snd)}).Reachable p.snd x :=
    reachable_deleteEdges_iff_exists_walk.mpr
      ⟨p.tail,fun he => hn' (p.tail.fst_mem_support_of_mem_edges he)⟩
  have hs : Split.sub (Y.erase s(v,p.snd)) ≤ (Split.sub Y).deleteEdges {s(v,p.snd)} := by
    intro a b hab
    obtain ⟨he,hd⟩ := (fromEdgeSet_adj _).mp hab
    exact deleteEdges_adj.mpr ⟨(fromEdgeSet_adj _).mpr ⟨(mem_erase.mp he).2,hd⟩,(mem_erase.mp he).1⟩
  exact ⟨p.snd,((fromEdgeSet_adj _).mp hadj).1,
    fun h => isBridge_iff.mp hb (ht.trans (h.mono hs)).symm⟩

/-- Exchange at a vertex of positive incidence. Looplessness and absence of
    the inserted edge are retained for compatibility with the degree lemmas.
    The acyclicity argument itself does not require either condition. -/
theorem cut_edge
    (ha : ∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle)
    (_hy : ∀ a b, s(a,b) ∈ Y → a ≠ b) (hne : x ≠ v) (_hmiss : s(x,v) ∉ Y)
    (hpos : 0 < countAt Y v) :
    ∃ z, s(v,z) ∈ Y ∧ ∀ ⦃u⦄ (p : (Split.sub (insert s(x,v) (Y.erase s(v,z)))).Walk u u),
      ¬p.IsCycle := by
  by_cases hr : (Split.sub Y).Reachable v x
  · obtain ⟨z,hz,hn⟩ := cut_to_disconnect ha hne hr
    exact ⟨z,hz,across_components ha (erase_subset _ _) hn⟩
  have hex : ∃ z, s(v,z) ∈ Y := by
    obtain ⟨e,he⟩ := card_pos.mp hpos
    obtain ⟨he,hv⟩ := mem_filter.mp he
    induction e using Sym2.inductionOn with
    | _ a b =>
      rcases Sym2.mem_iff.mp hv with rfl|rfl
      · exact ⟨b,he⟩
      · exact ⟨a,by rw [Sym2.eq_swap]; exact he⟩
  obtain ⟨z,hz⟩ := hex
  have hs : Split.sub (Y.erase s(v,z)) ≤ Split.sub Y := by
    intro a b hab
    obtain ⟨he,hd⟩ := (fromEdgeSet_adj _).mp hab
    exact (fromEdgeSet_adj _).mpr ⟨(mem_erase.mp he).2,hd⟩
  exact ⟨z,hz,across_components ha (erase_subset _ _) (fun h => hr (h.symm.mono hs))⟩

/-- Joining a previously isolated vertex cannot create a cycle. -/
theorem join_edge
    (ha : ∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle)
    (_hy : ∀ a b, s(a,b) ∈ Y → a ≠ b) (hne : x ≠ v) (_hmiss : s(x,v) ∉ Y)
    (hz : countAt Y v = 0) :
    ∀ ⦃u⦄ (p : (Split.sub (insert s(x,v) Y)).Walk u u), ¬p.IsCycle := by
  apply across_components ha Subset.rfl
  intro hr
  obtain ⟨p,hp⟩ := hr.symm.exists_isPath
  have hadj := p.adj_snd (hp.nil_iff_eq.not.mpr hne.symm)
  have hpos : 0 < countAt Y v := card_pos.mpr
    ⟨s(v,p.snd),mem_filter.mpr ⟨((fromEdgeSet_adj _).mp hadj).1,Sym2.mem_iff.mpr (.inl rfl)⟩⟩
  exact hpos.ne' hz

#print axioms cut_edge
#print axioms join_edge
end Erdos585.Separate
