/- Apache-2.0. Extract a matching from one weighted class and keep the
   other class for switching, for any relative error up to one half. -/
import PairedHost

namespace Erdos585.Separate
open Switching Energy Posa SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C γ : ℝ} {g : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V} {F U : Finset (Sym2 V)}

/-- Hall gives a permutation of the vertices supported on edges.
    Use its forward map on one side and its inverse on the other. -/
private theorem weighted_mate (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hd : 0 < d) (hw : WeightedGraph H d C T) : Nonempty (Mate H) := by
  obtain ⟨_,w,hw,hs⟩ := hw
  have hc (j : V) : ∑ i, edgeP H w d i j = 1 := by
    simp only [edgeP_symm (v:=j)]
    exact edgeP_rows hd hs j
  obtain ⟨σ,hσ⟩ := completions_nonempty (p:=Matrix.of (edgeP H w d))
    (fun i j => (edgeP_bounds hd hw i j).2.1.1) (edgeP_rows hd hs) hc id
  have he (i : V) : H.Adj i (σ i) :=
    (edgeP_bounds hd hw i (σ i)).1.mp ((mem_filter.mp hσ).2.2 i)
  have he' (i : V) : H.Adj i (σ.symm i) := by
    simpa only [Equiv.apply_symm_apply] using (he (σ.symm i)).symm
  refine ⟨⟨fun i => if p i then σ.symm i else σ i,?_,?_⟩⟩
  · intro i
    by_cases hi : p i
    · simp only [ite_eq_left hi,ite_eq_right ((hb _ _ (he' i)).mp hi),Equiv.apply_symm_apply]
    · have hj : p (σ i) := (hb _ _ (he i).symm).mpr hi
      simp only [ite_eq_right hi,ite_eq_left hj,Equiv.symm_apply_apply]
  · intro i
    split
    · exact he' i
    · exact he i

theorem paired_loose [Nonempty V] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hd : 0 < d) (hγ : 0 ≤ γ) (hγ' : γ ≤ 1/2)
    (hr : Ready H x y (side p) F (C*T^2) d γ g)
    (hu : Ready H x y (side p) U (C*T^2) d γ g)
    (hdis : Disjoint F U) : PairedHost H d C T := by
  classical
  let J := Split.sub U
  have hs : Split.sub F ≤ H := Split.sub_le hr.1
  have hle : J ≤ H := Split.sub_le hu.1
  have hj (i j : V) (ha : J.Adj i j) := hb i j (hle ha)
  have hf (i j : V) (ha : (Split.sub F).Adj i j) := hb i j (hs ha)
  obtain ⟨m⟩ := weighted_mate hf hd (weighted_of_ready hb hr hγ hγ')
  obtain ⟨I,_,l,r,hl,hr',hm⟩ := labels_of_mate hf m
  let _ : Fintype I := Fintype.ofInjective l l.injective
  obtain ⟨_,w,hw,hw'⟩ := weighted_of_ready hb hu hγ hγ'
  refine ⟨I,inferInstance,inferInstance,inferInstance,l,r,J,inferInstance,p,inferInstance,
    w,hle,hl,hr',fun i => hs (hm i),fun i hi => Finset.disjoint_left.mp hdis (hm i).1 hi.1,
    hj,?_,hw,hw'⟩
  have he : J.edgeFinset = U := by
    ext i
    induction i using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet]
      change (Split.sub U).Adj v u ↔ _
      rw [Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(H.mem_edgeSet.mp (mem_edgeFinset.mp (hu.1 hi))).ne⟩⟩
  apply (gap_links_iff J p hj x y (by rw [he];exact hu.2.1)).mp
  rw [he]
  exact hu.2.2.2.1

#print axioms paired_loose
end
end Erdos585.Separate
