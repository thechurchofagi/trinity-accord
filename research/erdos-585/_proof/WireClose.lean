/- Apache-2.0. Lifting a connected alternating matching to a single
   cycle with exactly the required edges, even on a proper subset. -/
import WireCable
namespace Erdos585.Wiring
open Router Finset
variable {V : Type} [DecidableEq V] {L : Cells V} {S R Z W : Finset V}
    {M X N Y E : Ed V}

omit [DecidableEq V] in
private lemma apart {A B : Ed V} (h : ∀ x y, s(x,y) ∈ A → s(x,y) ∉ B) :
    Disjoint A B := by
  apply disjoint_left.mpr
  intro e
  induction e using Sym2.inductionOn with
  | _ x y => exact h x y

lemma degree_sum (hr : Disjoint S R) (hf : Cable (S ∪ R) M Z X)
    (hi : Internal Z X) (ho : Cable S N W Y) (hw : Disjoint W (S ∪ R ∪ Z))
    (he : Pairs R E) (v : V) :
    countAt (X ∪ Y ∪ E) v = if v ∈ S ∪ R ∪ Z ∪ W then 2 else 0 := by
  have hz := hf.sep
  have hxy : Disjoint X Y := by
    apply apart
    intro x y hx hy
    have hdis : Disjoint Z (S ∪ W) := disjoint_union_right.mpr
      ⟨hz.mono_right subset_union_left,(hw.mono_right subset_union_right).symm⟩
    rcases hi _ _ hx with h|h
    · exact disjoint_left.mp hdis h (ho.ends hy).1
    · exact disjoint_left.mp hdis h (ho.ends hy).2
  have hxe : Disjoint X E := by
    apply apart
    intro x y hx he'
    rcases hi _ _ hx with h|h
    · exact disjoint_left.mp hz h (mem_union_right _ (he.edge he').1)
    · exact disjoint_left.mp hz h (mem_union_right _ (he.edge he').2.1)
  have hye : Disjoint Y E := by
    apply apart
    intro x y hy he'
    rcases mem_union.mp (ho.ends hy).1 with h|h
    · exact disjoint_left.mp hr h (he.edge he').1
    · exact disjoint_left.mp hw h (mem_union_left _ (mem_union_right _ (he.edge he').1))
  rw [countAt_union (disjoint_union_left.mpr ⟨hxe,hye⟩),countAt_union hxy,hf.deg,ho.deg,he.count]
  simp only [disjoint_left,mem_union] at hr hw hz ⊢
  split_ifs <;> grind

variable [Fintype V] {H : SimpleGraph V} [DecidableRel H.Adj]

def OneCycle (H : SimpleGraph V) (S : Finset V) (E : Ed V) : Prop :=
  ∃ v, ∃ q : H.Walk v v, q.IsCycle ∧ q.support.toFinset = S ∧ q.edges.toFinset = E

theorem Plan.close (h : Plan S L M) (hs : S.Nonempty) (hr : Disjoint S (sites L))
    (hf : Cable (S ∪ sites L) M Z X) (hi : Internal Z X)
    (hn : Pairs S N) (ho : Cable S N W Y) (hw : Disjoint W (S ∪ sites L ∪ Z)) :
    ∃ E, Setting L E ∧ ∀ (H : SimpleGraph V) [DecidableRel H.Adj],
      X ∪ Y ∪ E ⊆ H.edgeFinset →
      OneCycle H (S ∪ sites L ∪ Z ∪ W) (X ∪ Y ∪ E) := by
  obtain ⟨E,he,hc⟩ := h.2 N hn
  refine ⟨E,he,?_⟩
  intro H _ hG
  obtain ⟨t,ht⟩ := hs
  refine single_cycle H ⟨t,by simp [ht]⟩ hG (degree_sum hr hf hi ho hw he.pairs) ?_
  intro p hp
  obtain ⟨hxy,hE⟩ := flat_union.mp hp
  obtain ⟨hx,hy⟩ := flat_union.mp hxy
  obtain ⟨hm,hf'⟩ := hf.flat p hx
  obtain ⟨hn',ho'⟩ := ho.flat p hy
  have hmono := hc p hm hn' hE
  have hglue := (hf' hmono).glue (ho' (hmono.sub subset_union_left))
    (i:=t) (by simp [ht]) (by simp [ht])
  apply hglue.sub
  exact union_subset subset_union_left (subset_union_right.trans subset_union_right)

omit [DecidableRel H.Adj] in
theorem OneCycle.hamilton (h : OneCycle H S E) (hs : S = univ) : H.IsHamiltonian := by
  obtain ⟨v,q,hq,hv,_⟩ := h
  apply SimpleGraph.Walk.IsHamiltonianCycle.isHamiltonian (p:=q)
  apply SimpleGraph.Walk.isHamiltonianCycle_iff_isCycle_and_forall_mem_support.mpr
  exact ⟨hq,fun i => List.mem_toFinset.mp (by rw [hv,hs];exact mem_univ i)⟩

#print axioms degree_sum
#print axioms Plan.close
#print axioms OneCycle.hamilton
end Erdos585.Wiring
