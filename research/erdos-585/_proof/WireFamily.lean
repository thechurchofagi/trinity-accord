/- Apache-2.0. Pass from a finite indexed family of actual cycles to
   the list used by the switches lemma, and choose an initial setting. -/
import Lemma72

namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V I : Type} [DecidableEq V] {H : SimpleGraph V} {L : Cells V}

theorem Rings.setting (hr : Rings H L) : ∃ E, Setting L E := by
  have h := hr.built
  clear hr
  induction h with
  | nil => exact ⟨_,.nil⟩
  | add h hd _ ih =>
    obtain ⟨X,hX⟩ := ih
    exact ⟨_,.add h.first h.second h.edges h.separate hd hX⟩

theorem rings_of_family [Fintype I] {v : I → V}
    (q : ∀ i, H.Walk (v i) (v i)) (hq : ∀ i, (q i).IsCycle)
    (he : ∀ i, Even (q i).length) (hl : ∀ i, 4 ≤ (q i).length)
    (hd : (Set.univ : Set I).PairwiseDisjoint (fun i => (q i).support.toFinset)) :
    ∃ L, Rings H L ∧ L.length = Fintype.card I ∧
      sites L = univ.biUnion (fun i => (q i).support.toFinset) := by
  classical
  suffices h : ∀ S : Finset I, ∃ L, Rings H L ∧ L.length = #S ∧
      sites L = S.biUnion (fun i => (q i).support.toFinset) by
    simpa only [card_univ] using h univ
  intro S
  induction S using Finset.induction_on with
  | empty => exact ⟨[],.nil,by simp,by simp [sites]⟩
  | @insert i S hi ih =>
    obtain ⟨L,hL,hn,hU⟩ := ih
    have hdis : Disjoint (q i).support.toFinset (sites L) := by
      rw [hU]
      refine disjoint_left.mpr fun x hx hx' => ?_
      obtain ⟨j,hj,h⟩ := mem_biUnion.mp hx'
      have hij : i ≠ j := fun e => hi (e ▸ hj)
      exact disjoint_left.mp (hd (Set.mem_univ i) (Set.mem_univ j) hij) hx h
    refine ⟨_,.add (q i) (hq i) (he i) (hl i) hL hdis,?_,?_⟩
    · rw [List.length_cons,hn,card_insert_of_notMem hi]
    · rw [sites,hU,biUnion_insert]

#print axioms Rings.setting
#print axioms rings_of_family
end Erdos585.Wiring
