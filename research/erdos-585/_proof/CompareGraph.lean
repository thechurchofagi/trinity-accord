/- Apache-2.0. A single comparison for all test functions. -/
import SignPattern
import WalkCoeff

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

omit p h [DecidableEq I] [DecidablePred right] in
theorem Host.flow (w : J → Bool) (f : V → ℝ) :
    load univ x y (divg G x y (signs a tag w)) f -
      load univ x y (run (stepCoeff G x y a tag n) w) f =
    ∑ i, grad x y f i * grad x y (run (totalCoeff G x y a tag n) w) i := by
  let z := divg G x y (signs a tag w)
  have hu := H.divergence (signs a tag w)
  rw [H.step_run a tag w z hu n,H.total_run a tag w z hu n]
  exact H.poisson n z f

theorem Host.comparison {Z : Type*} (c : Z → J → ℝ) (u : Z → ℝ)
    (hpass : ∀ w, (∀ z, |run c w z| ≤ u z) → Large x y (signs a tag w) (2^K) α)
    (L : (V → ℝ) → V → ℝ) (hl : Low x y (loss k r d D C) L)
    (P : Matrix I I ℝ) (hfix : ∀ f, P *ᵥ grad x y (L f) = grad x y (L f))
    (A : Fin 3 → (J → Bool) → Matrix I I ℝ)
    (ha : A 0 = firstForm a tag)
    (hb : A 1 = secondForm x y (fun v => (G.degree v:ℝ)) a tag)
    (hc : A 2 = thirdForm x y (totalCoeff G x y a tag n))
    (f : V → ℝ) : Comparison x y β ξ f (L f) (grad x y (L f)) (signs a tag)
      (run (totalCoeff G x y a tag n)) (fun i => press P (A i)) c u := by
  have sub : grad x y f - grad x y (L f) = grad x y (f - L f) := by
    funext i; simp only [grad,Pi.sub_apply]; ring
  have hv : vol univ x y (fun i => L f i - f i) = vol univ x y (f-L f) := by
    apply sum_congr rfl
    intro i _
    simp only [Pi.sub_apply]
    ring
  refine ⟨?_,?_,?_,?_⟩
  · rw [sub]; exact hl.split f
  · rw [sub,hv]; exact hl.high f
  · simp only [grad,en,dotProduct,sq]
  intro w
  have he (i : Fin 3) :
      form (press P (A i) w) (grad x y (L f)) = form (A i w) (grad x y (L f)) := by
    unfold form; rw [press_eval,hfix]
  refine ⟨?_,?_,?_,?_⟩
  · rw [he,ha]; exact first_eval a tag w _
  · rw [he,hb,sub,hv]
    exact second_eval x y (fun v => (G.degree v:ℝ)) a tag ℓ d β H.dpos H.lower H.vol_degree
      p.bound p.size (by linarith only [h.mix,Nat.cast_nonneg (α:=ℝ) ℓ]) w (grad x y (L f)) (f-L f)
  · rw [he,hc]
    apply third_eval x y _ β _ w (L f)
    intro v
    apply (H.total_power a tag ℓ p.bound p.size h.base n h.radius v).trans
    rw [div_le_iff₀ H.dpos]
    linarith only [h.mix]
  · intro hw
    exact H.high _ α R β ξ h.apos.le h.one h.box h.cut (fun i => by rw [signs_abs]; exact p.bound i)
      (hpass w hw) h.high (p.degree w) f (L f)

#print axioms Host.flow
#print axioms Host.comparison
end
end Erdos585.Bands
