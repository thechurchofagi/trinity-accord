/- Apache-2.0. Both sides have the same number of missing incidences
   in a spanning linear forest, so its endpoints have a cross-pairing. -/
import Lemma81

namespace Erdos585.Separate
open Wiring Router Finset
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {D W : Finset V} {E : Ed V}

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

private lemma missing_side (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬ p j)) (hd : D ⊆ W)
    (he : E ⊆ H.edgeFinset)
    (hc : ∀ v, countAt E v = if v ∈ D then 1 else if v ∈ univ \ W then 0 else 2) :
    #(D.filter p) + #E = 2*#(W.filter p) := by
  have hsum (A : Finset V) : #(A.filter p) =
      ∑ v ∈ univ.filter p, if v ∈ A then 1 else 0 := by
    rw [← card_filter,filter_mem_eq_inter,inter_comm]
    congr 1
    ext v
    simp
  rw [hsum,hsum,← count_side he p hb,← sum_add_distrib,mul_sum]
  apply sum_congr rfl
  intro v _
  by_cases hv : v ∈ D
  · simp [hc,hv,hd hv]
  by_cases hw : v ∈ W <;> simp [hc,hv,hw]

theorem ends_level (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬ p j)) (hw : Level W p) (hd : D ⊆ W)
    (hf : Forest H D (univ \ W)) : Level D p := by
  obtain ⟨E,he,hc,_⟩ := hf
  have h₁ := missing_side p hb hd he hc
  have h₂ := missing_side (fun i => ¬ p i) (fun i j h => not_congr (hb i j h)) hd he hc
  unfold Level at hw ⊢
  omega

omit [Fintype V] [DecidableEq V] in
theorem pair_sides (p : V → Prop) [DecidablePred p] (he : Level D p) :
    ∃ (J : Type) (_ : Fintype J) (l r : J ↪ V), (∀ i, ¬p (l i) ∧ p (r i)) ∧
      ∀ v, v ∈ D ↔ (∃ i, l i = v) ∨ ∃ i, r i = v := by
  let A := D.filter fun i => ¬ p i
  let B := D.filter p
  have hc : Fintype.card ↥A = Fintype.card ↥B := by
    rw [Fintype.card_coe,Fintype.card_coe]
    exact he.symm
  let e : ↥A ≃ ↥B := Fintype.equivOfCardEq hc
  let l : ↥A ↪ V := Function.Embedding.subtype (· ∈ A)
  let r : ↥A ↪ V := e.toEmbedding.trans (Function.Embedding.subtype (· ∈ B))
  refine ⟨↥A,inferInstance,l,r,fun i => ⟨(mem_filter.mp i.property).2,
    (mem_filter.mp (e i).property).2⟩,?_⟩
  intro v
  constructor
  · intro h
    by_cases hv : p v
    · obtain ⟨i,hi⟩ := e.surjective ⟨v,mem_filter.mpr ⟨h,hv⟩⟩
      exact .inr ⟨i,congrArg Subtype.val hi⟩
    exact .inl ⟨⟨v,mem_filter.mpr ⟨h,hv⟩⟩,rfl⟩
  · rintro (⟨i,rfl⟩|⟨i,rfl⟩)
    · exact (mem_filter.mp i.property).1
    exact (mem_filter.mp (e i).property).1

#print axioms ends_level
#print axioms pair_sides
end Erdos585.Separate
