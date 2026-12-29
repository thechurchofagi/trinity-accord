/- Apache-2.0. Decomposing the exterior linear forest into disjoint paths. -/
import WireOutside

namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V : Type} [Fintype V] [DecidableEq V]
    {G : SimpleGraph V} [DecidableRel G.Adj] {S B : Finset V}

/-- A maximal path in a forest component starts at a leaf. -/
private lemma start_leaf (ha : ∀ ⦃v⦄ (c : G.Walk v v), ¬ c.IsCycle)
    {u v : V} {p : G.Walk u v} (hp : p.IsPath) (hn : ¬ p.Nil)
    (hmax : ∀ w, G.Adj u w → w ∈ p.support) : G.degree u = 1 := by
  refine degree_eq_one_iff_existsUnique_adj.mpr ⟨_,p.adj_snd hn,?_⟩
  intro w hw
  have hm := hmax w hw
  by_contra hne
  apply ha ((p.takeUntil w hm).cons hw.symm)
  refine (Walk.cons_isCycle_iff ..).mpr ⟨hp.takeUntil hm,fun he => hne ?_⟩
  have hadj : p.toSubgraph.Adj w u := Walk.adj_toSubgraph_iff_mem_edges.mpr
    (p.edges_takeUntil_subset_edges hm he)
  exact (hp.snd_of_toSubgraph_adj hadj.symm).symm

private lemma longest_forest_path (ha : ∀ ⦃v⦄ (c : G.Walk v v), ¬ c.IsCycle)
    {x : V} (hx : 0 < G.degree x) :
    ∃ u v : V, ∃ p : G.Walk u v, p.IsPath ∧ ¬ p.Nil ∧ G.Reachable x u ∧
      G.degree u = 1 ∧ G.degree v = 1 := by
  classical
  let A := (range (Fintype.card V)).filter fun n =>
    ∃ u v : V, ∃ p : G.Walk u v, p.IsPath ∧ G.Reachable x u ∧ p.length = n
  have mem {u v} (p : G.Walk u v) (hp : p.IsPath) (hr : G.Reachable x u) : p.length ∈ A :=
    mem_filter.mpr ⟨mem_range.mpr hp.length_lt,u,v,p,hp,hr,rfl⟩
  obtain ⟨y,hy⟩ := (G.degree_pos_iff_exists_adj x).mp hx
  have hne : A.Nonempty := ⟨_,mem hy.toWalk hy.isPath_toWalk (.refl _)⟩
  obtain ⟨u,v,p,hp,hr,hl⟩ := (mem_filter.mp (A.max'_mem hne)).2
  have hmax {a b} (q : G.Walk a b) (hq : q.IsPath) (h : G.Reachable x a) :
      q.length ≤ p.length := by
    rw [hl]
    exact le_max' A _ (mem q hq h)
  have hlen : 0 < p.length := lt_of_lt_of_le (by rw [hy.length_toWalk]; decide)
    (hmax hy.toWalk hy.isPath_toWalk (.refl _))
  have hn := Walk.not_nil_iff_lt_length.mpr hlen
  refine ⟨u,v,p,hp,hn,hr,start_leaf ha hp hn ?_,start_leaf ha hp.reverse ?_ ?_⟩
  · intro w hw
    by_contra h
    have := hmax (p.cons hw.symm) (hp.cons h) (hr.trans hw.reachable)
    simp at this
  · simpa [Walk.not_nil_iff_lt_length] using hlen
  · intro w hw
    by_contra h
    have := hmax (p.reverse.cons hw.symm) (hp.reverse.cons h)
      ((hr.trans ⟨p⟩).trans hw.reachable)
    simp at this

/-- Degree two at the internal vertices prevents any escape from the path.
    The path therefore spans the entire component. -/
private lemma forest_component (ha : ∀ ⦃v⦄ (c : G.Walk v v), ¬ c.IsCycle)
    (hd : ∀ v, G.degree v = if v ∈ S then 1 else if v ∈ B then 0 else 2)
    {x : V} (hx : x ∉ B) :
    ∃ u v : V, ∃ p : G.Walk u v, p.IsPath ∧ u ≠ v ∧ u ∈ S ∧ v ∈ S ∧
      (∀ y, y ∈ p.support ↔ G.Reachable x y) ∧ Disjoint (Link.interior p) (S ∪ B) := by
  have hpos : 0 < G.degree x := by rw [hd,ite_eq_right hx]; split <;> decide
  obtain ⟨u,v,p,hp,hn,hr,hu,hv⟩ := longest_forest_path ha hpos
  have leaf (a : V) (h : G.degree a = 1) : a ∈ S := by
    rw [hd] at h
    split at h
    · assumption
    · split at h <;> contradiction
  have interior (z : V) (hz : z ∈ p.support) (hzu : z ≠ u) (hzv : z ≠ v) :
      (p.toSubgraph.neighborSet z).ncard = 2 ∧ z ∉ S ∪ B := by
    obtain ⟨i,hi,hb⟩ := Walk.mem_support_iff_exists_getVert.mp hz
    have hi0 : i ≠ 0 := by rintro rfl; exact hzu (hi.symm.trans p.getVert_zero)
    have hie : i ≠ p.length := by rintro rfl; exact hzv (hi.symm.trans p.getVert_length)
    have hc := hp.ncard_neighborSet_toSubgraph_internal_eq_two hi0 (lt_of_le_of_ne hb hie)
    rw [hi] at hc
    have hle := Set.ncard_le_ncard (p.toSubgraph.neighborSet_subset z)
    rw [hc,G.ncard_neighborSet,hd] at hle
    refine ⟨hc,?_⟩
    split at hle
    · omega
    · split at hle
      · omega
      · rw [mem_union,not_or]; exact ⟨by assumption,by assumption⟩
  have full (z : V) (hz : z ∈ p.support) :
      p.toSubgraph.neighborSet z = G.neighborSet z := by
    apply Set.eq_of_subset_of_ncard_le (p.toSubgraph.neighborSet_subset z)
    rw [G.ncard_neighborSet]
    by_cases hzu : z = u
    · rw [hzu,hu,hp.neighborSet_toSubgraph_startpoint hn,Set.ncard_singleton]
    by_cases hzv : z = v
    · rw [hzv,hv,hp.neighborSet_toSubgraph_endpoint hn,Set.ncard_singleton]
    rw [(interior z hz hzu hzv).1,hd]
    split_ifs <;> decide
  refine ⟨u,v,p,hp,hp.nil_iff_eq.not.mp hn,leaf u hu,leaf v hv,?_,?_⟩
  · intro y
    refine ⟨fun hy => hr.trans ⟨p.takeUntil y hy⟩,fun hy => ?_⟩
    refine p.mem_verts_toSubgraph.mp
      ((hr.symm.trans hy).mem_subgraphVerts ?_ p.start_mem_verts_toSubgraph)
    intro z hz t ht
    exact (full z (p.mem_verts_toSubgraph.mp hz)).symm.subset ht
  · rw [Finset.disjoint_left]
    intro z hz
    obtain ⟨hs,he⟩ := mem_sdiff.mp hz
    simp only [mem_insert,mem_singleton,not_or] at he
    exact (interior z (List.mem_toFinset.mp hs) he.1 he.2).2

/-- Turn a vertex-disjoint path decomposition into the endpoint equivalence
    used by the wiring lemma. This also allows an empty index set. -/
theorem outside_of_paths {H : SimpleGraph V} {J : Type} [Fintype J]
    {l r : J → V} (P : ∀ i, H.Walk (l i) (r i))
    (hd : Disjoint S B)
    (hp : ∀ i, (P i).IsPath ∧ l i ≠ r i ∧ l i ∈ S ∧ r i ∈ S ∧
      Disjoint (Link.interior (P i)) (S ∪ B))
    (huniq : ∀ i j, ∀ v, v ∈ (P i).support → v ∈ (P j).support → i = j)
    (hcover : ∀ v, v ∉ B → ∃ i, v ∈ (P i).support) :
    Outside H S B := by
  let f : J × Bool → ↥S := fun z =>
    if z.2 then ⟨r z.1,(hp z.1).2.2.2.1⟩ else ⟨l z.1,(hp z.1).2.2.1⟩
  have hmem (i : J) (b : Bool) : (f (i,b)).val ∈ (P i).support := by
    cases b
    · exact (P i).start_mem_support
    · exact (P i).end_mem_support
  have hinj : Function.Injective f := by
    rintro ⟨i,b⟩ ⟨j,c⟩ e
    have hij := huniq i j _ (hmem i b) (by rw [e]; exact hmem j c)
    subst j
    have he := congrArg Subtype.val e
    cases b <;> cases c
    · rfl
    · exact ((hp i).2.1 he).elim
    · exact ((hp i).2.1 he.symm).elim
    · rfl
  have hsur : Function.Surjective f := by
    rintro ⟨v,hv⟩
    obtain ⟨i,hi⟩ := hcover v (Finset.disjoint_left.mp hd hv)
    have he : v ∈ ({l i,r i} : Finset V) := by
      by_contra hn
      exact Finset.disjoint_left.mp (hp i).2.2.2.2
        (mem_sdiff.mpr ⟨List.mem_toFinset.mpr hi,hn⟩) (mem_union_left _ hv)
    rcases mem_insert.mp he with h|h
    · exact ⟨(i,false),Subtype.ext h.symm⟩
    · exact ⟨(i,true),Subtype.ext (mem_singleton.mp h).symm⟩
  let w := Equiv.ofBijective f ⟨hinj,hsur⟩
  refine ⟨J,inferInstance,w,P,fun i => ⟨(hp i).1,(hp i).2.2.2.2⟩,?_,?_⟩
  · intro i _ j _ hij
    apply Finset.disjoint_left.mpr
    intro v hi hj
    exact hij (huniq i j v (List.mem_toFinset.mp (mem_sdiff.mp hi).1)
      (List.mem_toFinset.mp (mem_sdiff.mp hj).1))
  · apply eq_univ_of_forall
    intro v
    by_cases hv : v ∈ S ∪ B
    · exact mem_union_left _ hv
    rw [mem_union,not_or] at hv
    obtain ⟨i,hi⟩ := hcover v hv.2
    refine mem_union_right _ (mem_biUnion.mpr ⟨i,mem_univ _,?_⟩)
    change v ∈ Link.interior (P i)
    refine mem_sdiff.mpr ⟨List.mem_toFinset.mpr hi,?_⟩
    rw [mem_insert,mem_singleton,not_or]
    exact ⟨fun h => hv.1 (h.symm ▸ (hp i).2.2.1),fun h => hv.1 (h.symm ▸ (hp i).2.2.2.1)⟩

/-- For the exterior, prescribe one incident edge at each terminal, no
    edge on the reserved vertices, and two elsewhere. Acyclicity suffices
    to turn these counts into all the required exterior paths. -/
theorem forest_outside (H : SimpleGraph V) [DecidableRel H.Adj]
    {S B : Finset V} {Y : Ed V} (he : Y ⊆ H.edgeFinset)
    (hdeg : ∀ v, countAt Y v = if v ∈ S then 1 else if v ∈ B then 0 else 2)
    (hd : Disjoint S B) (ha : ∀ ⦃v⦄ (c : (Split.sub Y).Walk v v), ¬ c.IsCycle) :
    Outside H S B := by
  classical
  let G := Split.sub Y
  have hsub : G ≤ H := Split.sub_le he
  have hY : G.edgeFinset = Y := by
    unfold G
    ext e
    induction e using Sym2.inductionOn with
    | _ x y =>
      rw [mem_edgeFinset,Split.sub,mem_edgeSet,fromEdgeSet_adj]
      exact ⟨And.left,fun h => ⟨h,(H.mem_edgeSet.mp (mem_edgeFinset.mp (he h))).ne⟩⟩
  have hdg (v : V) : G.degree v = if v ∈ S then 1 else if v ∈ B then 0 else 2 := by
    rw [← card_incidenceFinset_eq_degree,incidenceFinset_eq_filter,hY]
    exact hdeg v
  let F : V → Finset V := fun x => univ.filter (G.Reachable x)
  let A := (univ \ B).image F
  have hF (x v : V) : v ∈ F x ↔ G.Reachable x v := by simp [F]
  have hex (i : ↥A) :
      ∃ u v : V, ∃ p : H.Walk u v, p.IsPath ∧ u ≠ v ∧ u ∈ S ∧ v ∈ S ∧
        Disjoint (Link.interior p) (S ∪ B) ∧ ∀ y, y ∈ p.support ↔ y ∈ i.val := by
    obtain ⟨x,hx,hxi⟩ := mem_image.mp i.property
    obtain ⟨u,v,p,hp,hne,hu,hv,hs,hdis⟩ := forest_component ha hdg (mem_sdiff.mp hx).2
    refine ⟨u,v,p.mapLe hsub,(Walk.isPath_mapLe _).mpr hp,hne,hu,hv,?_,?_⟩
    · unfold Link.interior
      rw [Walk.support_mapLe_eq_support]
      exact hdis
    · intro y
      rw [Walk.support_mapLe_eq_support,hs,← hxi,hF]
  choose l r P hp using hex
  apply outside_of_paths P hd (fun i =>
    ⟨(hp i).1,(hp i).2.1,(hp i).2.2.1,(hp i).2.2.2.1,(hp i).2.2.2.2.1⟩)
  · intro i j v hi hj
    have hvi := ((hp i).2.2.2.2.2 v).mp hi
    have hvj := ((hp j).2.2.2.2.2 v).mp hj
    obtain ⟨x,_,hxi⟩ := mem_image.mp i.property
    obtain ⟨y,_,hyj⟩ := mem_image.mp j.property
    rw [← hxi,hF] at hvi
    rw [← hyj,hF] at hvj
    have hxy := hvi.trans hvj.symm
    apply Subtype.ext
    rw [← hxi,← hyj]
    ext z
    rw [hF,hF]
    exact ⟨hxy.symm.trans,hxy.trans⟩
  · intro v hv
    let i : ↥A := ⟨F v,mem_image_of_mem F (mem_sdiff.mpr ⟨mem_univ _,hv⟩)⟩
    exact ⟨i,((hp i).2.2.2.2.2 v).mpr ((hF v v).mpr (.refl _))⟩

#print axioms outside_of_paths
#print axioms forest_outside
end Erdos585.Wiring
