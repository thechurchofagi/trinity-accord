/- Apache-2.0. A bipartite induced graph of average degree above four
   contains an even cycle of logarithmic size. -/
import Lemma72

namespace Erdos585.Wiring
open Bands Energy SimpleGraph Finset
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]

private theorem short_cycle_aux (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) {r : ℕ} (hn : Fintype.card V < 2^r)
    (hd : 4 * Fintype.card V < ∑ v, H.degree v) :
    ∃ v, ∃ q : H.Walk v v, q.IsCycle ∧ q.length ≤ 2*r+2 := by
  by_contra h
  have ho : OrientedBalls H r 1 := by
    refine ball_orientation H p (fun _v w => w) r 1 hb le_rfl ?_
      (short_block H p (fun _v w => w) r ?_)
    · intro v _ c
      have hle : #((H.neighborFinset v).filter (fun w => w = c)) ≤ 1 :=
        card_le_one_iff.mpr fun hx hy => (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm
      exact_mod_cast hle
    · intro v _ q hq hl
      exact (h ⟨v,q,hq,hl⟩).elim
  have hbd := small_sets H (by norm_num : (0:ℝ) < 1) (oriented_sparse H r 1 ho)
    univ (by rw [card_univ]; exact hn)
  have hcnt : #H.edgeFinset ≤ 2*Fintype.card V := by
    simp only [edgesOn,inside,mem_univ,and_self,filter_true,card_univ,mul_one] at hbd
    exact_mod_cast hbd
  rw [H.sum_degrees_eq_twice_card_edges] at hd
  omega

omit [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
private lemma ring_even (p : V → Prop) (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    {v : V} (q : H.Walk v v) : Even q.length := by
  have he : ∀ i j (w : H.Walk i j),
      (Even w.length → (p i ↔ p j)) ∧ (Odd w.length → (p i ↔ ¬p j)) := by
    intro i j w
    induction w with
    | nil => simp
    | @cons a b c ha w ih =>
      rw [Walk.length_cons,hb a b ha]
      constructor
      · intro h'
        rw [ih.2 (by obtain ⟨k,hk⟩ := h'; exact ⟨k-1,by omega⟩)]
        exact not_not
      · intro h'
        rw [ih.1 (by obtain ⟨k,hk⟩ := h'; exact ⟨k,by omega⟩)]
  by_contra h
  exact iff_not_self ((he v v q).2 (Nat.not_even_iff_odd.mp h))

omit [Fintype V] [DecidableRel H.Adj] in
private lemma ring_support {v : V} (q : H.Walk v v) (hq : q.IsCycle) :
    #q.support.toFinset ≤ q.length := by
  cases q with
  | nil => simp at hq
  | cons e w =>
    rw [Walk.support_cons,List.toFinset_cons,insert_eq_of_mem (List.mem_toFinset.mpr w.end_mem_support),
      Walk.length_cons,← w.length_support]
    exact List.toFinset_card_le _

theorem short_ring (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (A : Finset V) {r : ℕ}
    (hn : Fintype.card V < 2^r)
    (hd : 4 * #A < ∑ v ∈ A, #(H.neighborFinset v ∩ A)) :
    ∃ v, ∃ q : H.Walk v v, q.IsCycle ∧ Even q.length ∧ 4 ≤ q.length ∧
      q.support.toFinset ⊆ A ∧ #q.support.toFinset ≤ 2*r+2 := by
  let J := H.induce (↑A : Set V)
  have hj (v w : ↥A) : J.Adj v w → (p v.val ↔ ¬p w.val) := hb _ _
  have hn' : Fintype.card ↥A < 2^r := by
    rw [Fintype.card_coe]
    exact (card_le_univ _).trans_lt hn
  have hd' : 4 * Fintype.card ↥A < ∑ v, J.degree v := by
    rw [← sum_attach A,attach_eq_univ] at hd
    rw [Fintype.card_coe]
    simpa only [J, Link.pool_induced_degree] using! hd
  obtain ⟨v,q,hq,hl⟩ := short_cycle_aux (fun v : ↥A => p v.val) hj hn' hd'
  let e : J ↪g H := Embedding.induce (↑A : Set V)
  have hc : (q.map e.toHom).IsCycle := hq.map e.injective
  have he := ring_even p hb (q.map e.toHom)
  refine ⟨e.toHom v,q.map e.toHom,hc,he,?_,?_,?_⟩
  · obtain ⟨k,hk⟩ := he
    have h := hc.three_le_length
    omega
  · intro w hw
    rw [List.mem_toFinset,Walk.support_map,List.mem_map] at hw
    obtain ⟨z,_,rfl⟩ := hw
    exact z.property
  exact (ring_support _ hc).trans (by rw [Walk.length_map]; exact hl)

#print axioms short_ring
end Erdos585.Wiring
