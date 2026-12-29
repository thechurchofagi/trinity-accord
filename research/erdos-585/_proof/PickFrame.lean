/- Apache-2.0. Simultaneous ambient edge-coordinate bounds for a prescribed
   invertible band. The pointwise estimate follows SampleProjector. -/
import PickMask
import DropBCut
import PickNested

namespace Erdos585.Pick
open Common Bands Finset Matrix Energy SimpleGraph Link
section
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T : ℝ} {g s : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V}
    {F : (V → ℝ) → V → ℝ}

def X (H : SimpleGraph V) [DecidableRel H.Adj] (x : Sym2 V → V) (i : ↥H.edgeFinset) :=
  x i.val

lemma ambient_eq (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) (U : Finset V) (f : V → ℝ) :
    let v := grad (X H x) (X H y) f
    v ⬝ᵥ v = massEn H f ∧ v ⬝ᵥ (mat (X H x) (X H y) 0 U *ᵥ v) = zoneMass H U f ∧
    v ⬝ᵥ (mat (X H x) (X H y) 1 U *ᵥ v) = en (inside H.edgeFinset x y U) x y f := by
  intro v
  refine ⟨?_,?_,?_⟩
  · rw [massEn,Weave.drop_oriented he (fun i j => (f i-f j)^2),
      eq_div_iff (by norm_num : (2:ℝ) ≠ 0),dotProduct,sum_mul,← sum_attach H.edgeFinset,
      attach_eq_univ]
    exact sum_congr rfl fun i _ => by simp only [v,grad,X]; ring
  · rw [zoneMass,Weave.drop_oriented he (fun i j => bit U j*(f i-f j)^2),
      ← sum_attach H.edgeFinset,attach_eq_univ,dotProduct]
    apply sum_congr rfl
    intro i _
    simp only [mat,mulVec_diagonal,mask,ite_true,v,grad,X]
    ring
  · rw [en,inside,sum_filter,← sum_attach H.edgeFinset,attach_eq_univ,dotProduct]
    apply sum_congr rfl
    intro i _
    by_cases a : x i.val ∈ U <;> by_cases b : y i.val ∈ U <;>
      simp [mat,mulVec_diagonal,mask,v,grad,X,bit,a,b,sq]
end

section
variable {V I B : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

variable (H : Host G x y right b k r d D C)
include H

omit [DecidablePred right] [DecidableEq V] in
private lemma chosen_nonneg : 0 ≤ sampleLoss k r d D C := by
  have hr : 0 < r := zero_lt_one.trans_le H.rmin
  have hd := H.dpos
  have hD := H.Dpos
  have hC := H.cpos
  unfold sampleLoss
  positivity

private lemma chosen_point (g w : V → ℝ)
    (he : (normAdj G ^ k) *ᵥ w = scale G g)
    (hw : w ⬝ᵥ w ≤ (144:ℝ)^k * (C * en univ x y g)) (v : V) :
    (g v)^2 ≤ (4*r*D*(1/d)^2)^k * (144:ℝ)^k * C / d * en univ x y g := by
  have hd := H.dpos
  have hD := H.Dpos
  have hr := zero_lt_one.trans_le H.rmin
  obtain ⟨hs,hz,hm⟩ := norm_adj_bounded G d hd H.lower
  have ha := walk_decay G (normAdj G) k r D (1/d) hr.le hD (by positivity) H.orient
    H.upper hs hz hm w v
  rw [he,scale] at ha
  simp only [mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)] at ha
  rw [div_mul_eq_mul_div,le_div_iff₀ hd,mul_comm (g v ^ 2)]
  exact (mul_le_mul_of_nonneg_right (H.lower v) (sq_nonneg _)).trans
    (ha.trans ((mul_le_mul_of_nonneg_left hw (by positivity)).trans_eq (by ring)))

/-- A single edge-coordinate projector for every function in the band. -/
private theorem chosen_projector [DecidableEq I] {L : (V → ℝ) → V → ℝ}
    (hL : InvertibleBand G L) :
    ∃ P : Matrix I I ℝ, (∀ f, P *ᵥ grad x y (L f) = grad x y (L f)) ∧
      (∀ i, ∑ t, (P i t)^2 ≤ sampleLoss k r d D C) ∧
      (∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) := by
  obtain ⟨h,hinv⟩ := hL
  have hedge (f : V → ℝ) (i : I) : (grad x y (L f) i)^2 ≤
      sampleLoss k r d D C * en univ x y (L f) := by
    obtain ⟨a,ha⟩ := H.gap (L f)
    let g := fun v => L f v - a
    obtain ⟨w,hw,hn⟩ := hinv k f a
    have he : en univ x y g = en univ x y (L f) := by
      apply sum_congr rfl
      intro e _
      simp only [g]
      ring
    have hvol : scale G g ⬝ᵥ scale G g ≤ C * en univ x y g := by
      rw [← (H.norm g).1,he]; exact ha
    have hb := chosen_point H g w hw (hn.trans (mul_le_mul_of_nonneg_left hvol (by positivity)))
    have hi : grad x y (L f) i = g (x i) - g (y i) := by
      simp only [grad,g]
      ring
    rw [hi,← he]
    unfold sampleLoss
    linarith only [hb (x i),hb (y i),sq_nonneg (g (x i)+g (y i))]

  let T := fun f => grad x y (L f)
  have ht (f g : V → ℝ) (a : ℝ) : T (f-a • g) = T f - a • T g := by
    funext i
    simp only [T,grad,h.lin,Pi.sub_apply,Pi.smul_apply,smul_eq_mul]
    ring
  have he (f : V → ℝ) : en univ x y (L f) = T f ⬝ᵥ T f := by
    simp only [en,T,grad,dotProduct,sq]
  obtain ⟨P,hp⟩ := low_frame T ht _ (chosen_nonneg H) (fun f i => by rw [← he]; exact hedge f i)
  exact ⟨P,hp.2.2⟩

end

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T : ℝ} {g s : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V}
    {F : (V → ℝ) → V → ℝ}

omit [DecidableEq V] in
lemma ambient_index (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) :
    (∀ i, H.Adj (X H x i) (X H y i)) ∧
      Function.Injective (fun i => (X H x i,X H y i)) := by
  constructor
  · intro i
    rw [← H.mem_edgeSet,X,X,he _ i.property]
    exact mem_edgeFinset.mp i.property
  · intro i j h
    obtain ⟨hx,hy⟩ := Prod.mk.inj h
    exact Subtype.ext ((he _ i.property).symm.trans ((congrArg₂ Sym2.mk hx hy).trans
      (he _ j.property)))

lemma ambient_frame (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 1 ≤ C) (ht : 1 ≤ T)
    (hs : C*T^2 ≤ ((2:ℝ)^s)^3) (hg : 2*(16*s)+2 ≤ g)
    (hsize : ∀ m : ℕ, (m : ℝ) ≤ Real.exp T → 8*(m*m) ≤ 2^(2^(s+4)))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬ p (x i) ∧ p (y i))
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (hF : InvertibleBand H F) :
    ∃ P : Matrix (↥H.edgeFinset) (↥H.edgeFinset) ℝ,
      8*Fintype.card ↥H.edgeFinset ≤ 2^(2^(s+4)) ∧
      (∀ f, P *ᵥ grad (X H x) (X H y) (F f) = grad (X H x) (X H y) (F f)) ∧
      (∀ i, ∑ t, (P i t)^2 ≤ 4/((2:ℝ)^s)^13) ∧
      (∀ v, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) := by
  obtain ⟨q,_,hq,hgap⟩ := a.2.2.1
  have hga := (gap_links_iff H p hb x y he).mpr (Weave.gap_recolour hq hb hgap)
  have hgp : Poincare univ (X H x) (X H y) (C*T^2) := by
    intro f
    obtain ⟨z,hz⟩ := hga f
    rw [vol,en,← sum_attach H.edgeFinset,← sum_attach H.edgeFinset
      (fun i => (f (x i)-f (y i))^2),attach_eq_univ] at hz
    exact ⟨z,hz⟩
  have hindex (i : ↥H.edgeFinset) : s(X H x i,X H y i) = i.val := he _ i.property
  have hD : 20000*(1:ℝ) ≤ 2*d := by
    have hd' := (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 14 ≤ 400)).trans hd
    linarith only [hd']
  have hpos : 0 < d := by linarith only [hD]
  have hc' : 0 ≤ C*T^2 := zero_le_one.trans (one_le_mul_of_one_le_of_one_le hc (one_le_pow₀ ht))
  have host : Host H (X H x) (X H y) p (fun _ v => v) (16*s) 1 (2*d/3) (2*d) (C*T^2) := by
    refine ⟨?_,?_,fun i => hp _ i.property,le_rfl,by positivity,by positivity,?_,?_,?_,?_,hc',hgp⟩
    · intro v w
      constructor
      · intro h
        exact ⟨⟨s(v,w),mem_edgeFinset.mpr (H.mem_edgeSet.mpr h)⟩,he _
          (mem_edgeFinset.mpr (H.mem_edgeSet.mpr h))⟩
      · rintro ⟨i,hi⟩
        rw [← H.mem_edgeSet,← hi,hindex]
        exact mem_edgeFinset.mp i.property
    · exact fun i j h => Subtype.ext ((hindex i).symm.trans (h.trans (hindex j)))
    · intro v
      linarith only [(pool_degrees a hd v).1,hpos]
    · intro v
      linarith only [(pool_degrees a hd v).2,hpos]
    · intro v _ c
      have h : ((H.neighborFinset v).filter (fun i => i = c)) ⊆ {c} :=
        fun _ hi => mem_singleton.mpr (mem_filter.mp hi).2
      exact (Nat.cast_le.mpr (card_le_card h)).trans (by simp)
    · intro v _ z hz hlen
      exact ((a.2.1 v z hz).not_ge (hlen.trans hg)).elim
  obtain ⟨P,hfix,hrow,hcon⟩ := chosen_projector host hF
  have hsmall := sampleLoss_le (by linarith only [hD]) le_rfl hD hc' hs
  refine ⟨P,?_,hfix,fun i => (hrow i).trans hsmall,hcon⟩
  apply le_trans _ (hsize _ a.1)
  apply Nat.mul_le_mul_left
  simpa only [Fintype.card_prod] using Fintype.card_le_of_injective _ (ambient_index he).2

#print axioms ambient_index
#print axioms ambient_eq
#print axioms ambient_frame
end
end Erdos585.Pick
