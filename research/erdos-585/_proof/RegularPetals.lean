/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import GreedyMatch

open Finset
namespace Erdos585.Dense

variable {V : Type*} [DecidableEq V] {N : V → Finset V} {X Y S : Finset V}
  {M : Finset (Finset V)} {h l q : ℕ}

/-- A sunflower of q distinct matchings, with common core K. -/
def Flower (M : Finset (Finset V)) (q : ℕ) : Prop :=
  ∃ (P : Finset (Finset V)) (K : Finset V), P ⊆ M ∧ P.card = q ∧
    ∀ A ∈ P, ∀ B ∈ P, A ≠ B → A ∩ B = K

/-- Delete the common labels and the vertices they cover. Every surviving
vertex is covered exactly once by each of the pairwise disjoint petals. -/
theorem petal_regular (hh : 0 < h) (hq : 2 ≤ q)
    (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h) (hs : S ⊆ X)
    (hm : ∀ m ∈ M, m ⊆ Y ∧ m.card = l ∧ m.biUnion N = S ∧ ∀ x ∈ S, load m N x = 1)
    (hf : Flower M q) :
    ∃ X' ⊆ X, ∃ Y' ⊆ Y, X'.Nonempty ∧ (∀ y ∈ Y', N y ⊆ X') ∧
      ∀ x ∈ X', load Y' N x = q := by
  obtain ⟨P,K,hP,hcard,hK⟩ := hf
  have hp : 1 < P.card := hcard.symm ▸ hq
  have core (m : Finset V) (h : m ∈ P) : K ⊆ m := by
    obtain ⟨n,hn,hne⟩ := exists_mem_ne hp m
    rw [← hK m h n hn hne.symm]
    exact inter_subset_left
  let T := S \ K.biUnion N
  let U := P.biUnion (fun m => m \ K)
  have hU : U ⊆ Y := by
    intro y hy
    obtain ⟨m,h,hy'⟩ := mem_biUnion.mp hy
    exact (hm m (hP h)).1 (mem_sdiff.mp hy').1
  have cover (y : V) (hy : y ∈ U) : N y ⊆ T := by
    obtain ⟨m,h,hy'⟩ := mem_biUnion.mp hy
    obtain ⟨hym,hyk⟩ := mem_sdiff.mp hy'
    obtain ⟨_,_,he,hl⟩ := hm m (hP h)
    intro x hx
    have hxs : x ∈ S := he ▸ mem_biUnion.mpr ⟨y,hym,hx⟩
    refine mem_sdiff.mpr ⟨hxs, ?_⟩
    intro hxk
    obtain ⟨z,hzk,hxz⟩ := mem_biUnion.mp hxk
    have hyz : y = z := card_le_one_iff.mp (hl x hxs).le
      (mem_filter.mpr ⟨hym,hx⟩) (mem_filter.mpr ⟨core m h hzk,hxz⟩)
    exact hyk (hyz.symm ▸ hzk)
  refine ⟨T, sdiff_subset.trans hs, U, hU, ?_, cover, ?_⟩
  · obtain ⟨m,h⟩ := card_pos.mp (lt_trans Nat.zero_lt_one hp)
    obtain ⟨n,hn,hne⟩ := exists_mem_ne hp m
    have hns : ¬ n ⊆ m := fun hsub => hne (eq_of_subset_of_card_le hsub
      ((hm m (hP h)).2.1.trans (hm n (hP hn)).2.1.symm).le)
    obtain ⟨y,hy⟩ := sdiff_nonempty.mpr hns
    obtain ⟨hyn,hym⟩ := mem_sdiff.mp hy
    have hyU : y ∈ U := mem_biUnion.mpr
      ⟨n,hn,mem_sdiff.mpr ⟨hyn,fun h' => hym (core m h h')⟩⟩
    exact (card_pos.mp (hh.trans_eq (hu y (hU hyU)).2.symm)).mono (cover y hyU)
  · intro x hx
    obtain ⟨hxs,hxk⟩ := mem_sdiff.mp hx
    have uniq (m : Finset V) (h : m ∈ P) : ((m \ K).filter fun y => x ∈ N y).card = 1 := by
      have he : ((m \ K).filter fun y => x ∈ N y) = m.filter (fun y => x ∈ N y) := by
        ext y
        rw [mem_filter, mem_sdiff, mem_filter]
        exact ⟨fun ⟨⟨hy,_⟩,hxy⟩ => ⟨hy,hxy⟩, fun ⟨hy,hxy⟩ =>
          ⟨⟨hy,fun hk => hxk (mem_biUnion.mpr ⟨y,hk,hxy⟩)⟩,hxy⟩⟩
      rw [he]
      exact (hm m (hP h)).2.2.2 x hxs
    have hd : (↑P : Set (Finset V)).PairwiseDisjoint
        (fun m => (m \ K).filter fun y => x ∈ N y) := by
      intro m h n hn hne
      apply disjoint_left.mpr
      intro y hym hyn
      obtain ⟨hy,hy'⟩ := mem_sdiff.mp (mem_filter.mp hym).1
      apply hy'
      rw [← hK m h n hn hne]
      exact mem_inter.mpr ⟨hy,(mem_sdiff.mp (mem_filter.mp hyn).1).1⟩
    unfold U
    rw [load, filter_biUnion, card_biUnion hd, sum_const_nat uniq, mul_one, hcard]

#print axioms petal_regular
end Erdos585.Dense
