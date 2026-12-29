/- Apache-2.0. Passing from the path cover in Lemma 6.2 to exterior wiring. -/
import WireForest
import Lemma62

namespace Erdos585.Wiring
open Finset Switching
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
  {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U : Finset V}

/-- A permutation run cover uses exactly the two embedded sides, and its
    cut endpoints coincide with the terminals of the exterior paths. -/
theorem runs_outside {m : ↥Z → ℕ} (h : RunCover H l r σ Z m)
    (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) :
    Outside H (ExpCut.ends l (σ.toEmbedding.trans r) Z) (univ \ U) := by
  obtain ⟨P,hp,hd,hcov,hend⟩ := h
  have huniq (i j : ↥Z) (v : V) (hi : v ∈ (P i).support) (hj : v ∈ (P j).support) :
      i = j := by
    by_contra hne
    exact hd i j hne hi hj
  have hsub (i : ↥Z) (v : V) (hv : v ∈ (P i).support) : v ∈ U := by
    rw [(hp i).2.1,run_mem] at hv
    obtain ⟨k,_,h|h⟩ := hv
    · exact (hu v).mpr (.inr ⟨_,h.symm⟩)
    · exact (hu v).mpr (.inl ⟨_,h.symm⟩)
  apply outside_of_paths P _ _ huniq
  · intro v hv
    have hv' : v ∈ U := by
      by_contra hv'
      exact hv (mem_sdiff.mpr ⟨mem_univ _,hv'⟩)
    rcases (hu v).mp hv' with ⟨x,rfl⟩|⟨x,rfl⟩
    · obtain ⟨i,hi,_⟩ := hcov x
      exact ⟨i,hi⟩
    · obtain ⟨i,_,hi⟩ := hcov x
      exact ⟨i,hi⟩
  · apply disjoint_left.mpr
    intro v hv hb
    obtain ⟨i,h|h⟩ := (hend v).mp hv
    · exact (mem_sdiff.mp hb).2 ((hu v).mpr (.inr ⟨_,h.symm⟩))
    · exact (mem_sdiff.mp hb).2 ((hu v).mpr (.inl ⟨_,h.symm⟩))
  · intro i
    refine ⟨(hp i).1,(hsep _ _).symm,(hend _).mpr ⟨i,.inl rfl⟩,
      (hend _).mpr ⟨i,.inr rfl⟩,disjoint_left.mpr ?_⟩
    intro v hv hv'
    obtain ⟨hs,he⟩ := mem_sdiff.mp hv
    have hi := List.mem_toFinset.mp hs
    rcases mem_union.mp hv' with ht|hb
    · obtain ⟨j,hj⟩ := (hend v).mp ht
      have hmem : v ∈ (P j).support := by
        rcases hj with h|h
        · rw [h]; exact (P j).start_mem_support
        · rw [h]; exact (P j).end_mem_support
      have hij := huniq i j v hi hmem
      subst j
      exact he (by rw [mem_insert,mem_singleton]; exact hj)
    · exact (mem_sdiff.mp hb).2 (hsub i v hi)

theorem paths_outside [DecidableRel H.Adj] {K : ℝ} {u : ℕ}
    (h : Switching.WalkCover H l r σ Z K u) (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) :
    Outside H (ExpCut.ends l (σ.toEmbedding.trans r) Z) (univ \ U) := by
  obtain ⟨m,_,hr,_⟩ := h
  exact runs_outside hr hsep hu

#print axioms runs_outside
#print axioms paths_outside
end Erdos585.Wiring
