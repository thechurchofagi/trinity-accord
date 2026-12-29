/-
Copyright 2026. Licensed under the Apache License, Version 2.0.
The definitions HasTwoEdgeDisjointCyclesSameVertexSet and maxEdges are
adapted verbatim from FormalConjectures/ErdosProblems/585.lean by
The Formal Conjectures Authors (2026, Apache-2.0). The following finite
counting construction and its proofs are independent of the conjecture stubs.
-/
import Mathlib.Combinatorics.SimpleGraph.Hamiltonian
import Mathlib.Combinatorics.SimpleGraph.Extremal.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Order.Lattice.Nat
import Mathlib.Algebra.BigOperators.GroupWithZero.Finset

open Finset SimpleGraph

namespace Erdos585

def HasTwoEdgeDisjointCyclesSameVertexSet {V : Type*} (G : SimpleGraph V) : Prop :=
  ∃ (u v : V) (p : G.Walk u u) (q : G.Walk v v), p.IsCycle ∧ q.IsCycle ∧
    {w | w ∈ p.support} = {w | w ∈ q.support} ∧ List.Disjoint p.edges q.edges

noncomputable def maxEdges (n : ℕ) : ℕ :=
  sSup {m | ∃ G : SimpleGraph (Fin n), ¬ HasTwoEdgeDisjointCyclesSameVertexSet G ∧
    G.edgeSet.ncard = m}

abbrev Vertex (n : ℕ) := Fin n
abbrev Edge (n : ℕ) := Sym2 (Fin n)
variable {n : ℕ}

/-- Injective words of length at most k, generated without repeated entries. -/
def words (n : ℕ) : ℕ → Finset (List (Fin n))
  | 0 => {[]}
  | k+1 => insert [] (((univ ×ˢ words n k).filter (fun z => z.1 ∉ z.2)).image
    (fun z => z.1 :: z.2))

lemma mem_words (k : ℕ) (l : List (Fin n)) :
    l ∈ words n k ↔ l.Nodup ∧ l.length ≤ k := by
  induction k generalizing l with
  | zero => simp [words]; grind
  | succ k ih =>
    cases l with
    | nil => simp [words]
    | cons a t =>
      simp [words, Finset.mem_image, ih, List.nodup_cons]
      grind

/-- The word stores the start vertex and the tail, including the final return. -/
def circuits (n : ℕ) : Finset (List (Fin n)) :=
  (((univ ×ˢ words n n).image (fun z => z.1 :: z.2))).filter (fun l =>
    4 ≤ l.length ∧ l.head? = l.getLast? ∧ l.IsChain (· ≠ ·))

def rim (l : List (Fin n)) : Finset (Edge n) :=
  (List.zipWith (fun a b => s(a,b)) l l.tail).toFinset

lemma rim_support {G : SimpleGraph (Fin n)} {u v : Fin n} (p : G.Walk u v) :
    rim p.support = p.edges.toFinset := by
  rw [rim, ← Walk.edges_eq_zipWith_support]

lemma mem_circuits {l : List (Fin n)} :
    l ∈ circuits n ↔ ∃ (v : Fin n) (p : (⊤ : SimpleGraph (Fin n)).Walk v v),
      p.IsCycle ∧ p.support = l := by
  constructor
  · intro hl
    obtain ⟨hl, hlen, hends, hchain⟩ := mem_filter.mp hl
    obtain ⟨⟨a, t⟩, hpair, rfl⟩ := mem_image.mp hl
    have ht := ((mem_words _ _).mp (mem_product.mp hpair).2).1
    change t.Nodup at ht
    have hne : a :: t ≠ [] := List.cons_ne_nil _ _
    have hh : (a :: t).IsChain (⊤ : SimpleGraph (Fin n)).Adj := hchain
    rw [List.head?_eq_some_head hne, List.getLast?_eq_some_getLast hne] at hends
    let w := Walk.ofSupport (a :: t) hne hh
    let p := w.copy rfl (Option.some.inj hends).symm
    have hp : p.support = a :: t := by
      rw [Walk.support_copy, Walk.support_ofSupport]
    have hlen' : 3 ≤ p.length := by rw [← hp, Walk.length_support] at hlen; omega
    refine ⟨_, p, Walk.isCycle_iff_isPath_tail_and_le_length.mpr ⟨?_, hlen'⟩, hp⟩
    have hh' : ¬p.Nil := by intro h; rw [h.eq_nil] at hlen'; simp at hlen'
    rw [Walk.isPath_def, p.support_tail_of_not_nil hh', hp]
    exact ht
  · rintro ⟨v,p,hp,rfl⟩
    refine mem_filter.mpr ⟨?_,?_,?_,p.isChain_adj_support⟩
    · refine mem_image.mpr ⟨(p.support.head p.support_ne_nil,p.support.tail),
        mem_product.mpr ⟨mem_univ _, (mem_words _ _).mpr ⟨hp.support_nodup, ?_⟩⟩,
        List.cons_head_tail p.support_ne_nil⟩
      simpa using hp.support_nodup.length_le_card
    · rw [Walk.length_support]; have := hp.three_le_length; omega
    · rw [List.head?_eq_some_head p.support_ne_nil, List.getLast?_eq_some_getLast p.support_ne_nil,
        p.head_support, p.getLast_support]

def twins (n : ℕ) : Finset (Finset (Edge n)) :=
  (((circuits n ×ˢ circuits n).filter (fun z =>
    z.1.toFinset = z.2.toFinset ∧ Disjoint (rim z.1) (rim z.2))).image
    (fun z => rim z.1 ∪ rim z.2))

def allEdges (n : ℕ) : Finset (Edge n) := (⊤ : SimpleGraph (Fin n)).edgeFinset

lemma size_all (n : ℕ) : (allEdges n).card = n.choose 2 := by
  rw [allEdges, card_edgeFinset_top_eq_card_choose_two, Fintype.card_fin]

lemma twins_iff (G : SimpleGraph (Fin n)) :
    HasTwoEdgeDisjointCyclesSameVertexSet G ↔
      ∃ M ∈ twins n, ∀ e ∈ M, e ∈ G.edgeSet := by
  constructor
  · rintro ⟨u,v,p,q,hp,hq,hs,hd⟩
    have lifted : ∀ {a : Fin n} (w : G.Walk a a), w.IsCycle → w.support ∈ circuits n := by
      intro a w hw
      exact mem_circuits.mpr ⟨a, w.mapLe le_top, (Walk.isCycle_mapLe _).mpr hw,
        w.support_mapLe_eq_support _⟩
    refine ⟨rim p.support ∪ rim q.support, mem_image.mpr
      ⟨(p.support,q.support), mem_filter.mpr ⟨mem_product.mpr
        ⟨lifted p hp,lifted q hq⟩, ?_, ?_⟩, rfl⟩, ?_⟩
    · ext x
      simpa using Set.ext_iff.mp hs x
    · rw [rim_support, rim_support]
      exact List.disjoint_toFinset_iff_disjoint.mpr hd
    · rw [rim_support, rim_support]
      intro e he
      rcases mem_union.mp he with h | h
      · exact p.edges_subset_edgeSet (List.mem_toFinset.mp h)
      · exact q.edges_subset_edgeSet (List.mem_toFinset.mp h)
  · rintro ⟨M,hM,hE⟩
    obtain ⟨⟨l,r⟩, hmem, rfl⟩ := mem_image.mp hM
    obtain ⟨hh, hs, hd⟩ := mem_filter.mp hmem
    obtain ⟨hl, hr⟩ := mem_product.mp hh
    obtain ⟨u,p,hp,rfl⟩ := mem_circuits.mp hl
    obtain ⟨v,q,hq,rfl⟩ := mem_circuits.mp hr
    change ∀ e ∈ rim p.support ∪ rim q.support, e ∈ G.edgeSet at hE
    change Disjoint (rim p.support) (rim q.support) at hd
    rw [rim_support, rim_support] at hd hE
    have he₁ : ∀ e ∈ p.edges, e ∈ G.edgeSet :=
      fun e h => hE e (mem_union.mpr (.inl (List.mem_toFinset.mpr h)))
    have he₂ : ∀ e ∈ q.edges, e ∈ G.edgeSet :=
      fun e h => hE e (mem_union.mpr (.inr (List.mem_toFinset.mpr h)))
    refine ⟨u,v,p.transfer G he₁,q.transfer G he₂,
      (Walk.isCycle_transfer _).mpr hp,(Walk.isCycle_transfer _).mpr hq, ?_, ?_⟩
    · rw [Walk.support_transfer, Walk.support_transfer]
      ext x
      simpa using Finset.ext_iff.mp hs x
    · rw [Walk.edges_transfer, Walk.edges_transfer]
      exact List.disjoint_toFinset_iff_disjoint.mp hd

section Counting

variable {α : Type} [DecidableEq α]

/-- A signed binomial expression on the unions of the forbidden masks. -/
def extensions (E A : Finset α) (m : ℕ) : ℕ :=
  if A ⊆ E ∧ A.card ≤ m then (E.card - A.card).choose (m - A.card) else 0

def coeff (E : Finset α) (B : Finset (Finset α)) (m : ℕ) : ℤ :=
  ∑ J ∈ B.powerset, (-1 : ℤ) ^ J.card * (extensions E (J.biUnion id) m : ℤ)

lemma extensions_eq (E A : Finset α) (m : ℕ) :
    extensions E A m = #((E.powersetCard m).filter (A ⊆ ·)) := by
  unfold extensions
  split
  · next h => exact (card_filter_powersetCard_subset A E m h.1 h.2).symm
  · next h =>
      symm
      apply card_eq_zero.mpr
      apply eq_empty_iff_forall_notMem.mpr
      intro S hS
      obtain ⟨h₁,h₂⟩ := mem_filter.mp hS
      obtain ⟨h₃,h₄⟩ := mem_powersetCard.mp h₁
      exact h ⟨h₂.trans h₃, h₄ ▸ card_le_card h₂⟩

lemma sieve (B : Finset (Finset α)) (S : Finset α) :
    (∑ J ∈ B.powerset, (-1 : ℤ) ^ J.card *
      (if J.biUnion id ⊆ S then 1 else 0)) =
      if ∀ A ∈ B, ¬ A ⊆ S then 1 else 0 := by
  have eq : ∀ A : Finset α, (1 : ℤ) - (if A ⊆ S then 1 else 0) =
      (if ¬ A ⊆ S then 1 else 0) := by
    intro A
    by_cases h : A ⊆ S <;> simp [h]
  have aux := Finset.prod_sub (fun _ => (1 : ℤ)) (fun A => if A ⊆ S then 1 else 0) B
  simp only [eq, prod_boole, prod_const_one, mul_one] at aux
  simpa only [biUnion_subset_iff_forall_subset, id_eq] using aux.symm

theorem count_formula (E : Finset α) (B : Finset (Finset α)) (m : ℕ) :
    coeff E B m = ↑(#((E.powersetCard m).filter (fun S => ∀ A ∈ B, ¬ A ⊆ S))) := by
  unfold coeff
  simp_rw [extensions_eq, ← Finset.sum_boole, Finset.mul_sum]
  rw [Finset.sum_comm]
  exact sum_congr rfl (fun _ _ => sieve _ _)

end Counting

/-- The signed binomial expression computed solely from cycle words. -/
def layer (n m : ℕ) : ℤ := coeff (allEdges n) (twins n) m

/-- The sum of the signs of the positive layers, with the zero layer omitted. -/
def value (n : ℕ) : ℕ :=
  ∑ i ∈ range (n.choose 2), if 0 < layer n (i+1) then 1 else 0

def Realized (n m : ℕ) : Prop :=
  ∃ G : SimpleGraph (Fin n), ¬ HasTwoEdgeDisjointCyclesSameVertexSet G ∧ G.edgeSet.ncard = m

lemma as_sets {m : ℕ} : Realized n m ↔ ∃ S : Finset (Edge n),
    S ⊆ allEdges n ∧ S.card = m ∧ ∀ A ∈ twins n, ¬ A ⊆ S := by
  classical
  constructor
  · rintro ⟨G,hG,rfl⟩
    let S := G.edgeSet.toFinset
    have hS : (↑S : Set (Edge n)) = G.edgeSet := Set.coe_toFinset _
    refine ⟨S, ?_, ?_, ?_⟩
    · intro e he
      exact mem_edgeFinset.mpr (edgeSet_mono (show G ≤ ⊤ from le_top) (Set.mem_toFinset.mp he))
    · rw [← hS, Set.ncard_coe_finset]
    · intro A hA ha
      exact hG ((twins_iff G).mpr ⟨A,hA,fun _ h => Set.mem_toFinset.mp (ha h)⟩)
  · rintro ⟨S,hS,rfl,hA⟩
    let G := fromEdgeSet (↑S : Set (Edge n))
    have hG : G.edgeSet = ↑S := by
      rw [edgeSet_fromEdgeSet]
      ext e
      exact ⟨fun h => h.1, fun h => ⟨h, (⊤ : SimpleGraph (Fin n)).not_isDiag_of_mem_edgeSet
        (mem_edgeFinset.mp (hS h))⟩⟩
    refine ⟨G,?_,by rw [hG, Set.ncard_coe_finset]⟩
    intro h
    obtain ⟨A,ha,hh⟩ := (twins_iff _).mp h
    rw [hG] at hh
    exact hA A ha hh

lemma layer_pos {m : ℕ} : 0 < layer n m ↔ Realized n m := by
  rw [layer, count_formula, Int.natCast_pos, Finset.card_pos, as_sets]
  simp only [Finset.Nonempty, mem_filter, mem_powersetCard, and_assoc]

lemma le_total {m : ℕ} (h : Realized n m) : m ≤ n.choose 2 := by
  obtain ⟨S,hS,rfl,_⟩ := as_sets.mp h
  rw [← size_all]
  exact card_le_card hS

lemma smaller {m k : ℕ} (h : Realized n m) (hk : k ≤ m) : Realized n k := by
  obtain ⟨S,hS,rfl,hB⟩ := as_sets.mp h
  obtain ⟨T,hT,ht⟩ := exists_subset_card_eq hk
  exact as_sets.mpr ⟨T,hT.trans hS,ht,fun A ha ht' => hB A ha (ht'.trans hT)⟩

lemma bounded (n : ℕ) : BddAbove {m | Realized n m} :=
  ⟨n.choose 2, fun _ h => le_total h⟩

lemma nonempty (n : ℕ) : {m | Realized n m}.Nonempty := by
  refine ⟨_, ⊥, ?_, rfl⟩
  rintro ⟨u, v, p, _, hp, _⟩
  have hn' := hp.isTrail.length_le_ncard_edgeSet
  simp at hn'
  exact hp.not_nil hn'

lemma attainable (n : ℕ) : Realized n (maxEdges n) :=
  Nat.sSup_mem (nonempty n) (bounded n)

theorem layer_test (n m : ℕ) : 0 < layer n m ↔ m ≤ maxEdges n := by
  rw [layer_pos]
  exact ⟨fun h => le_csSup (bounded n) h, smaller (attainable n)⟩

/-- Exact inclusion-exclusion identity. This makes no asymptotic claim. -/
theorem exact_value (n : ℕ) : maxEdges n = value n := by
  have hbound := le_total (attainable n)
  have he : ((range (n.choose 2)).filter (fun i => 0 < layer n (i+1))) =
      range (maxEdges n) := by
    ext i
    rw [mem_filter, mem_range, layer_test, mem_range]
    omega
  rw [value, Finset.sum_boole, he, Finset.card_range, Nat.cast_id]
#print axioms exact_value
#print axioms layer_test
end Erdos585
