/- Apache-2.0. Matchings on specified sets, with no loops or isolated points. -/
import Router
import Lemma71Joint

namespace Erdos585.Wiring
open Router SimpleGraph Finset
variable {V : Type} [DecidableEq V]

structure Pairs (S : Finset V) (M : Ed V) : Prop where
  edge : ∀ {a b}, s(a,b) ∈ M → a ∈ S ∧ b ∈ S ∧ a ≠ b
  mate : ∀ a ∈ S, ∃! b, s(a,b) ∈ M

def MonoOn (S : Finset V) (p : V → Bool) : Prop := ∀ i ∈ S, ∀ j ∈ S, p i = p j

structure Gadget (S : Finset V) (P M E F : Ed V) (a b c d : V) : Prop where
  ports : [a,b,c,d].Nodup
  inside : ({a,b,c,d} : Finset V) ⊆ S
  pad : Pairs (S \ {a,b,c,d}) M
  first : Pairs S E
  second : Pairs S F
  edges : E ∪ F = P
  separate : Disjoint E F
  straight : ∀ p, Flat M p → Flat E p → p a = p b ∧ p c = p d
  cross : ∀ p, Flat M p → Flat F p → p a = p c ∧ p b = p d
  fill : ∀ p, Flat M p → (Flat E p ∨ Flat F p) → p a = p b → p a = p c → p a = p d →
    MonoOn S p

variable {S T : Finset V} {M N : Ed V} {a b : V}

lemma Pairs.one (h : a ≠ b) : Pairs {a,b} {s(a,b)} := by
  constructor
  · intro x y he
    rcases Sym2.eq_iff.mp (mem_singleton.mp he) with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · simp [h]
    · simp [h.symm]
  · intro x hx
    simp only [mem_insert,mem_singleton] at hx
    rcases hx with rfl|rfl
    · exact ⟨b,mem_singleton_self _,fun y hy => by
        rcases Sym2.eq_iff.mp (mem_singleton.mp hy) with he|he <;> grind⟩
    · exact ⟨a,by rw [Sym2.eq_swap];exact mem_singleton_self _,fun y hy => by
        rcases Sym2.eq_iff.mp (mem_singleton.mp hy) with he|he <;> grind⟩

lemma Pairs.union (hm : Pairs S M) (hn : Pairs T N) (hd : Disjoint S T) :
    Pairs (S ∪ T) (M ∪ N) := by
  constructor
  · intro x y h
    rcases mem_union.mp h with e|e
    · exact ⟨mem_union_left _ (hm.edge e).1,mem_union_left _ (hm.edge e).2.1,(hm.edge e).2.2⟩
    · exact ⟨mem_union_right _ (hn.edge e).1,mem_union_right _ (hn.edge e).2.1,(hn.edge e).2.2⟩
  · intro x hx
    rcases mem_union.mp hx with hs|ht
    · obtain ⟨y,h,hu⟩ := hm.mate x hs
      exact ⟨y,mem_union_left _ h,fun _ he => hu _
        ((mem_union.mp he).resolve_right fun e => disjoint_left.mp hd hs (hn.edge e).1)⟩
    · obtain ⟨y,h,hu⟩ := hn.mate x ht
      exact ⟨y,mem_union_right _ h,fun _ he => hu _
        ((mem_union.mp he).resolve_left fun e => disjoint_left.mp hd (hm.edge e).1 ht)⟩

omit [DecidableEq V] in
lemma Pairs.empty : Pairs (∅ : Finset V) ∅ := by constructor <;> simp

#print axioms Pairs.one
#print axioms Pairs.union
end Erdos585.Wiring
