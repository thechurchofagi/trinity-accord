/- Apache-2.0. A matching can be used directly or realized by
   vertex-disjoint paths. Explicit degree and cut transfer. -/
import WirePlan
import WireLift
import WireIndex
import WireCycle

namespace Erdos585.Wiring
open Router Finset
variable {V I : Type} [DecidableEq V] {S Z : Finset V} {M X : Ed V}

def countAt (E : Ed V) (v : V) := #(E.filter fun e => v ∈ e)

lemma countAt_union {E F : Ed V} (hd : Disjoint E F) (v : V) :
    countAt (E ∪ F) v = countAt E v + countAt F v := by
  unfold countAt
  rw [filter_union,card_union_of_disjoint (hd.mono (filter_subset _ _) (filter_subset _ _))]

lemma Pairs.count (hm : Pairs S M) (v : V) :
    countAt M v = if v ∈ S then 1 else 0 := by
  unfold countAt
  have hrep {e : Sym2 V} (he : v ∈ e) : ∃ w, e = s(v,w) := by
    induction e using Sym2.inductionOn with
    | _ a b =>
      rcases Sym2.mem_iff.mp he with rfl|rfl
      · exact ⟨b,rfl⟩
      · exact ⟨a,Sym2.eq_swap⟩
  split
  · rename_i hv
    obtain ⟨b,hb,hu⟩ := hm.mate v hv
    apply card_eq_one.mpr
    refine ⟨s(v,b),?_⟩
    ext e
    rw [mem_filter,mem_singleton]
    constructor
    · rintro ⟨he,hv'⟩
      obtain ⟨w,rfl⟩ := hrep hv'
      rw [hu w he]
    · rintro rfl
      exact ⟨hb,by simp⟩
  · rename_i hv
    apply card_eq_zero.mpr
    apply eq_empty_iff_forall_notMem.mpr
    intro e he
    obtain ⟨hem,hve⟩ := mem_filter.mp he
    obtain ⟨w,rfl⟩ := hrep hve
    exact hv (hm.edge hem).1

structure Cable (S : Finset V) (M : Ed V) (Z : Finset V) (X : Ed V) : Prop where
  sep : Disjoint Z S
  deg : ∀ v, countAt X v = (if v ∈ S then 1 else 0) + (if v ∈ Z then 2 else 0)
  flat : ∀ p, Flat X p → Flat M p ∧ (MonoOn S p → MonoOn (S ∪ Z) p)
  ends : ∀ {x y}, s(x,y) ∈ X → x ∈ S ∪ Z ∧ y ∈ S ∪ Z

def Internal (Z : Finset V) (X : Ed V) : Prop :=
  ∀ x y, s(x,y) ∈ X → x ∈ Z ∨ y ∈ Z

lemma Pairs.cable (hm : Pairs S M) : Cable S M ∅ M := by
  refine ⟨by simp,fun v => by simp [hm.count],fun p hp => ⟨hp,by simp⟩,?_⟩
  intro x y he
  simpa using And.intro (hm.edge he).1 (hm.edge he).2.1

variable [Fintype I] {H : SimpleGraph V}

def core {S : Finset V} (z : I × Bool ≃ ↥S)
    (P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val) :=
  univ.biUnion fun i => Link.interior (P i)

def tracks {S : Finset V} (z : I × Bool ≃ ↥S)
    (P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val) :=
  univ.biUnion fun i => (P i).edges.toFinset

def Index (M : Ed V) (z : I × Bool ≃ ↥S) :=
  ∀ a b, s(a,b) ∈ M ↔ ∃ i, s(a,b) = s((z (i,false)).val,(z (i,true)).val)

theorem lay [Fintype V] [DecidableRel H.Adj] (z : I × Bool ≃ ↥S) (hm : Index M z)
    (P : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val)
    (hp : ∀ i, (P i).IsPath ∧ Disjoint (Link.interior (P i)) S)
    (hd : (Set.univ : Set I).PairwiseDisjoint fun i => Link.interior (P i)) :
    tracks z P ⊆ H.edgeFinset ∧ Cable S M (core z P) (tracks z P) ∧
      ((∀ i, (Link.interior (P i)).Nonempty) → Internal (core z P) (tracks z P)) := by
  obtain ⟨he,hz,hcount,hflat,hend⟩ := wire_lift z hm P hp hd
  exact ⟨he,⟨hz,hcount,hflat,fun {x y} e => (hend x y e).1⟩,
    fun h x y e => (hend x y e).2 h⟩

#print axioms Pairs.count
#print axioms Pairs.cable
#print axioms lay
end Erdos585.Wiring
