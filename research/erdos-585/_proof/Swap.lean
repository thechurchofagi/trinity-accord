/- Apache-2.0. Section 8.2. Splice the exterior forest into the run
   cover. Every nontrivial component retains an original cut endpoint. -/
import SwapBase
namespace Erdos585.Weave
open Finset Switching Wiring Router Separate
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U W D T S : Finset V} {B M Y : Ed V}

/-- Work inside the graph of the given forest, so the paths returned by
    the decomposition preserve every colouring flat on its edges. -/
theorem forest_terminal (hD : D ⊆ W) (he : Y ⊆ H.edgeFinset)
    (hd : ∀ v, countAt Y v = if v ∈ D then 1 else if v ∈ univ \ W then 0 else 2)
    (ha : ∀ ⦃v⦄ (c : (Split.sub Y).Walk v v), ¬ c.IsCycle)
    (p : V → Bool) (hp : Flat Y p) (v : V) (hv : v ∈ W) :
    ∃ w ∈ D, p w = p v := by
  classical
  by_cases h : v ∈ D
  · exact ⟨v,h,rfl⟩
  have sub : Y ⊆ (Split.sub Y).edgeFinset := by
    intro e
    induction e using Sym2.inductionOn with
    | _ x y =>
      intro hxy
      exact SimpleGraph.mem_edgeFinset.mpr ((Split.sub Y).mem_edgeSet.mpr
        ⟨hxy,(H.mem_edgeSet.mp (SimpleGraph.mem_edgeFinset.mp (he hxy))).ne⟩)
  have hdis : Disjoint D (univ \ W) :=
    disjoint_left.mpr fun _ hx hy => (mem_sdiff.mp hy).2 (hD hx)
  obtain ⟨J,_,z,Q,_,_,hfull⟩ := forest_outside (Split.sub Y) sub hd hdis ha
  have hv' : v ∈ D ∪ (univ \ W) ∪ core z Q := by rw [hfull]; exact mem_univ _
  have hc : v ∈ core z Q := (mem_union.mp hv').resolve_left fun hn =>
    (mem_sdiff.mp ((mem_union.mp hn).resolve_left h)).2 hv
  obtain ⟨i,_,hi⟩ := mem_biUnion.mp hc
  have hs := List.mem_toFinset.mp (mem_sdiff.mp hi).1
  exact ⟨(z (i,false)).val,(z (i,false)).property,hp.wire ⟨(Q i).takeUntil v hs⟩⟩

omit [Fintype V] in
private lemma incident {x : V} (h : 0 < countAt M x) : ∃ y, s(x,y) ∈ M := by
  obtain ⟨e,he⟩ := card_pos.mp h
  obtain ⟨he,hx⟩ := mem_filter.mp he
  induction e using Sym2.inductionOn with
  | _ a b =>
    rcases Sym2.mem_iff.mp hx with rfl|rfl
    · exact ⟨b,he⟩
    · exact ⟨a,by rw [Sym2.eq_swap]; exact he⟩

omit [Fintype V] in
private lemma positive {x y : V} (h : s(x,y) ∈ M) : 0 < countAt M x :=
  card_pos.mpr ⟨_,mem_filter.mpr ⟨h,Sym2.mem_iff.mpr (.inl rfl)⟩⟩

theorem join_base (hdis : Disjoint W U) (hD : D ⊆ W)
    (hf : Forest H D (univ \ W)) (hT : T ⊆ U) (hS : S ⊆ U)
    (he : M ⊆ H.edgeFinset) (hc : ∀ v, countAt M v = if v ∈ D ∪ T then 1 else 0)
    (hp : ∀ x y, s(x,y) ∈ M → x ∈ T ∨ y ∈ T)
    (hb : B ⊆ H.edgeFinset) (hbm : Disjoint B M)
    (hdeg : ∀ v, countAt B v = (if v ∈ U \ T then 1 else 0) +
      (if v ∈ U \ S then 1 else 0))
    (hflat : ∀ p, Flat B p → ∀ v ∈ U, ∃ w ∈ S, p w = p v) :
    Forest H S (univ \ (W ∪ U)) := by
  obtain ⟨Y,hy,hd,ha⟩ := hf
  have hout (x : V) (hx : x ∈ U) : x ∉ W := disjoint_left.mp hdis.symm hx
  have hno (x y : V) (hx : x ∈ U) (h : s(x,y) ∈ Y) : False := by
    have hpos := positive h
    simp [hd,hout x hx,show x ∉ D from fun hh => hout x hx (hD hh)] at hpos
  have hsep : Disjoint Y (B ∪ M) := by
    apply disjoint_left.mpr
    intro e
    induction e using Sym2.inductionOn with
    | _ x y =>
      intro h h'
      rcases mem_union.mp h' with h'|h'
      · apply hno x y _ h
        by_contra hn
        have hpos := positive h'
        simp [hdeg,hn] at hpos
      · rcases hp x y h' with hx|hy'
        · exact hno x y (hT hx) h
        · exact hno y x (hT hy') (by rw [Sym2.eq_swap]; exact h)
  have sub := union_subset hy (union_subset hb he)
  have deg (v : V) : countAt (Y ∪ (B ∪ M)) v =
      if v ∈ S then 1 else if v ∈ univ \ (W ∪ U) then 0 else 2 := by
    rw [countAt_union hsep,countAt_union hbm,hd,hdeg,hc]
    by_cases hu : v ∈ U
    · have hn : v ∉ D := fun h => hout v hu (hD h)
      by_cases hs : v ∈ S <;> by_cases ht : v ∈ T <;> simp [hu,hout v hu,hn,hs,ht]
    · have ht : v ∉ T := fun h => hu (hT h)
      have hs : v ∉ S := fun h => hu (hS h)
      by_cases hv : v ∈ D
      · simp [hu,ht,hs,hv,hD hv]
      · by_cases hw : v ∈ W <;> simp [hu,ht,hs,hv,hw]
  refine ⟨_,sub,deg,no_cycle_of_flat sub deg ?_⟩
  intro v _ hv p h
  have reach := hflat p (h.restrict (subset_union_left.trans subset_union_right))
  by_cases hu : v ∈ U
  · exact reach v hu
  have hw : v ∈ W := by simpa [hu] using hv
  obtain ⟨x,hx,hxv⟩ := forest_terminal hD hy hd ha p (h.restrict subset_union_left) v hw
  obtain ⟨y,hxy⟩ := incident (show 0 < countAt M x by simp [hc,hx])
  have hy' := (hp x y hxy).resolve_left (fun ht => hout x (hT ht) (hD hx))
  obtain ⟨w,hw',hwy⟩ := reach y (hT hy')
  have e := h x y (mem_union_right _ (mem_union_right _ hxy))
  exact ⟨w,hw',hwy.trans (e.symm.trans hxv)⟩

variable {l r : I ↪ V} {σ : Equiv.Perm I} {Z A : Finset I}
    {m : ↥Z → ℕ} {K : ℝ} {u : ℕ}

theorem swap (hcov : WalkCover H l r σ Z K u) (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hdis : Disjoint W U) (hD : D ⊆ W) (hf : Forest H D (univ \ W))
    (huniq : ∀ i ∈ A, ∀ j ∈ A, ∀ z : ↥Z,
      l i ∈ runList l r σ z (m z) → l j ∈ runList l r σ z (m z) → i = j)
    (hm : CutRuns σ Z m) (he : M ⊆ H.edgeFinset)
    (hc : ∀ v, countAt M v = if v ∈ D ∪ A.image l ∪ A.image r then 1 else 0)
    (hp : ∀ x y, s(x,y) ∈ M → x ∈ A.image l ∪ A.image r ∨ y ∈ A.image l ∪ A.image r)
    (hx : ∀ i ∉ Z, s(l i,r (σ i)) ∉ M) :
    Forest H (ExpCut.ends l (σ.toEmbedding.trans r) Z) (univ \ (W ∪ U)) := by
  obtain ⟨_,hb,hbm,hd,hflat⟩ := base_cut hcov hsep hu huniq hm hp hx
  simp only [union_assoc] at hc
  exact join_base hdis hD hf (ends_sub hu A) (ends_sub (perm_sides σ hu) Z) he hc hp
    hb hbm hd hflat

#print axioms forest_terminal
#print axioms join_base
#print axioms swap
end Erdos585.Weave
