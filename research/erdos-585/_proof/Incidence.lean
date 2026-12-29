/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import DenseBands
import SampleCore

open Finset SimpleGraph
namespace Erdos585.Dense

variable {V : Type*}

/-- Incidence graph on labelled rows and columns. Equal rows retain distinct labels. -/
def incidence (X Z : Finset V) (M : V → Finset V) : SimpleGraph (↥X ⊕ ↥Z) where
  Adj
    | .inl x, .inr y => y.val ∈ M x.val
    | .inr y, .inl x => y.val ∈ M x.val
    | _, _ => False
  symm := by
    constructor
    rintro (_|_) (_|_) h <;> exact h
  loopless := by
    constructor
    rintro (_|_) h <;> exact h

def isRight (X Z : Finset V) : (↥X ⊕ ↥Z) → Prop
  | .inl _ => False
  | .inr _ => True

variable [DecidableEq V] {X Z : Finset V} {M : V → Finset V}

/-- Forgetting the tags gives a copy in the ambient graph. Row sizes, column
loads and total incidence count become degrees and edge count. -/
theorem incidence_info (G : SimpleGraph V) (hd : Disjoint X Z)
    (hs : ∀ x ∈ X, M x ⊆ Z) (ha : ∀ x ∈ X, ∀ y ∈ M x, G.Adj y x)
    [DecidableRel (incidence X Z M).Adj] :
    (incidence X Z M) ⊑ G ∧
    (∀ i j, (incidence X Z M).Adj i j → (isRight X Z i ↔ ¬ isRight X Z j)) ∧
    (∀ x : ↥X, (incidence X Z M).degree (.inl x) = (M x.val).card) ∧
    (∀ y : ↥Z, (incidence X Z M).degree (.inr y) = (X.filter fun x => y.val ∈ M x).card) ∧
    (incidence X Z M).edgeFinset.card = ∑ x ∈ X, (M x).card := by
  let J := incidence X Z M
  have hl (x : ↥X) : J.degree (.inl x) = (M x.val).card := by
    rw [← J.card_neighborFinset_eq_degree]
    symm
    refine card_bij (fun y hy => Sum.inr ⟨y, hs x x.property hy⟩) ?_ ?_ ?_
    · exact fun y hy => (J.mem_neighborFinset _ _).mpr hy
    · exact fun _ _ _ _ h => congrArg Subtype.val (Sum.inr.inj h)
    · rintro (u|y) hu
      · exact False.elim ((J.mem_neighborFinset _ _).mp hu)
      · exact ⟨y.val, (J.mem_neighborFinset _ _).mp hu, rfl⟩
  have hr (y : ↥Z) : J.degree (.inr y) = load X M y.val := by
    rw [← J.card_neighborFinset_eq_degree, load]
    symm
    refine card_bij (fun x hx => Sum.inl ⟨x, (mem_filter.mp hx).1⟩) ?_ ?_ ?_
    · exact fun x hx => (J.mem_neighborFinset _ _).mpr (mem_filter.mp hx).2
    · exact fun _ _ _ _ h => congrArg Subtype.val (Sum.inl.inj h)
    · rintro (x|u) hu
      · exact ⟨x.val, mem_filter.mpr ⟨x.property, (J.mem_neighborFinset _ _).mp hu⟩, rfl⟩
      · exact False.elim ((J.mem_neighborFinset _ _).mp hu)
  refine ⟨?_, ?_, hl, hr, ?_⟩
  · let f : (↥X ⊕ ↥Z) → V := Sum.elim Subtype.val Subtype.val
    refine ⟨⟨⟨f, ?_⟩, ?_⟩⟩
    · rintro (x|y) (u|v) h
      · exact False.elim h
      · exact (ha x x.property v h).symm
      · exact ha u u.property y h
      · exact False.elim h
    · rintro (x|y) (u|v) h
      · exact congrArg Sum.inl (Subtype.ext h)
      · exact (disjoint_iff_ne.mp hd _ x.property _ v.property h).elim
      · exact (disjoint_iff_ne.mp hd _ u.property _ y.property h.symm).elim
      · exact congrArg Sum.inr (Subtype.ext h)
  · rintro (_|_) (_|_) h
    · exact False.elim h
    · simp [isRight]
    · simp [isRight]
    · exact False.elim h
  · have h := J.sum_degrees_eq_twice_card_edges
    rw [Fintype.sum_sum_type] at h
    simp_rw [hl, hr] at h
    rw [sum_coe_sort X (fun x => (M x).card), sum_coe_sort Z (load X M), load_sum] at h
    have he : ∑ x ∈ X, (M x ∩ Z).card = ∑ x ∈ X, (M x).card := by
      exact sum_congr rfl fun x hx => congrArg Finset.card (inter_eq_left.mpr (hs x hx))
    rw [he, ← two_mul] at h
    exact Nat.eq_of_mul_eq_mul_left (by decide : 0 < 2) h.symm

#print axioms incidence_info
end Erdos585.Dense
