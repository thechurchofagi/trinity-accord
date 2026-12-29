/- Apache-2.0. Lift an abstract matching to a vertex-disjoint family
   of paths and propagate Boolean equality through every wire. -/
import WireLiftPath

namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V I : Type} [DecidableEq V] [Fintype V] [Fintype I]
    {H : SimpleGraph V} [DecidableRel H.Adj] {S : Finset V} {M : Ed V}

theorem wire_lift (z : I × Bool ≃ ↥S)
    (hm : ∀ a b, s(a,b) ∈ M ↔ ∃ i, s(a,b) = s((z (i,false)).val,(z (i,true)).val))
    (P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val)
    (hp : ∀ i, (P i).IsPath ∧ Disjoint (Link.interior (P i)) S)
    (hd : (Set.univ : Set I).PairwiseDisjoint fun i => Link.interior (P i)) :
    let Z := univ.biUnion fun i => Link.interior (P i)
    let E := univ.biUnion fun i => (P i).edges.toFinset
    E ⊆ H.edgeFinset ∧ Disjoint Z S ∧
    (∀ v, #(E.filter fun e => v ∈ e) = (if v ∈ S then 1 else 0) + (if v ∈ Z then 2 else 0)) ∧
    (∀ p, Flat E p → Flat M p ∧ (MonoOn S p → MonoOn (S ∪ Z) p)) ∧
    ∀ x y, s(x,y) ∈ E → (x ∈ S ∪ Z ∧ y ∈ S ∪ Z) ∧
      ((∀ i, (Link.interior (P i)).Nonempty) → x ∈ Z ∨ y ∈ Z) := by
  intro Z E
  have hz (i : I) : Link.interior (P i) ⊆ Z :=
    fun _ h => mem_biUnion.mpr ⟨i,mem_univ _,h⟩
  have hdis : Disjoint Z S := by
    apply Finset.disjoint_left.mpr
    intro v hv
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp hv
    exact Finset.disjoint_left.mp (hp i).2 hi
  have hsupp (i : I) (v : V) (hv : v ∈ (P i).support) : v ∈ S ∪ Z := by
    rcases wire_support (P i) hv with rfl|rfl|h
    · exact mem_union_left _ (z (i,false)).property
    · exact mem_union_left _ (z (i,true)).property
    exact mem_union_right _ (hz i h)
  have has (v : V) (hv : v ∈ S ∪ Z) : ∃ i, v ∈ (P i).support := by
    rcases mem_union.mp hv with h|h
    · obtain ⟨⟨i,t⟩,he⟩ := z.surjective ⟨v,h⟩
      refine ⟨i,?_⟩
      have ht : (z (i,t)).val = v := congrArg Subtype.val he
      rw [← ht]
      cases t
      · exact (P i).start_mem_support
      exact (P i).end_mem_support
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp h
    exact ⟨i,List.mem_toFinset.mp (mem_sdiff.mp hi).1⟩
  have hport (i : I) (v : V) (hv : v ∈ (P i).support) (hs : v ∈ S) :
      ∃ t : Bool, v = (z (i,t)).val := by
    rcases wire_support (P i) hv with h|h|h
    · exact ⟨false,h⟩
    · exact ⟨true,h⟩
    exact (Finset.disjoint_left.mp (hp i).2 h hs).elim
  have huniq (v : V) (i j : I) (hi : v ∈ (P i).support) (hj : v ∈ (P j).support) : i = j := by
    by_cases hs : v ∈ S
    · obtain ⟨t,ht⟩ := hport i v hi hs
      obtain ⟨w,hw⟩ := hport j v hj hs
      exact congrArg Prod.fst (z.injective (Subtype.ext (ht.symm.trans hw)))
    have hinner (k : I) (hk : v ∈ (P k).support) : v ∈ Link.interior (P k) := by
      rcases wire_support (P k) hk with rfl|rfl|h
      · exact (hs (z _).property).elim
      · exact (hs (z _).property).elim
      exact h
    by_contra hne
    exact Finset.disjoint_left.mp (hd (Set.mem_univ i) (Set.mem_univ j) hne) (hinner i hi) (hinner j hj)
  refine ⟨?_,hdis,?_,?_,?_⟩
  · intro e he
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp he
    exact mem_edgeFinset.mpr ((P i).edges_subset_edgeSet (List.mem_toFinset.mp hi))
  · intro v
    by_cases h : v ∈ S ∪ Z
    · obtain ⟨i,hi⟩ := has v h
      have hfilter : E.filter (fun e => v ∈ e) = (P i).edges.toFinset.filter (fun e => v ∈ e) := by
        apply Subset.antisymm
        · intro e he
          obtain ⟨hE,hv⟩ := mem_filter.mp he
          obtain ⟨j,_,hj⟩ := mem_biUnion.mp hE
          have hji := huniq v j i (Walk.mem_support_of_mem_edges (List.mem_toFinset.mp hj) hv) hi
          subst j
          exact mem_filter.mpr ⟨hj,hv⟩
        exact filter_subset_filter _ (fun _ he => mem_biUnion.mpr ⟨i,mem_univ _,he⟩)
      rw [hfilter]
      have hc := wire_incidence (P i) (hp i).1 v
      rw [ite_eq_left hi] at hc
      have hne : (z (i,false)).val ≠ (z (i,true)).val := by
        intro he
        have hh := z.injective (Subtype.ext he)
        simp at hh
      by_cases hs : v ∈ S
      · have hn := Finset.disjoint_left.mp hdis.symm hs
        rw [ite_eq_left hs,ite_eq_right hn]
        obtain ⟨t,rfl⟩ := hport i v hi hs
        cases t
        · simp [hne] at hc; omega
        · simp [hne.symm] at hc; omega
      · have hn := (mem_union.mp h).resolve_left hs
        have h₀ (t : Bool) : v ≠ (z (i,t)).val := fun h' => hs (h' ▸ (z (i,t)).property)
        rw [ite_eq_right hs,ite_eq_left hn]
        simp [h₀] at hc
        exact hc
    · have hem : E.filter (fun e => v ∈ e) = ∅ := by
        apply eq_empty_iff_forall_notMem.mpr
        intro e he
        obtain ⟨hE,hv⟩ := mem_filter.mp he
        obtain ⟨i,_,hi⟩ := mem_biUnion.mp hE
        exact h (hsupp i v (Walk.mem_support_of_mem_edges (List.mem_toFinset.mp hi) hv))
      simp only [mem_union,not_or] at h
      simp [hem,h.1,h.2]
  · intro p hf
    have hpath (i : I) : Flat (P i).edges.toFinset p :=
      hf.restrict (fun _ h => mem_biUnion.mpr ⟨i,mem_univ _,h⟩)
    constructor
    · intro a b h
      obtain ⟨i,hi⟩ := (hm a b).mp h
      have hh := wire_flat (P i) (hpath i) (P i).end_mem_support
      rcases Sym2.eq_iff.mp hi with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · exact hh
      exact hh.symm
    · intro h x hx y hy
      obtain ⟨i,hi⟩ := has x hx
      obtain ⟨j,hj⟩ := has y hy
      exact (wire_flat (P i) (hpath i) hi).symm.trans
        ((h _ (z (i,false)).property _ (z (j,false)).property).trans
          (wire_flat (P j) (hpath j) hj))
  · intro x y he
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp he
    have h := List.mem_toFinset.mp hi
    exact ⟨⟨hsupp i x ((P i).fst_mem_support_of_mem_edges h),
      hsupp i y ((P i).snd_mem_support_of_mem_edges h)⟩,fun hne =>
      (wire_edge_interior (P i) (hp i).1 h (hne i)).imp (fun q => hz i q) (fun q => hz i q)⟩

#print axioms wire_lift
end Erdos585.Wiring
