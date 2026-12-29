/- Apache-2.0. A nonempty two-factor on a prescribed vertex set whose
   flat colourings are constant there is a single cycle, with exact edges. -/
import WireBase
namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V : Type} [Fintype V] [DecidableEq V]
    {G : SimpleGraph V} [DecidableRel G.Adj] {S : Finset V}

/-- A longest path has positive length, so its first vertex cannot be
    one of the isolated vertices outside the designated set. -/
private lemma factor_cycle (hne : S.Nonempty)
    (hd : ∀ v, G.degree v = if v ∈ S then 2 else 0) :
    ∃ w, ∃ c : G.Walk w w, c.IsCycle := by
  obtain ⟨z,hz⟩ := hne
  let _ : Nonempty V := ⟨z⟩
  have hz' : 0 < G.degree z := by rw [hd,ite_eq_left hz]; decide
  obtain ⟨t,ht⟩ := (G.degree_pos_iff_exists_adj z).mp hz'
  obtain ⟨u,v,p,hp,hmax⟩ := Walk.exists_isPath_forall_isPath_length_le_length G
  have hp' : 0 < p.length :=
    lt_of_lt_of_le (by rw [ht.length_toWalk]; decide) (hmax z t ht.toWalk ht.isPath_toWalk)
  have hu' := (G.degree_pos_iff_exists_adj u).mpr
    ⟨p.snd,p.adj_snd (Walk.not_nil_iff_lt_length.mpr hp')⟩
  have hu : 1 < (G.neighborSet u).ncard := by
    rw [G.ncard_neighborSet]
    rw [hd] at hu' ⊢
    split at hu' <;> simp_all only [ite_true,Nat.lt_irrefl,Nat.one_lt_two]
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

/-- Every vertex of the cycle uses its two incident edges. Its support
    indicator is therefore flat, including on all other components. -/
private lemma cycle_complete (hd : ∀ v, G.degree v = if v ∈ S then 2 else 0)
    (hf : ∀ p, Flat G.edgeFinset p → MonoOn S p)
    {w : V} {c : G.Walk w w} (hc : c.IsCycle) :
    c.support.toFinset = S ∧ c.edges.toFinset = G.edgeFinset := by
  have full (x : V) (hx : x ∈ c.support) :
      x ∈ S ∧ c.toSubgraph.neighborSet x = G.neighborSet x := by
    have hle := Set.ncard_le_ncard (c.toSubgraph.neighborSet_subset x)
    rw [G.ncard_neighborSet,hd,hc.ncard_neighborSet_toSubgraph_eq_two hx] at hle
    have hs : x ∈ S := by
      by_contra h
      rw [ite_eq_right h] at hle
      omega
    refine ⟨hs,Set.eq_of_subset_of_ncard_le (c.toSubgraph.neighborSet_subset x) ?_⟩
    rw [G.ncard_neighborSet,hd,ite_eq_left hs,hc.ncard_neighborSet_toSubgraph_eq_two hx]
  have takes (x y : V) (hx : x ∈ c.support) (h : G.Adj x y) :
      s(x,y) ∈ c.edges := by
    apply Walk.adj_toSubgraph_iff_mem_edges.mp
    change y ∈ c.toSubgraph.neighborSet x
    rw [(full x hx).2]
    exact h
  let p (x : V) := decide (x ∈ c.support)
  have hp : Flat G.edgeFinset p := by
    intro x y he
    have hxy : G.Adj x y := G.mem_edgeSet.mp (mem_edgeFinset.mp he)
    have iff' : x ∈ c.support ↔ y ∈ c.support :=
      ⟨fun hx => c.snd_mem_support_of_mem_edges (takes x y hx hxy),
        fun hy => c.snd_mem_support_of_mem_edges (takes y x hy hxy.symm)⟩
    simp only [p,iff']
  have all (x : V) (hx : x ∈ S) : x ∈ c.support := by
    have h := hf p hp x hx w (full w c.start_mem_support).1
    simpa [p,c.start_mem_support] using h
  constructor
  · ext x
    rw [List.mem_toFinset]
    exact ⟨fun hx => (full x hx).1,all x⟩
  · ext e
    rw [List.mem_toFinset,mem_edgeFinset]
    refine ⟨fun he => c.edges_subset_edgeSet he,?_⟩
    induction e using Sym2.inductionOn with
    | _ x y =>
      intro he
      have hxy := G.mem_edgeSet.mp he
      have hs : x ∈ S := by
        have hpos := (G.degree_pos_iff_exists_adj x).mpr ⟨y,hxy⟩
        by_contra h
        rw [hd,ite_eq_right h] at hpos
        omega
      exact takes x y (all x hs) hxy

theorem single_cycle (H : SimpleGraph V) [DecidableRel H.Adj] {S : Finset V} {E : Ed V}
    (hne : S.Nonempty) (he : E ⊆ H.edgeFinset)
    (hdeg : ∀ v, #(E.filter fun e => v ∈ e) = if v ∈ S then 2 else 0)
    (hf : ∀ p, Flat E p → MonoOn S p) :
    ∃ v, ∃ q : H.Walk v v, q.IsCycle ∧ q.support.toFinset = S ∧ q.edges.toFinset = E := by
  classical
  let G := Split.sub E
  have hsub : G ≤ H := Split.sub_le he
  have hE : G.edgeFinset = E := by
    unfold G
    ext e
    induction e using Sym2.inductionOn with
    | _ x y =>
      rw [mem_edgeFinset,Split.sub,mem_edgeSet,fromEdgeSet_adj]
      exact ⟨And.left,fun h => ⟨h,(H.mem_edgeSet.mp (mem_edgeFinset.mp (he h))).ne⟩⟩
  have hd (v : V) : G.degree v = if v ∈ S then 2 else 0 := by
    rw [← card_incidenceFinset_eq_degree,incidenceFinset_eq_filter,hE,hdeg]
  obtain ⟨v,q,hq⟩ := factor_cycle hne hd
  obtain ⟨hs,ht⟩ := cycle_complete hd (by rw [hE]; exact hf) hq
  refine ⟨v,q.mapLe hsub,(Walk.isCycle_mapLe _).mpr hq,?_,?_⟩
  · rw [Walk.support_mapLe_eq_support,hs]
  · rw [Walk.edges_mapLe_eq_edges,ht,hE]

#print axioms single_cycle
end Erdos585.Wiring
