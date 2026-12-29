/- Apache-2.0. Balance of the vertices occupied by an internal cable.
   The two edge counts are separate, so they may overlap. -/
import WireClose

namespace Erdos585.Wiring
open Router Finset
variable {V : Type} [DecidableEq V] [Fintype V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {S R Z : Finset V} {M X E : Ed V}

private lemma count_side (hE : E ⊆ H.edgeFinset) (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬ p j)) :
    (∑ v ∈ univ.filter p, countAt E v) = #E := by
  simp only [countAt,card_filter]
  rw [sum_comm]
  apply Eq.trans _ (show (∑ _i ∈ E, (1 : ℕ)) = #E by simp)
  apply sum_congr rfl
  intro e he
  rw [← card_filter]
  induction e using Sym2.inductionOn with
  | _ a b =>
    have ha := H.mem_edgeSet.mp (SimpleGraph.mem_edgeFinset.mp (hE he))
    have h := hb a b ha
    apply card_eq_one.mpr
    by_cases hp : p a
    · refine ⟨a,?_⟩
      ext v
      simp only [mem_filter,mem_univ,true_and,Sym2.mem_iff,mem_singleton]
      exact ⟨fun hh => hh.2.resolve_right (fun he => (h.mp hp) (he ▸ hh.1)),
        fun he => ⟨he.symm ▸ hp,.inl he⟩⟩
    · have hq : p b := by tauto
      refine ⟨b,?_⟩
      ext v
      simp only [mem_filter,mem_univ,true_and,Sym2.mem_iff,mem_singleton]
      exact ⟨fun hh => hh.2.resolve_left (fun he => hp (he ▸ hh.1)),
        fun he => ⟨he.symm ▸ hq,.inr he⟩⟩

private lemma cable_side (hr : Disjoint S R) (hc : Cable (S ∪ R) M Z X)
    (hX : X ⊆ H.edgeFinset) (he : Pairs R E) (hE : E ⊆ H.edgeFinset)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬ p j)) :
    #(S.filter p) + 2*#((R ∪ Z).filter p) = #X + #E := by
  have hsum (A : Finset V) : #(A.filter p) =
      ∑ v ∈ univ.filter p, if v ∈ A then 1 else 0 := by
    rw [← card_filter,filter_mem_eq_inter,inter_comm]
    congr 1
    ext v
    simp
  rw [hsum,hsum,← count_side hX p hb,← count_side hE p hb,mul_sum,
    ← sum_add_distrib,← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  rw [hc.deg,he.count]
  have hz := hc.sep
  simp only [disjoint_left,mem_union] at hr hz ⊢
  split_ifs <;> grind

theorem Cable.balance (hr : Disjoint S R) (hc : Cable (S ∪ R) M Z X)
    (hX : X ⊆ H.edgeFinset) (he : Pairs R E) (hE : E ⊆ H.edgeFinset)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬ p j))
    (hs : #(S.filter p) = #(S.filter fun i => ¬ p i)) :
    #((R ∪ Z).filter p) = #((R ∪ Z).filter fun i => ¬ p i) := by
  have h₁ := cable_side hr hc hX he hE p hb
  have h₂ := cable_side hr hc hX he hE (fun i => ¬ p i)
    (fun i j h => not_congr (hb i j h))
  omega

#print axioms Cable.balance
end Erdos585.Wiring
