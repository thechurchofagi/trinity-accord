/- Apache-2.0. The switches lemma for abstract exterior pairs and for
   exterior paths in the original graph. -/
import WireClose
namespace Erdos585.Wiring
open Router Finset
variable {V I : Type} [Fintype V] [DecidableEq V] [Fintype I] {H : SimpleGraph V}
    [DecidableRel H.Adj] {S Z : Finset V} {L : Cells V} {M X : Ed V}

/-- Abstract exterior edges are added only for the statement about
    arbitrary pairings. If they are paths, the cycle is in H itself. -/
def Closes (H : SimpleGraph V) (S : Finset V) (L : Cells V) (Z : Finset V) (X : Ed V) :=
  (∀ N, Pairs S N → ∃ E, Setting L E ∧
    OneCycle (H ⊔ Split.sub N) (S ∪ sites L ∪ Z) (X ∪ N ∪ E)) ∧
  ∀ {J : Type} [Fintype J] (w : J × Bool ≃ ↥S)
    (Q : ∀ i, H.Walk (w (i,false)).val (w (i,true)).val),
    (∀ i, (Q i).IsPath ∧ Disjoint (Link.interior (Q i)) (S ∪ sites L ∪ Z)) →
    (Set.univ : Set J).PairwiseDisjoint (fun i => Link.interior (Q i)) →
    ∃ E, Setting L E ∧
      OneCycle H (S ∪ sites L ∪ Z ∪ core w Q) (X ∪ tracks w Q ∪ E)

lemma Plan.closes (h : Plan S L M) (hs : S.Nonempty) (hr : Disjoint S (sites L))
    (hring : Rings H L) (hx : X ⊆ H.edgeFinset) (hf : Cable (S ∪ sites L) M Z X)
    (hi : Internal Z X) :
    Closes H S L Z X := by
  classical
  constructor
  · intro N hn
    obtain ⟨E,he,hc⟩ := h.close hs hr hf hi hn hn.cable (by simp)
    refine ⟨E,he,?_⟩
    have hsub : X ∪ N ∪ E ⊆ (H ⊔ Split.sub N).edgeFinset := by
      have hl : H.edgeFinset ⊆ (H ⊔ Split.sub N).edgeFinset := by
        intro e h₁
        induction e using Sym2.inductionOn with
        | _ x y =>
          rw [SimpleGraph.mem_edgeFinset,SimpleGraph.mem_edgeSet] at h₁ ⊢
          exact Or.inl h₁
      apply union_subset (union_subset (hx.trans hl) ?_) ((he.edges hring).trans hl)
      intro e h₁
      induction e using Sym2.inductionOn with
      | _ x y =>
        rw [SimpleGraph.mem_edgeFinset,SimpleGraph.mem_edgeSet]
        exact Or.inr ⟨h₁,(hn.edge h₁).2.2⟩
    have aux : ∀ (G : SimpleGraph V) [DecidableRel G.Adj],
        (∀ e ∈ X ∪ N ∪ E, e ∈ G.edgeSet) → OneCycle G (S ∪ sites L ∪ Z) (X ∪ N ∪ E) := by
      intro G _ hG
      simpa only [union_empty] using hc G (fun e he' => SimpleGraph.mem_edgeFinset.mpr (hG e he'))
    exact aux _ fun e he' => SimpleGraph.mem_edgeFinset.mp (hsub he')
  · intro J _ w Q hp hd
    obtain ⟨N,hn,hidx⟩ := index_pairs w
    obtain ⟨hq,ho,_⟩ := lay w hidx Q (fun i => ⟨(hp i).1,
      (hp i).2.mono_right (subset_union_left.trans subset_union_left)⟩) hd
    have hw : Disjoint (core w Q) (S ∪ sites L ∪ Z) := by
      refine disjoint_left.mpr fun _ hv hv' => ?_
      obtain ⟨i,_,hi'⟩ := mem_biUnion.mp hv
      exact disjoint_left.mp (hp i).2 hi' hv'
    obtain ⟨E,he,hc⟩ := h.close hs hr hf hi hn ho hw
    exact ⟨E,he,hc H (union_subset (union_subset hx hq) (he.edges hring))⟩

theorem Plan.replace (h : Plan S L M) (hs : S.Nonempty) (hr : Disjoint S (sites L))
    (hring : Rings H L) (z : I × Bool ≃ ↥(S ∪ sites L)) (hm : Index M z)
    (P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val)
    (hp : ∀ i, (P i).IsPath ∧ Disjoint (Link.interior (P i)) (S ∪ sites L) ∧
      (Link.interior (P i)).Nonempty)
    (hd : (Set.univ : Set I).PairwiseDisjoint fun i => Link.interior (P i)) :
    Closes H S L (core z P) (tracks z P) := by
  obtain ⟨hx,hf,hi⟩ := lay z hm P (fun i => ⟨(hp i).1,(hp i).2.1⟩) hd
  exact h.closes hs hr hring hx hf (hi fun i => (hp i).2.2)

theorem lemma72 (hr : Rings H L) (hn : #S = 2*(L.length+1))
    (hd : Disjoint S (sites L)) :
    ∃ (M : Ed V) (z : ↥M × Bool ≃ ↥(S ∪ sites L)), Pairs (S ∪ sites L) M ∧
      Index M z ∧ ∀ P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val,
      (∀ i, (P i).IsPath ∧ Disjoint (Link.interior (P i)) (S ∪ sites L) ∧
        (Link.interior (P i)).Nonempty) →
      (Set.univ : Set ↥M).PairwiseDisjoint (fun i => Link.interior (P i)) →
      Closes H S L (core z P) (tracks z P) := by
  obtain ⟨M,hM⟩ := fixed_pairs hr hn hd
  obtain ⟨z,hz⟩ := hM.1.index
  exact ⟨M,z,hM.1,hz,hM.replace (card_pos.mp (by omega)) hd hr z hz⟩

#print axioms Plan.closes
#print axioms Plan.replace
#print axioms lemma72
end Erdos585.Wiring
