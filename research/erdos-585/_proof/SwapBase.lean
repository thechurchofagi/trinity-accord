/- Apache-2.0. Retain the unselected pairs and all uncut permutation
   links. Their incidence deficits are exactly the ports and cut ends. -/
import SwapEdges
namespace Erdos585.Weave
open Finset Switching Wiring Router
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {l r : I ↪ V} {σ : Equiv.Perm I} {Z A : Finset I}
    {U : Finset V} {m : ↥Z → ℕ} {K : ℝ} {u : ℕ} {M : Ed V}

omit [Fintype V] [DecidableEq V] in
theorem perm_sides (σ : Equiv.Perm I)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) (v : V) :
    v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, (σ.toEmbedding.trans r) i = v := by
  rw [hu]
  exact or_congr Iff.rfl ⟨fun ⟨i,e⟩ => ⟨σ.symm i,by simpa using e⟩,
    fun ⟨i,e⟩ => ⟨σ i,e⟩⟩

theorem base_cut (hcov : WalkCover H l r σ Z K u) (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (huniq : ∀ i ∈ A, ∀ j ∈ A, ∀ z : ↥Z,
      l i ∈ runList l r σ z (m z) → l j ∈ runList l r σ z (m z) → i = j)
    (hm : CutRuns σ Z m)
    (hp : ∀ x y, s(x,y) ∈ M → x ∈ A.image l ∪ A.image r ∨ y ∈ A.image l ∪ A.image r)
    (hx : ∀ i ∉ Z, s(l i,r (σ i)) ∉ M) :
    ∃ B : Ed V, B ⊆ H.edgeFinset ∧ Disjoint B M ∧
      (∀ v, countAt B v = (if v ∈ U \ ExpCut.ends l r A then 1 else 0) +
        (if v ∈ U \ ExpCut.ends l (σ.toEmbedding.trans r) Z then 1 else 0)) ∧
      ∀ p, Flat B p → ∀ v ∈ U, ∃ w ∈ ExpCut.ends l (σ.toEmbedding.trans r) Z, p w = p v := by
  obtain ⟨_,hm',hc,_⟩ := hcov
  obtain ⟨hpair,hlink⟩ := run_edges hm' hc
  obtain ⟨X,heX,hdX,hX⟩ := remaining_pairs hsep hu A (fun i _ => hpair i)
  obtain ⟨Y,heY,hdY,hY⟩ :=
    remaining_pairs (fun i j => hsep i (σ j)) (perm_sides σ hu) Z hlink
  have hxy : Disjoint X Y := by
    apply disjoint_left.mpr
    intro e he hf
    obtain ⟨i,_,rfl⟩ := (hX _).mp he
    obtain ⟨j,hj,eq⟩ := (hY _).mp hf
    rcases Sym2.eq_iff.mp eq with ⟨hl,hr⟩|⟨hl,_⟩
    · exact distinct_links hm j hj ((l.injective hl).trans (r.injective hr).symm)
    · exact hsep j i hl
  refine ⟨X ∪ Y,union_subset heX heY,?_,?_,?_⟩
  · apply disjoint_left.mpr
    intro e he hf
    rcases mem_union.mp he with h|h
    · obtain ⟨i,_,rfl⟩ := (hX _).mp h
      obtain ⟨hl,hr,_⟩ := hdX.edge h
      exact (hp _ _ hf).elim (mem_sdiff.mp hl).2 (mem_sdiff.mp hr).2
    · obtain ⟨i,hi,rfl⟩ := (hY _).mp h
      exact hx i hi hf
  · intro v
    rw [countAt_union hxy,hdX.count,hdY.count]
  · intro p hflat v hv
    have h1 (i : I) (hi : i ∉ A) : p (l i) = p (r i) :=
      hflat _ _ (mem_union_left _ ((hX _).mpr ⟨i,hi,rfl⟩))
    have h2 (i : I) (hi : i ∉ Z) : p (l i) = p (r (σ i)) :=
      hflat _ _ (mem_union_right _ ((hY _).mpr ⟨i,hi,rfl⟩))
    rcases (hu v).mp hv with ⟨i,rfl⟩|⟨i,rfl⟩
    · obtain ⟨z,h,_⟩ := hm.all_pairs l r i
      exact run_terminal hm huniq p h1 h2 z _ h
    · obtain ⟨z,_,h⟩ := hm.all_pairs l r i
      exact run_terminal hm huniq p h1 h2 z _ h

#print axioms perm_sides
#print axioms base_cut
end Erdos585.Weave
