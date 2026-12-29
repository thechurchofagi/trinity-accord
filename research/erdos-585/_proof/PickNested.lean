/- Apache-2.0. The cut condition is invariant under graph isomorphism.
   In particular the nested selection can be flattened in one step. -/
import PickCutBase

namespace Erdos585.Weave
open Energy Common SimpleGraph Finset Separate
noncomputable section
variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
    {d : ℝ}

theorem cut_transport (G : SimpleGraph W) [DecidableRel G.Adj]
    (H : SimpleGraph V) [DecidableRel H.Adj] (e : W ≃ V)
    (he : ∀ i j, G.Adj i j ↔ H.Adj (e i) (e j))
    (h : CutOK G d) : CutOK H d := by
  intro p inst x y hx hp S _
  let q (i : W) := p (e i)
  let _ : DecidablePred q := fun _ => inferInstanceAs (Decidable (p _))
  let m := Sym2.map e
  have hinj : Function.Injective m := Sym2.map.injective e.injective
  have hm (i : Sym2 W) : i ∈ G.edgeFinset ↔ m i ∈ H.edgeFinset := by
    induction i using Sym2.inductionOn with
    | _ a b => simp [m,he]
  have hedge : G.edgeFinset.image m = H.edgeFinset := by
    ext i
    induction i using Sym2.inductionOn with
    | _ a b =>
      obtain ⟨a,rfl⟩ := e.surjective a
      obtain ⟨b,rfl⟩ := e.surjective b
      exact ⟨fun hi => by obtain ⟨z,hz,hz'⟩ := mem_image.mp hi; rw [← hz']; exact (hm z).mp hz,
        fun hi => mem_image.mpr ⟨s(a,b),(hm _).mpr hi,rfl⟩⟩
  let x' i := e.symm (x (m i))
  let y' i := e.symm (y (m i))
  have hx' (i) (hi : i ∈ G.edgeFinset) : s(x' i,y' i) = i := by
    apply hinj
    change s(e (x' i),e (y' i)) = m i
    simpa only [x',y',Equiv.apply_symm_apply] using hx (m i) ((hm i).mp hi)
  have hp' (i) (hi : i ∈ G.edgeFinset) : ¬q (x' i) ∧ q (y' i) := by
    simpa only [q,x',y',Equiv.apply_symm_apply] using hp (m i) ((hm i).mp hi)
  let R := S.image e.symm
  have hs : (∑ v ∈ R, side q v) = ∑ v ∈ S, side p v := by
    rw [show R = S.image e.symm from rfl,sum_image e.symm.injective.injOn]
    simp [side,q]
  have hbit (i : V) : bit R (e.symm i) = bit S i := by simp [R,bit]
  have hR := h q x' y' hx' hp' R (subset_univ _)
  rw [hs] at hR
  rw [flow,cut,← hedge,sum_image hinj.injOn,sum_image hinj.injOn]
  simpa only [flow,cut,x',y',hbit] using hR

omit [Fintype V] in
theorem cut_next (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V)
    (J : Finset ↥A)
    (h : CutOK ((H.induce (↑A : Set V)).induce (↑J : Set ↥A)) d) :
    CutOK (H.induce (↑(J.image Subtype.val) : Set V)) d := by
  let U := J.image Subtype.val
  let f (i : ↥J) : ↥U := ⟨i.val.val,mem_image_of_mem _ i.property⟩
  have hf : Function.Bijective f := by
    constructor
    · intro i j h
      exact Subtype.ext (Subtype.ext (congrArg (fun z : ↥U => z.val) h))
    · intro j
      obtain ⟨i,hi,he⟩ := mem_image.mp j.property
      exact ⟨⟨i,hi⟩,Subtype.ext he⟩
  exact cut_transport ((H.induce (↑A : Set V)).induce (↑J : Set ↥A))
    (H.induce (↑U : Set V)) (Equiv.ofBijective f hf) (fun _ _ => Iff.rfl) h

theorem gap_recolour {H : SimpleGraph V} [DecidableRel H.Adj]
    {p q : V → Prop} [DecidablePred p] [DecidablePred q] {c : ℝ}
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hq : ∀ i j, H.Adj i j → (q i ↔ ¬q j)) (h : Gap H p c) : Gap H q c := by
  intro f
  obtain ⟨a,ha⟩ := h f
  refine ⟨a,?_⟩
  have he := (energy_twice H p hb f).symm.trans (energy_twice H q hq f)
  rw [← mul_left_cancel₀ (by norm_num : (2:ℝ) ≠ 0) he]
  exact ha

omit [Fintype V] in
theorem gap_cut_next (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V)
    (J : Finset ↥A) (p : V → Prop) [DecidablePred p] {c : ℝ}
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hg : Gap ((H.induce (↑A : Set V)).induce (↑J : Set ↥A))
      (fun i => p i.val.val) c)
    (h : CutOK ((H.induce (↑A : Set V)).induce (↑J : Set ↥A)) d) :
    Gap (H.induce (↑(J.image Subtype.val) : Set V)) (fun i => p i.val) c ∧
    CutOK (H.induce (↑(J.image Subtype.val) : Set V)) d := by
  obtain ⟨q,_,hq,hh⟩ := Extra.gap_next H A J (fun i => p i.val) (fun _ _ => hb _ _) hg
  exact ⟨gap_recolour hq (fun _ _ => hb _ _) hh, cut_next H A J h⟩

#print axioms cut_transport
#print axioms cut_next
#print axioms gap_recolour
#print axioms gap_cut_next
end
end Erdos585.Weave
