/- Apache-2.0. Every family of s-1 prescribed even cycles routes all
   perfect matchings of 2s terminals using the same fixed pairs. -/
import WireExtend
import WireLong
namespace Erdos585.Wiring
open Router Finset
variable {V : Type} [DecidableEq V] {H : SimpleGraph V} {L : Cells V} {S : Finset V}

theorem Rings.built (hr : Rings H L) : Built L := by
  induction hr with
  | nil => exact Built.nil
  | add q hq he hl _ hd ih =>
    obtain ⟨_,_,_,_,_,_,_,h⟩ := cycle_gadget q hq he hl
    exact Built.add h hd ih

theorem Built.plan (h : Built L) (hn : #S = 2*(L.length+1)) (hd : Disjoint S (sites L)) :
    ∃ M, Plan S L M := by
  induction h generalizing S with
  | nil => exact plan_base hn
  | @add A D M E F a b c d L sw ha _ ih =>
    rw [List.length_cons] at hn
    obtain ⟨t,x,y,T,ht,hT,rfl,hsize⟩ := split_terminals (show 3 ≤ #S by omega)
    rw [sites] at hd
    have hb := (ports_in sw).2.1
    have hbt : b ∉ T := fun he => disjoint_left.mp hd
      (mem_union_left _ he) (mem_union_left _ hb)
    have hrec : Disjoint (insert b T) (sites L) := by
      apply disjoint_left.mpr
      intro i hi hi'
      rcases mem_insert.mp hi with rfl|hi
      · exact disjoint_left.mp ha hb hi'
      · exact disjoint_left.mp hd (mem_union_left _ hi) (mem_union_right _ hi')
    obtain ⟨X,hx⟩ := ih (S:=insert b T) (by rw [card_insert_of_notMem hbt];omega) hrec
    exact ⟨_,Plan.extend sw ht hT hd ha hx⟩

theorem fixed_pairs (hr : Rings H L) (hn : #S = 2*(L.length+1)) (hd : Disjoint S (sites L)) :
    ∃ M, Plan S L M := hr.built.plan hn hd

#print axioms Rings.built
#print axioms Built.plan
#print axioms fixed_pairs
end Erdos585.Wiring
