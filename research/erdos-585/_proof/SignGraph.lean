/- Apache-2.0. From an arbitrary edge subset to one simultaneous signing. -/
import MatTests
import ScalarTests
import CompareGraph
import BuildPattern

namespace Erdos585.Bands
open Energy Rademacher Finset SimpleGraph Matrix
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    [DecidableEq B] [Fintype J] [DecidableEq J]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k ℓ N n K t : ℕ} {r d D C β η ξ α R : ℝ}
    {a : I → ℝ} {tag : I → J} {F : Finset I}
variable (H : Host G x y right b k r d D C) (p : Pattern x y b F a tag ℓ β)
    (h : Plan I V k ℓ N n K t r d D C β η ξ α R)
include H p h

omit H h [Fintype V] [Fintype J] [DecidableEq I] in
lemma Pattern.restrict (w : J → Bool) (v : V) :
    |∑ i∈F.filter (fun i => x i = v ∨ y i = v), signs a tag w i| ≤
      β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ) := by
  apply le_trans _ (p.degree w v)
  apply le_of_eq
  apply congrArg abs
  apply sum_subset (filter_subset_filter _ (subset_univ F))
  intro i hi hni
  have h0 : i ∉ F := fun hi' => hni (mem_filter.mpr ⟨hi',(mem_filter.mp hi).2⟩)
  simp [signs,p.zero i h0]

theorem Host.sign_pattern :
    ∃ w, Simultaneous x y F (blockOf x y b) (4*β+8*ξ) (100*β) (signs a tag w) ∧
      ∀ v, |∑ i∈F.filter (fun i => x i = v ∨ y i = v), signs a tag w i| ≤
        β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ) := by
  obtain ⟨L,P,hL,_,_,hfix,hP,hc⟩ := H.low_projector
  obtain ⟨hpos,hvar,hcount⟩ := H.scalar p h
  have hm := H.mat_tests p h P hP hc
  let A := mats G x y a tag n
  let ρ := (↑(4*ℓ*N*(N+1)^n : ℕ) : ℝ) * (↑(4*N*(N+1)^n : ℕ) : ℝ) *
        ((2+(n:ℝ)^2)^2 * loss k r d D C)
  refine three_tests (Z:=I) x y F (blockOf x y b) C β η ξ
    (signs a tag) (fun w => divg G x y (signs a tag w))
    (run (totalCoeff G x y a tag n)) (run (stepCoeff G x y a tag n))
    (fun i => press P (A i)) (tests G x y a tag n K) (lim x y K η α) (fun _ => K)
    (ord x y K t) (fun _ => ρ) h.bpos h.epos.le h.eb h.ec h.xpos H.gap
    ?_ (H.div_bound p) ?_ ?_ ?_ ?_ hpos (fun i => (hm i).1) (fun i => (hm i).2.1)
    (fun i => (hm i).2.2) ?_
  · intro w
    exact ⟨fun i hi => (signs_abs a tag w i).trans (p.one i hi),
      fun i hi => by simp [signs,p.zero i hi],p.block w,p.restrict w⟩
  · intro w f
    rw [← H.divergence]
    apply sum_subset (subset_univ F)
    intro i _ hi
    simp [signs,p.zero i hi]
  · exact fun w f => H.flow w f
  · exact fun w hw => (Host.scalar_pass (G:=G) (a:=a) (tag:=tag) (n:=n)
      (x:=x) (y:=y) (K:=K) (α:=α) (η:=η) w hw).1
  · intro f
    refine ⟨L f,grad x y (L f), H.comparison p h _ _ ?_ L hL P hfix A rfl rfl rfl f⟩
    exact fun w hw => (Host.scalar_pass w hw).2
  · have hp := h.bpos
    have hn := H.nonneg
    refine scale_budget _ _ _ _ _ _ _ ?_ hpos ?_ (fun _ => h.dim) ?_ hcount hvar
    · intro i; unfold width; split <;> positivity
    · intro i; dsimp [ρ]; positivity
    · intro i
      apply h.localCost.trans
      apply pow_le_pow_left₀ (by positivity)
      unfold width
      split
      · nlinarith only [h.bone,hp]
      · exact le_rfl

omit p h in
theorem Host.sign_subset (F : Finset I) (q : ℕ)
    (hb : 1/(2:ℝ)^q+3/d ≤ β)
    (plan : Plan I V k (2*2^q) N n K t r d D C β η ξ α R) :
    ∃ σ, Simultaneous x y F (blockOf x y b) (4*β+8*ξ) (100*β) σ ∧
      ∀ v, |∑ i∈F.filter (fun i => x i = v ∨ y i = v), σ i| ≤
        β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ) := by
  obtain ⟨a',t',p'⟩ := H.build_pattern F q hb
  obtain ⟨w,hw⟩ := H.sign_pattern p' plan
  exact ⟨signs a' t' w,hw⟩

#print axioms Host.sign_pattern
#print axioms Host.sign_subset
end
end Erdos585.Bands
