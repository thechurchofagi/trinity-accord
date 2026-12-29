/- Apache-2.0. Three disjoint classes on one induced graph. The first
   gives a matching, the second supplies the permutation, and the third
   remains available for alternating routes. -/
import SpanApply
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common Energy Posa Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T : ℝ} {g : ℕ} {U : Finset V}
    {p : V → Prop} [DecidablePred p]

/-- A positive doubly stochastic support supplies an involution by
    restricting its permutation to the left side and reversing on the right. -/
private lemma loom_mate (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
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

private lemma loom_gap {x y : Sym2 V → V} {F : Finset (Sym2 V)} {A D γ : ℝ}
    (hr : Ready H x y (side p) F A D γ g) [DecidableRel (Split.sub F).Adj]
    (q : V → Prop) [DecidablePred q]
    (hq : ∀ i j, (Split.sub F).Adj i j → (q i ↔ ¬q j)) : Gap (Split.sub F) q A := by
  have he : (Split.sub F).edgeFinset = F := by
    ext e
    induction e using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet,Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(H.mem_edgeSet.mp (mem_edgeFinset.mp (hr.1 hi))).ne⟩⟩
  apply (gap_links_iff _ q hq x y (by rw [he]; exact hr.2.1)).mp
  rw [he]
  exact hr.2.2.2.1

variable {x y : Sym2 ↥U → ↥U} {F J R : Finset (Sym2 ↥U)} {D A E : ℝ}
theorem loom_cover
    (a : HamInput H d C T g) (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hne : U.Nonempty)
    (hd : 2^400 ≤ d) (hD : 4000000 ≤ D) (hdT : d ≤ T)
    (hcomp : 640^2*d ≤ D^2) (hc : 0 < A)
    (hT : max (10^16) (max (160*A+1) (1/A)) ≤ T)
    (hg : 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ))
    (hscale : (2/(2*D))^4*d^3 ≤ 1) (he : 1 ≤ 4*(E*T^2)) (he' : 4*(E*T^2) ≤ T^4)
    (hd₁ : Disjoint F J) (hd₂ : Disjoint F R) (hd₃ : Disjoint J R)
    (hF : Ready (H.induce (↑U : Set V)) x y (side (fun i => p i.val)) F (A*T^2) D (1/2) g)
    (hJ : Ready (H.induce (↑U : Set V)) x y (side (fun i => p i.val)) J (A*T^2) D (1/2) g)
    (hR : Ready (H.induce (↑U : Set V)) x y (side (fun i => p i.val)) R (E*T^2) (2*D) (1/2) g) :
    ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I)
      (l r : I ↪ V) (σ : Equiv.Perm I) (Z : Finset I),
      (∀ i, ¬p (l i)) ∧ (∀ i, p (r i)) ∧
      (∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) ∧
      WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T) ∧ Reserve H U p l r σ Z d T := by

  classical
  let _ : Nonempty ↥U := hne.to_subtype
  let e : ↥U ↪ V := ⟨Subtype.val,Subtype.val_injective⟩
  let q : ↥U → Prop := fun i => p i.val
  have hq (i j : ↥U) (h : (H.induce (↑U : Set V)).Adj i j) : q i ↔ ¬q j := hb _ _ h
  have hf (i j : ↥U) (h : (Split.sub F).Adj i j) := hq i j (Split.sub_le hF.1 h)
  have hj (i j : ↥U) (h : (Split.sub J).Adj i j) := hq i j (Split.sub_le hJ.1 h)
  have hr (i j : ↥U) (h : (Split.sub R).Adj i j) := hq i j (Split.sub_le hR.1 h)
  have hD' : 0 < D := lt_of_lt_of_le (by norm_num) hD
  have hγ : (0:ℝ) ≤ 1/2 := by norm_num
  obtain ⟨m⟩ := loom_mate hf hD' (weighted_of_ready hq hF hγ le_rfl)
  obtain ⟨I,_,l,r,hl,hr',hm⟩ := labels_of_mate hf m
  let _ : Fintype I := Fintype.ofInjective l l.injective
  obtain ⟨_,w,hw,hs⟩ := weighted_of_ready hq hJ hγ le_rfl
  have paths := lemma62 (Link.enlarge_cost a) (zero_lt_one.trans_le (le_max_left ..)) e
    (fun i j h => Split.sub_le hJ.1 h) hl hr' (fun i => Split.sub_le hF.1 (hm i))
    (fun i h => Finset.disjoint_left.mp hd₁ (hm i).1 h.1) hj (loom_gap hJ q hj)
    hw hs hd hD hdT hcomp hc hT hg
  obtain ⟨σ,Z,hσ,hcov⟩ := paths.1
  refine ⟨I,inferInstance,inferInstance,inferInstance,l.trans e,r.trans e,σ,Z,
    fun i => (hl _).mp ⟨i,rfl⟩,fun i => (hr' _).mp ⟨i,rfl⟩,?_,hcov,?_⟩
  · intro v
    constructor
    · intro hv
      let z : ↥U := ⟨v,hv⟩
      by_cases h : q z
      · obtain ⟨i,hi⟩ := (hr' _).mpr h
        exact .inr ⟨i,congrArg e hi⟩
      · obtain ⟨i,hi⟩ := (hl _).mpr h
        exact .inl ⟨i,congrArg e hi⟩
    · rintro (⟨i,rfl⟩|⟨i,rfl⟩)
      · exact (l i).property
      · exact (r i).property
  obtain ⟨_,w',hw',hs'⟩ := weighted_of_ready hq hR hγ le_rfl
  refine ⟨Split.sub R,inferInstance,w',2*D,E*T^2,by positivity,hscale,he,he',?_,
    loom_gap hR (fun i => ¬q i) (fun i j h => not_congr (hr i j h)),hw',hs'⟩
  intro i j hij
  have lift (u v : ↥U) (heq : s(i.val,j.val) = s(e u,e v)) : s(u,v) ∈ R := by
    have eq : s(i,j) = s(u,v) := by
      rcases Sym2.eq_iff.mp heq with ⟨hi,hj⟩|⟨hi,hj⟩
      · exact Sym2.eq_iff.mpr (.inl ⟨Subtype.ext hi,Subtype.ext hj⟩)
      · exact Sym2.eq_iff.mpr (.inr ⟨Subtype.ext hi,Subtype.ext hj⟩)
    rw [← eq]
    exact hij.1
  exact ⟨Split.sub_le hR.1 hij,
    fun z h => Finset.disjoint_left.mp hd₂ (hm z).1 (lift _ _ h),
    fun z _ h => Finset.disjoint_left.mp hd₃ (hσ z).1 (lift _ _ h)⟩

#print axioms loom_cover
end
end Erdos585.Weave
