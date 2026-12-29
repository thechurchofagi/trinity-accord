/- Apache-2.0. Orthogonal projection onto the gradients of a finite incidence system. -/
import Transfer
import Frame

open Finset Matrix
namespace Erdos585.Rademacher
open Energy
variable {V I : Type*} (x y : I → V)

private lemma grad_sub_smul (f g : V → ℝ) (t : ℝ) :
    grad x y (f - t • g) = grad x y f - t • grad x y g := by
  funext i
  simp only [grad, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
  ring

/-- On enlarging the support, subtract the old projection of the new basis
    gradient. Its residual is orthogonal to all previously allowed gradients. -/
private lemma project_supported [DecidableEq V] [Fintype I] (S : Finset V) (v : I → ℝ) :
    ∃ f : V → ℝ, (∀ b, b ∉ S → f b = 0) ∧
      ∀ g : V → ℝ, (∀ b, b ∉ S → g b = 0) →
        grad x y f ⬝ᵥ grad x y g = v ⬝ᵥ grad x y g := by
  induction S using Finset.induction_on generalizing v with
  | empty =>
    refine ⟨0, fun _ _ => rfl, ?_⟩
    intro g hg
    have hz : grad x y g = 0 := by
      funext i
      simp [grad,hg _ (notMem_empty _)]
    rw [hz, dotProduct_zero, dotProduct_zero]
  | @insert a S ha ih =>
    let e : V → ℝ := Pi.single a 1
    obtain ⟨f,hf,hp⟩ := ih v
    obtain ⟨d,hd,hq⟩ := ih (grad x y e)
    let r := e - (1 : ℝ) • d
    have hra : r a = 1 := by simp [r,e,hd a ha]
    have hr (b : V) (hb : b ∉ insert a S) : r b = 0 := by
      rw [mem_insert,not_or] at hb
      simp [r,e,Pi.single_eq_of_ne hb.1,hd b hb.2]
    have horth (g : V → ℝ) (hg : ∀ b, b ∉ S → g b = 0) :
        grad x y r ⬝ᵥ grad x y g = 0 := by
      unfold r
      rw [grad_sub_smul, one_smul, sub_dotProduct, hq g hg, sub_self]
    let t := (grad x y f ⬝ᵥ grad x y r - v ⬝ᵥ grad x y r) /
      (grad x y r ⬝ᵥ grad x y r)
    let F := f - t • r
    have hnew : grad x y F ⬝ᵥ grad x y r = v ⬝ᵥ grad x y r := by
      by_cases hz : grad x y r ⬝ᵥ grad x y r = 0
      · rw [dotProduct_self_eq_zero.mp hz, dotProduct_zero, dotProduct_zero]
      unfold F t
      rw [grad_sub_smul,sub_dotProduct,smul_dotProduct,smul_eq_mul,
        div_mul_cancel₀ _ hz,sub_sub_cancel]
    have hold (g : V → ℝ) (hg : ∀ b, b ∉ S → g b = 0) :
        grad x y F ⬝ᵥ grad x y g = v ⬝ᵥ grad x y g := by
      unfold F
      rw [grad_sub_smul,sub_dotProduct,smul_dotProduct,horth g hg,smul_zero,sub_zero,hp g hg]
    refine ⟨F, ?_, ?_⟩
    · intro b hb
      have hb' : b ∉ S := fun h => hb (mem_insert_of_mem h)
      simp [F,hf b hb',hr b hb]
    · intro g hg
      have hs : ∀ b, b ∉ S → (g - g a • r) b = 0 := by
        intro b hb
        by_cases h : b = a
        · simp [h,hra]
        have h' : b ∉ insert a S := by simp [h,hb]
        simp [hg b h',hr b h']
      have hm := hold _ hs
      rw [grad_sub_smul x y g r (g a), dotProduct_sub, dotProduct_sub, dotProduct_smul,
        dotProduct_smul, hnew] at hm
      exact sub_left_inj.mp hm

/-- The projection exists for all endpoint maps, including disconnected systems
    and repeated edges. Its rows are gradients, and it fixes every gradient. -/
theorem gradient_projection [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I] :
    ∃ P : Matrix I I ℝ, Pᵀ = P ∧ (∀ i, ∃ f : V → ℝ, P i = grad x y f) ∧
      (∀ f : V → ℝ, P *ᵥ grad x y f = grad x y f) := by
  have h (i : I) : ∃ f : V → ℝ, ∀ g, grad x y f ⬝ᵥ grad x y g = grad x y g i := by
    obtain ⟨f,_,hp⟩ := project_supported x y univ (Pi.single i 1)
    refine ⟨f, fun g => ?_⟩
    rw [hp g (by simp),single_one_dotProduct]
  choose f hf using h
  refine ⟨Matrix.of fun i => grad x y (f i), ?_, fun i => ⟨f i,rfl⟩, ?_⟩
  · ext i j
    change grad x y (f j) i = grad x y (f i) j
    rw [← hf i (f j), ← hf j (f i), dotProduct_comm]
  · intro g
    funext i
    exact hf i g

#print axioms gradient_projection
end Erdos585.Rademacher
