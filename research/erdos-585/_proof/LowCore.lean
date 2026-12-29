/- Apache-2.0. Keep the orientation and both separate degree caps
   on a critical bipartite subgraph of a low instance. -/
import SlotOrientation
open Finset SimpleGraph
namespace Erdos585.Dense
variable {V : Type*} [DecidableEq V] {G : SimpleGraph V} {r D : ℕ}

def LowCore (G : SimpleGraph V) (r D : ℕ) : Prop :=
  ∃ (A X Y : Finset V) (E : Finset (V × V)),
    Disjoint X Y ∧ A = X ∪ Y ∧ Tight A E r ∧ Oriented A E r ∧
    (∀ e ∈ E, e.1 ∈ Y ∧ e.2 ∈ X ∧ G.Adj e.1 e.2) ∧
    (∀ y ∈ Y, (E.filter fun e => e.1 = y).card ≤ 4*r) ∧
    (∀ x ∈ X, (E.filter fun e => e.2 = x).card ≤ D)

theorem low_core (hl : Low G (4*r) D) : LowCore G r D := by
  obtain ⟨X,Y,N,hd,hx,_,hn,hu,hs⟩ := hl
  let F := (Y ×ˢ X).filter fun e => e.2 ∈ N e.1
  have hF (e : V × V) : e ∈ F ↔ e.1 ∈ Y ∧ e.2 ∈ N e.1 := by
    unfold F
    rw [mem_filter,mem_product]
    exact ⟨fun h => ⟨h.1.1,h.2⟩,fun h => ⟨⟨h.1,(hn _ h.1).1 h.2⟩,h.2⟩⟩
  have hsize : F.card = ∑ y ∈ Y, (N y).card := by
    unfold F
    rw [card_filter,sum_product]
    apply sum_congr rfl
    intro y hy
    change (∑ x ∈ X, if x ∈ N y then 1 else 0) = _
    rw [← card_filter,filter_mem_eq_inter,inter_eq_right.mpr (hn y hy).1]
  have he : ∀ e ∈ F, e.1 ∈ X ∪ Y ∧ e.2 ∈ X ∪ Y := by
    intro e hh
    obtain ⟨hy,hm⟩ := (hF e).mp hh
    exact ⟨mem_union_right _ hy,mem_union_left _ ((hn _ hy).1 hm)⟩
  have hc : (X ∪ Y).card*r ≤ F.card := by
    rw [card_union_of_disjoint hd,hsize]
    rw [mul_left_comm] at hs
    omega
  obtain ⟨A,ha,E,het,ht⟩ := tight_subset (hx.mono subset_union_left) he hc
  have hm (e) (hh : e ∈ E) := (hF e).mp (het hh)
  refine ⟨A,A ∩ X,A ∩ Y,E,Disjoint.mono inter_subset_right inter_subset_right hd,
    by rw [← inter_union_distrib_left,inter_eq_left.mpr ha],ht,ht.orient,?_,?_,?_⟩
  · intro e hh
    obtain ⟨hy,h⟩ := hm e hh
    exact ⟨mem_inter.mpr ⟨(ht.ends e hh).1,hy⟩,
      mem_inter.mpr ⟨(ht.ends e hh).2,(hn _ hy).1 h⟩,(hn _ hy).2.2 _ h⟩
  · intro y hy
    apply le_trans _ (hn y (mem_inter.mp hy).2).2.1
    apply card_le_card_of_injOn Prod.snd
    · intro e he'
      obtain ⟨hh,hy'⟩ := mem_filter.mp he'
      exact hy' ▸ (hm e hh).2
    · exact fun _ he' _ he'' h => Prod.ext ((mem_filter.mp he').2.trans (mem_filter.mp he'').2.symm) h
  · intro x hx'
    apply le_trans _ (hu x (mem_inter.mp hx').2)
    unfold load
    apply card_le_card_of_injOn Prod.fst
    · intro e he'
      obtain ⟨hh,hx''⟩ := mem_filter.mp he'
      exact mem_filter.mpr ⟨(hm e hh).1,hx'' ▸ (hm e hh).2⟩
    · exact fun _ he' _ he'' h => Prod.ext h ((mem_filter.mp he').2.trans (mem_filter.mp he'').2.symm)

#print axioms low_core
end Erdos585.Dense
