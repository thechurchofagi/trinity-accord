/- Apache-2.0. Paths whose vertex sets are unions of matched pairs.
   No alternation condition on the actual edges of these paths is needed. -/
import Holes
namespace Erdos585.Posa
open Finset SimpleGraph Common Energy Router
variable {V : Type*} {G : SimpleGraph V} {u v w : V} {p : G.Walk u v}

structure Mate (G : SimpleGraph V) where
  m : V → V
  inv : ∀ x, m (m x) = x
  edge : ∀ x, G.Adj x (m x)

/-- We compare only to other odd paths using whole pairs of a fixed matching. -/
structure MaxPairs (M : Mate G) (p : G.Walk u v) : Prop where
  path : p.IsPath
  odd : Odd p.length
  pairs : ∀ i ∈ p.support, M.m i ∈ p.support
  bound : ∀ i j (r : G.Walk i j), r.IsPath → Odd r.length →
    (∀ x ∈ r.support, M.m x ∈ r.support) → r.length ≤ p.length

variable {M : Mate G}

theorem Mate.exists_max [Fintype V] [Nonempty V] (M : Mate G) :
    ∃ u v, ∃ p : G.Walk u v, MaxPairs M p := by
  classical
  let s := {n | ∃ (u v : V) (p : G.Walk u v), p.IsPath ∧ Odd p.length ∧
      (∀ i ∈ p.support, M.m i ∈ p.support) ∧ p.length = n}
  have hs : s.Finite := Set.Finite.subset (Set.finite_le_nat (Fintype.card V))
    fun n ⟨_, _, _, hp, _, _, hn⟩ ↦ hn ▸ hp.length_lt.le
  obtain ⟨x⟩ := ‹Nonempty V›
  have hu : 1 ∈ s := by
    refine ⟨x,M.m x,.cons (M.edge x) .nil,?_,?_,?_,rfl⟩
    · exact (Walk.cons_isPath_iff ..).mpr ⟨by simp,by simp [(M.edge x).ne]⟩
    · exact odd_one
    · intro i hi
      simp only [Walk.support_cons,Walk.support_nil,List.mem_cons,List.not_mem_nil,or_false] at hi ⊢
      rcases hi with rfl | rfl
      · exact .inr rfl
      · exact .inl (M.inv x)
  obtain ⟨n,⟨u,v,p,hp,ho,hh,hx⟩,hn⟩ := hs.exists_maximal ⟨1,hu⟩
  refine ⟨u,v,p,hp,ho,hh,?_⟩
  intro i j r hr hodd hm
  have := hn ⟨i,j,r,hr,hodd,hm,rfl⟩
  omega

lemma MaxPairs.reverse (h : MaxPairs M p) : MaxPairs M p.reverse := by
  refine ⟨h.path.reverse,by simpa using h.odd,?_,?_⟩
  · simpa only [Walk.support_reverse,List.mem_reverse] using h.pairs
  · simpa only [Walk.length_reverse] using h.bound

lemma MaxPairs.transfer {a b : V} {q : G.Walk a b} (h : MaxPairs M p)
    (hq : q.IsPath) (hl : q.length = p.length) (hs : ∀ i, i ∈ q.support ↔ i ∈ p.support) :
    MaxPairs M q :=
  ⟨hq,hl.symm ▸ h.odd,fun i hi => (hs _).mpr (h.pairs i ((hs _).mp hi)),
    fun i j r hr ho hm => (h.bound i j r hr ho hm).trans_eq hl.symm⟩

lemma MaxPairs.turn {q : G.Walk u w} (h : MaxPairs M p) (ht : Turn p q) :
    MaxPairs M q := h.transfer ht.path ht.len ht.same

lemma MaxPairs.neighbor_mem (h : MaxPairs M p) (ha : G.Adj v w) : w ∈ p.support := by
  by_contra hw
  have hm : M.m w ∉ (p.concat ha).support := by
    simp only [Walk.support_concat,List.mem_append,List.mem_singleton]
    exact not_or.mpr ⟨fun he => hw ((M.inv w) ▸ h.pairs _ he),(M.edge w).ne.symm⟩
  have hb := h.bound _ _ _ ((h.path.concat hw ha).concat hm (M.edge w))
  rw [Walk.length_concat,Walk.length_concat] at hb
  have ho : Odd (p.length+1+1) := by
    obtain ⟨i,hi⟩ := h.odd
    exact ⟨i+1,by omega⟩
  suffices hlt : p.length+1+1 ≤ p.length by omega
  apply hb ho
  intro i hi
  simp only [Walk.support_concat,List.mem_append,List.mem_singleton] at hi ⊢
  rcases hi with (hi|rfl)|rfl
  · exact .inl (.inl (h.pairs i hi))
  · exact .inr rfl
  · exact .inl (.inr (M.inv w))

lemma MaxPairs.other_side {r : V → Prop} (h : MaxPairs M p)
    (hb : ∀ i j, G.Adj i j → (r i ↔ ¬r j)) : r u ↔ ¬r v := by
  suffices he : ∀ i j (q : G.Walk i j),
      (Even q.length → (r i ↔ r j)) ∧ (Odd q.length → (r i ↔ ¬r j)) from
    (he u v p).2 h.odd
  intro i j q
  induction q with
  | nil => simp
  | @cons a b c ha q ih =>
    rw [Walk.length_cons,hb a b ha]
    constructor
    · intro h'
      rw [ih.2 (by obtain ⟨k,hk⟩ := h'; exact ⟨k-1,by omega⟩)]
      exact not_not
    · intro h'
      rw [ih.1 (by obtain ⟨k,hk⟩ := h'; exact ⟨k,by omega⟩)]

lemma MaxPairs.close [Fintype V] [DecidableEq V] (h : MaxPairs M p) (hc : G.Connected) (hl : 2 ≤ p.length)
    (ha : G.Adj u v) : G.IsHamiltonian := by
  classical
  let c := p.cons ha.symm
  have hlen : c.length = p.length + 1 := Walk.length_cons _ _
  have hcy : c.IsCycle := by
    apply Walk.isCycle_iff_isPath_tail_and_le_length.mpr
    refine ⟨?_,by omega⟩
    simpa [c,Walk.tail_cons] using h.path
  have he (a b : V) (hadj : G.Adj a b) (hm : a ∈ c.support) : b ∈ c.support := by
    have hr := hcy.rotate hm
    have hs (z : V) : z ∈ (c.rotate a hm).tail.support ↔ z ∈ p.support := by
      rw [Walk.support_tail_of_not_nil _ hr.not_nil, (c.support_rotate a hm).mem_iff]
      rfl
    have hx := h.transfer hr.isPath_tail
      (by rw [Walk.length_tail, Walk.length_rotate,hlen];omega) hs
    have hy := (hs b).mp (hx.neighbor_mem hadj)
    exact List.mem_cons.mpr (.inr hy)
  apply Walk.IsHamiltonianCycle.isHamiltonian (p:=c)
  refine Walk.isHamiltonianCycle_iff_isCycle_and_forall_mem_support.mpr ⟨hcy,fun a => ?_⟩
  suffices h' : ∀ i j, G.Reachable i j → i ∈ c.support → j ∈ c.support from
    h' v a (hc v a) c.start_mem_support
  rintro i j ⟨s⟩
  induction s with
  | nil => exact id
  | cons hadj _ ih => exact fun hi => ih (he _ _ hadj hi)

#print axioms Mate.exists_max
#print axioms MaxPairs.close
end Erdos585.Posa
