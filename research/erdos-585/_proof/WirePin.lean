/- Apache-2.0. Insert three external wires and keep port b as a
   terminal in the smaller instance. -/
import WireList
namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V : Type} [DecidableEq V] {T A : Finset V} {L : Cells V}
    {D M E F X : Ed V} {t x y a b c d : V}

def pin (t x y a c d : V) : Ed V := {s(t,a)} ∪ ({s(x,c)} ∪ {s(y,d)})

lemma pin_pairs (ht : [t,x,y].Nodup) (ha : [a,c,d].Nodup)
    (hd : Disjoint ({t,x,y} : Finset V) {a,c,d}) :
    Pairs ({t,x,y} ∪ {a,c,d}) (pin t x y a c d) := by
  simp [List.nodup_cons] at ht ha
  simp only [Finset.disjoint_left,mem_insert,mem_singleton] at hd
  have hz : ({t,x,y} ∪ {a,c,d} : Finset V) = {t,a} ∪ ({x,c} ∪ {y,d}) := by
    ext; simp only [mem_union,mem_insert,mem_singleton]; tauto
  rw [hz]
  refine (Pairs.one ?_).union ((Pairs.one ?_).union (Pairs.one ?_) ?_) ?_ <;>
    (try simp only [Finset.disjoint_left,mem_union,mem_insert,mem_singleton]) <;> grind

lemma flat_pin {p : V → Bool} :
    Flat (pin t x y a c d) p ↔ p t = p a ∧ p x = p c ∧ p y = p d := by
  rw [pin,flat_union,flat_union,flat_one,flat_one,flat_one]

lemma ports_in (h : Gadget A D M E F a b c d) :
    a ∈ A ∧ b ∈ A ∧ c ∈ A ∧ d ∈ A := by
  have hi := h.inside
  simpa only [insert_subset_iff,singleton_subset_iff] using hi

theorem pin_extend (h : Gadget A D M E F a b c d)
    (ht : [t,x,y].Nodup) (hT : Disjoint T {t,x,y})
    (hd : Disjoint (T ∪ {t,x,y}) (A ∪ sites L)) (ha : Disjoint A (sites L))
    (hx : Pairs (insert b T ∪ sites L) X) :
    Pairs (T ∪ {t,x,y} ∪ (A ∪ sites L)) (pin t x y a c d ∪ (M ∪ X)) := by
  have hi := ports_in h
  have hn := h.ports
  simp [List.nodup_cons] at hn
  have hpin : Pairs ({t,x,y} ∪ {a,c,d}) (pin t x y a c d) := by
    apply pin_pairs ht (by simp;grind)
    apply hd.mono subset_union_right
    exact (show ({a,c,d} : Finset V) ⊆ A by simp only [insert_subset_iff,singleton_subset_iff];tauto).trans subset_union_left
  have hpad := h.pad
  simp only [Finset.disjoint_left,mem_union,mem_insert,mem_singleton] at hT hd ha
  have heq : T ∪ {t,x,y} ∪ (A ∪ sites L) =
      ({t,x,y} ∪ {a,c,d}) ∪ ((A \ {a,b,c,d}) ∪ (insert b T ∪ sites L)) := by
    ext i
    simp only [mem_union,mem_sdiff,mem_insert,mem_singleton]
    grind
  rw [heq]
  refine hpin.union (hpad.union hx ?_) ?_ <;>
    simp only [Finset.disjoint_left,mem_union,mem_sdiff,mem_insert,mem_singleton] <;> grind

theorem split_terminals {S : Finset V} (hs : 3 ≤ #S) :
    ∃ (t x y : V) (T : Finset V), [t,x,y].Nodup ∧ Disjoint T {t,x,y} ∧
      S = T ∪ {t,x,y} ∧ #T + 3 = #S := by
  obtain ⟨t,ht⟩ := card_pos.mp (show 0 < #S by omega)
  have h₁ := card_erase_add_one ht
  obtain ⟨x,hx⟩ := card_pos.mp (show 0 < #(S.erase t) by omega)
  have h₂ := card_erase_add_one hx
  obtain ⟨y,hy⟩ := card_pos.mp (show 0 < #((S.erase t).erase x) by omega)
  have h₃ := card_erase_add_one hy
  refine ⟨t,x,y,((S.erase t).erase x).erase y,?_,?_,?_,by omega⟩
  · simp only [mem_erase] at hx hy
    simp;grind
  · simp only [Finset.disjoint_left,mem_erase,mem_insert,mem_singleton];grind
  · ext i
    simp only [mem_erase] at hx hy
    simp only [mem_union,mem_erase,mem_insert,mem_singleton];grind

#print axioms pin_extend
#print axioms split_terminals
end Erdos585.Wiring
