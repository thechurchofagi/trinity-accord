/- Apache-2.0. Section 8.2. Convert a rainbow family of alternating
   routes into a spanning linear forest with the prescribed cut ends. -/
import SwapRouteEdges
namespace Erdos585.Weave
open Finset Switching Wiring Router
variable {I J V : Type} {N : ℕ} {l r' : I ↪ V} {σ : Equiv.Perm I}
    {Z : Finset I} {m : ↥Z → ℕ} {color : I → ↥Z} {ω : J → Fin (N+1) → I}

/-- Uncut links stay inside one run, whereas successive route states
    have distinct colours. -/
theorem rainbow_excludes (hsep : ∀ i j, l i ≠ r' j) (hm : CutRuns σ Z m)
    (hcol : ∀ i (z : ↥Z), l i ∈ runList l r' σ z (m z) ↔ color i = z)
    (hrain : ∀ j k t s, color (ω j t) = color (ω k s) → j = k ∧ t = s) :
    ∀ j, ∀ t : Fin N, ∀ i ∉ Z, s(r' (ω j t.castSucc),l (ω j t.succ)) ≠ s(l i,r' (σ i)) := by
  intro j t i hi e
  rcases Sym2.eq_iff.mp e with ⟨h,_⟩|⟨h,h'⟩
  · exact hsep _ _ h.symm
  obtain ⟨z,k,hk,rfl⟩ := hm.cover i
  have hlt : k < m z := lt_of_le_of_ne hk fun he => hi (he.symm ▸ hm.stop z)
  have hh : color (ω j t.castSucc) = color (ω j t.succ) := by
    rw [r'.injective h,← slot_next,l.injective h']
    exact ((hcol _ z).mp (run_mem.mpr ⟨k+1,hlt,.inr rfl⟩)).trans
      ((hcol _ z).mp (run_mem.mpr ⟨k,hk,.inr rfl⟩)).symm
  exact (Nat.lt_succ_self t.val).ne (congrArg Fin.val (hrain _ _ _ _ hh).2)

variable [Fintype J] [DecidableEq I] [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {U D W : Finset V}
    {K : ℝ} {u : ℕ} {x y : J ↪ V}

theorem swap_routes (hcov : WalkCover H l r' σ Z K u)
    (hsep : ∀ i j, l i ≠ r' j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r' i = v)
    (hdis : Disjoint W U) (hD : D ⊆ W) (hf : Forest H D (univ \ W))
    (hm : CutRuns σ Z m)
    (hcol : ∀ i (z : ↥Z), l i ∈ runList l r' σ z (m z) ↔ color i = z)
    (hde : ∀ v, v ∈ D ↔ (∃ i, x i = v) ∨ ∃ i, y i = v) (hne : ∀ i j, x i ≠ y j)
    (hx : ∀ j, H.Adj (x j) (l (ω j 0)))
    (hy : ∀ j, H.Adj (y j) (r' (ω j (Fin.last N))))
    (hed : ∀ j, ∀ t : Fin N, H.Adj (r' (ω j t.castSucc)) (l (ω j t.succ)))
    (hex : ∀ j, ∀ t : Fin N, ∀ i ∉ Z, s(r' (ω j t.castSucc),l (ω j t.succ)) ≠ s(l i,r' (σ i)))
    (hrain : ∀ j k t s, color (ω j t) = color (ω k s) → j = k ∧ t = s) :
    Forest H (ExpCut.ends l (σ.toEmbedding.trans r') Z) (univ \ (W ∪ U)) := by

  let A := univ.image fun p : J × Fin (N+1) => ω p.1 p.2
  have hA (i : I) : i ∈ A ↔ ∃ j t, ω j t = i := by simp [A]
  have hinj (j k t s) (he : ω j t = ω k s) : j = k ∧ t = s :=
    hrain j k t s (congrArg color he)
  have hdu := hdis.mono_left hD
  obtain ⟨M,hpair,hM⟩ := route_edges hsep hu hdu hde hne hinj hA
  have huniq (i) (hi : i ∈ A) (k) (hk : k ∈ A) (z : ↥Z)
      (ei : l i ∈ runList l r' σ z (m z)) (ek : l k ∈ runList l r' σ z (m z)) :
      i = k := by
    obtain ⟨j,t,rfl⟩ := (hA _).mp hi
    obtain ⟨q,s,rfl⟩ := (hA _).mp hk
    obtain ⟨rfl,rfl⟩ := hrain j q t s (((hcol _ _).mp ei).trans ((hcol _ _).mp ek).symm)
    rfl
  refine swap hcov hsep hu hdis hD hf huniq hm ?_ hpair.count ?_ ?_
  · intro e he
    rcases hM e he with ⟨j,rfl|rfl|⟨t,rfl⟩⟩
    · exact SimpleGraph.mem_edgeFinset.mpr (H.mem_edgeSet.mpr (hx j))
    · exact SimpleGraph.mem_edgeFinset.mpr (H.mem_edgeSet.mpr (hy j).symm)
    · exact SimpleGraph.mem_edgeFinset.mpr (H.mem_edgeSet.mpr (hed j t))
  · have hl (j t) : l (ω j t) ∈ A.image l ∪ A.image r' :=
      mem_union_left _ (mem_image_of_mem l ((hA _).mpr ⟨j,t,rfl⟩))
    have hr (j t) : r' (ω j t) ∈ A.image l ∪ A.image r' :=
      mem_union_right _ (mem_image_of_mem r' ((hA _).mpr ⟨j,t,rfl⟩))
    intro a b he
    rcases hM _ he with ⟨j,e|e|⟨t,e⟩⟩
    · rcases Sym2.eq_iff.mp e with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · exact .inr (hl j _)
      · exact .inl (hl j _)
    · rcases Sym2.eq_iff.mp e with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · exact .inl (hr j _)
      · exact .inr (hr j _)
    · rcases Sym2.eq_iff.mp e with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · exact .inl (hr j _)
      · exact .inl (hl j _)
  · intro i hi he
    have hl : l i ∉ D := disjoint_left.mp hdu.symm ((hu _).mpr (.inl ⟨i,rfl⟩))
    have hr : r' (σ i) ∉ D := disjoint_left.mp hdu.symm ((hu _).mpr (.inr ⟨σ i,rfl⟩))
    rcases hM _ he with ⟨j,e|e|⟨t,e⟩⟩
    · rcases Sym2.eq_iff.mp e with ⟨h,_⟩|⟨_,h⟩
      · exact hl ((hde _).mpr (.inl ⟨j,h.symm⟩))
      · exact hr ((hde _).mpr (.inl ⟨j,h.symm⟩))
    · rcases Sym2.eq_iff.mp e with ⟨_,h⟩|⟨h,_⟩
      · exact hr ((hde _).mpr (.inr ⟨j,h.symm⟩))
      · exact hl ((hde _).mpr (.inr ⟨j,h.symm⟩))
    · exact hex j t i hi e.symm

#print axioms rainbow_excludes
#print axioms swap_routes
end Erdos585.Weave
