/- Apache-2.0. A matching on the two sides after specified pairs
   are omitted. The uncut permutation links form a second matching. -/
import SwapPath
namespace Erdos585.Weave
open SimpleGraph Finset Switching Wiring Router
variable {V I : Type} [DecidableEq V] {H : SimpleGraph V} {l r : I ↪ V}
    {σ : Equiv.Perm I} {Z A : Finset I} {U : Finset V} {m : ↥Z → ℕ}

theorem sides_pairs (hsep : ∀ i j, l i ≠ r j) (A : Finset I) :
    Pairs (ExpCut.ends l r A) (A.image fun i => s(l i,r i)) := by
  constructor
  · intro x y he
    obtain ⟨i,hi,e⟩ := mem_image.mp he
    have hl : l i ∈ ExpCut.ends l r A := mem_union_left _ (mem_image_of_mem l hi)
    have hr : r i ∈ ExpCut.ends l r A := mem_union_right _ (mem_image_of_mem r hi)
    rcases Sym2.eq_iff.mp e with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact ⟨hl,hr,hsep _ _⟩
    · exact ⟨hr,hl,(hsep _ _).symm⟩
  · intro x hx
    rcases mem_union.mp hx with hx|hx <;> obtain ⟨i,hi,rfl⟩ := mem_image.mp hx
    · refine ⟨r i,mem_image.mpr ⟨i,hi,rfl⟩,fun y hy => ?_⟩
      obtain ⟨j,_,he⟩ := mem_image.mp hy
      rcases Sym2.eq_iff.mp he with ⟨e,rfl⟩|⟨_,e⟩
      · rw [l.injective e]
      · exact (hsep _ _ e.symm).elim
    · refine ⟨l i,mem_image.mpr ⟨i,hi,Sym2.eq_swap⟩,fun y hy => ?_⟩
      obtain ⟨j,_,he⟩ := mem_image.mp hy
      rcases Sym2.eq_iff.mp he with ⟨e,_⟩|⟨rfl,e⟩
      · exact (hsep _ _ e).elim
      · rw [r.injective e]

theorem ends_sub (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) (A : Finset I) :
    ExpCut.ends l r A ⊆ U := by
  intro v hv
  apply (hu v).mpr
  rcases mem_union.mp hv with h|h <;> obtain ⟨i,_,rfl⟩ := mem_image.mp h
  · exact .inl ⟨i,rfl⟩
  · exact .inr ⟨i,rfl⟩

variable [Fintype V] [DecidableRel H.Adj]

theorem remaining_pairs (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) (A : Finset I)
    (ha : ∀ i ∉ A, H.Adj (l i) (r i)) :
    ∃ X : Ed V, X ⊆ H.edgeFinset ∧ Pairs (U \ ExpCut.ends l r A) X ∧
      ∀ e, e ∈ X ↔ ∃ i ∉ A, s(l i,r i) = e := by
  classical
  let inst := Fintype.ofInjective l l.injective
  have hleft (i : I) (B : Finset I) : l i ∈ ExpCut.ends l r B ↔ i ∈ B := by
    simp [ExpCut.ends,fun j => (hsep i j).symm]
  have hright (i : I) (B : Finset I) : r i ∈ ExpCut.ends l r B ↔ i ∈ B := by
    simp [ExpCut.ends,fun j => hsep j i]
  have eq : U \ ExpCut.ends l r A = ExpCut.ends l r (univ \ A) := by
    ext v
    rw [mem_sdiff]
    by_cases hv : v ∈ U
    · rw [and_iff_right hv]
      rcases (hu v).mp hv with ⟨i,rfl⟩|⟨i,rfl⟩
      · simp only [hleft,mem_sdiff,mem_univ,true_and]
      · simp only [hright,mem_sdiff,mem_univ,true_and]
    · exact iff_of_false (fun h => hv h.1) (fun h => hv (ends_sub hu _ h))
  rw [eq]
  refine ⟨_,?_,sides_pairs hsep (univ \ A),fun e => by simp⟩
  intro e he
  obtain ⟨i,hi,rfl⟩ := mem_image.mp he
  exact mem_edgeFinset.mpr (H.mem_edgeSet.mpr (ha i (mem_sdiff.mp hi).2))

omit [Fintype V] [DecidableEq V] in
theorem distinct_links (hm : CutRuns σ Z m) (i : I) (hi : i ∉ Z) : i ≠ σ i := by
  obtain ⟨z,k,hk,rfl⟩ := hm.cover i
  have hlt : k < m z := lt_of_le_of_ne hk fun he => hi (he.symm ▸ hm.stop z)
  intro e
  rw [← slot_next] at e
  exact Nat.ne_of_lt (Nat.lt_succ_self k) (hm.unique z z k (k+1) hk hlt e).2

#print axioms sides_pairs
#print axioms remaining_pairs
#print axioms distinct_links
end Erdos585.Weave
