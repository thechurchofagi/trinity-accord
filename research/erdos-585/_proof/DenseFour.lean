/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import Twin

open SimpleGraph Finset

namespace Erdos585.Dense

/-- Two alternating tours of the biclique, with the second side shifted by two. -/
theorem twins_of_biclique {V : Type*} (G : SimpleGraph V) (x y : Fin 4 → V)
    (hx : Function.Injective x) (hy : Function.Injective y)
    (h : ∀ i j, G.Adj (x i) (y j)) : HasTwoEdgeDisjointCyclesSameVertexSet G := by
  have hxy : ∀ i j, x i ≠ y j := fun i j => (h i j).ne
  have hyx : ∀ i j, y i ≠ x j := fun i j => (h j i).ne.symm
  let p : G.Walk (x 0) (x 0) :=
    .cons (h 0 0) (.cons (h 1 0).symm (.cons (h 1 1) (.cons (h 2 1).symm
      (.cons (h 2 2) (.cons (h 3 2).symm (.cons (h 3 3) (.cons (h 0 3).symm .nil)))))))
  let q : G.Walk (x 0) (x 0) :=
    .cons (h 0 2) (.cons (h 1 2).symm (.cons (h 1 3) (.cons (h 2 3).symm
      (.cons (h 2 0) (.cons (h 3 0).symm (.cons (h 3 1) (.cons (h 0 1).symm .nil)))))))
  refine ⟨x 0, x 0, p, q, ?_, ?_, ?_, ?_⟩
  · simp +decide [p, Walk.isCycle_iff_isPath_tail_and_le_length, Walk.isPath_def,
      Walk.tail_cons, hx.eq_iff, hy.eq_iff, hxy, hyx]
  · simp +decide [q, Walk.isCycle_iff_isPath_tail_and_le_length, Walk.isPath_def,
      Walk.tail_cons, hx.eq_iff, hy.eq_iff, hxy, hyx]
  · ext v
    simp [p, q, or_comm, or_left_comm, or_assoc]
  · simp +decide [p, q, hx.eq_iff, hy.eq_iff, hxy, hyx]

/-- A fixed four-set has at most three common neighbors, even after restricting
the allowed neighbors at each vertex. -/
theorem codegree_cap {V : Type*} [DecidableEq V] (G : SimpleGraph V)
    (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) (Y : Finset V) (N : V → Finset V)
    (hadj : ∀ y ∈ Y, ∀ x ∈ N y, G.Adj y x) (A : Finset V) (hA : A.card = 4) :
    (Y.filter fun y => A ⊆ N y).card ≤ 3 := by
  let B := Y.filter fun y => A ⊆ N y
  by_contra! h
  obtain ⟨x⟩ := Function.Embedding.nonempty_of_card_le (α := Fin 4) (β := A)
    (by rw [Fintype.card_fin, Fintype.card_coe, hA])
  obtain ⟨y⟩ := Function.Embedding.nonempty_of_card_le (α := Fin 4) (β := B)
    (by rw [Fintype.card_fin, Fintype.card_coe]; exact h)
  apply hn
  refine twins_of_biclique G (fun i => x i) (fun j => y j)
    (Subtype.val_injective.comp x.injective) (Subtype.val_injective.comp y.injective) ?_
  intro i j
  obtain ⟨hy, hs⟩ := mem_filter.mp (y j).property
  exact (hadj _ hy _ (hs (x i).property)).symm

#print axioms twins_of_biclique
#print axioms codegree_cap

end Erdos585.Dense
