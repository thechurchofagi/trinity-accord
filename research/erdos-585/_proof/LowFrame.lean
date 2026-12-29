/- Apache-2.0. Orthogonal projection and row bounds for the image of a
   linear map between two finite spaces of real-valued functions. -/
import Projection

open Finset Matrix
namespace Erdos585.Bands
variable {V I : Type*} (T : (V → ℝ) → (I → ℝ))
  (ht : ∀ f g (a : ℝ), T (f - a • g) = T f - a • T g)

include ht in
/-- On enlarging the support, subtract the old projection of the new basis
    image. Its residual is orthogonal to all previously allowed images. -/
private lemma project_supported [DecidableEq V] [Fintype I] (S : Finset V) (v : I → ℝ) :
    ∃ f : V → ℝ, (∀ b, b ∉ S → f b = 0) ∧
      ∀ g : V → ℝ, (∀ b, b ∉ S → g b = 0) →
        T f ⬝ᵥ T g = v ⬝ᵥ T g := by
  induction S using Finset.induction_on generalizing v with
  | empty =>
    refine ⟨0, fun _ _ => rfl, ?_⟩
    intro g hg
    have hg' : g = 0 := funext fun b => hg b (notMem_empty _)
    have hz : T g = 0 := by
      rw [hg']
      simpa using ht 0 0 1
    rw [hz, dotProduct_zero, dotProduct_zero]
  | @insert a S ha ih =>
    let e : V → ℝ := Pi.single a 1
    obtain ⟨f,hf,hp⟩ := ih v
    obtain ⟨d,hd,hq⟩ := ih (T e)
    let r := e - (1 : ℝ) • d
    have hra : r a = 1 := by simp [r,e,hd a ha]
    have hr (b : V) (hb : b ∉ insert a S) : r b = 0 := by
      rw [mem_insert,not_or] at hb
      simp [r,e,Pi.single_eq_of_ne hb.1,hd b hb.2]
    have horth (g : V → ℝ) (hg : ∀ b, b ∉ S → g b = 0) :
        T r ⬝ᵥ T g = 0 := by
      unfold r
      rw [ht, one_smul, sub_dotProduct, hq g hg, sub_self]
    let t := (T f ⬝ᵥ T r - v ⬝ᵥ T r) /
      (T r ⬝ᵥ T r)
    let F := f - t • r
    have hnew : T F ⬝ᵥ T r = v ⬝ᵥ T r := by
      by_cases hz : T r ⬝ᵥ T r = 0
      · rw [dotProduct_self_eq_zero.mp hz, dotProduct_zero, dotProduct_zero]
      unfold F t
      rw [ht,sub_dotProduct,smul_dotProduct,smul_eq_mul,
        div_mul_cancel₀ _ hz,sub_sub_cancel]
    have hold (g : V → ℝ) (hg : ∀ b, b ∉ S → g b = 0) :
        T F ⬝ᵥ T g = v ⬝ᵥ T g := by
      unfold F
      rw [ht,sub_dotProduct,smul_dotProduct,horth g hg,smul_zero,sub_zero,hp g hg]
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
      rw [ht g r (g a), dotProduct_sub, dotProduct_sub, dotProduct_smul,
        dotProduct_smul, hnew] at hm
      exact sub_left_inj.mp hm

include ht in
/-- The projection onto the image fixes every image vector, and each row
    of the projection is itself in the image. -/
private lemma image_projection [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I] :
    ∃ P : Matrix I I ℝ, Pᵀ = P ∧ (∀ i, ∃ f : V → ℝ, P i = T f) ∧
      (∀ f : V → ℝ, P *ᵥ T f = T f) := by
  have h (i : I) : ∃ f : V → ℝ, ∀ g, T f ⬝ᵥ T g = T g i := by
    obtain ⟨f,_,hp⟩ := project_supported T ht univ (Pi.single i 1)
    refine ⟨f, fun g => ?_⟩
    rw [hp g (by simp),single_one_dotProduct]
  choose f hf using h
  refine ⟨Matrix.of fun i => T (f i), ?_, fun i => ⟨f i,rfl⟩, ?_⟩
  · ext i j
    change T (f j) i = T (f i) j
    rw [← hf i (f j), ← hf j (f i), dotProduct_comm]
  · intro g
    funext i
    exact hf i g

/-- If every coordinate of an image vector has squared magnitude at most
    ρ times its total energy, the orthogonal projection onto the image
    has row energies at most ρ and does not increase energy. -/
theorem low_frame {V I : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    (T : (V → ℝ) → (I → ℝ))
    (ht : ∀ f g (a : ℝ), T (f - a • g) = T f - a • T g)
    (ρ : ℝ) (hρ : 0 ≤ ρ)
    (hs : ∀ f i, (T f i)^2 ≤ ρ * (T f ⬝ᵥ T f)) :
    ∃ P : Matrix I I ℝ, Pᵀ = P ∧ (∀ i, ∃ f, P i = T f) ∧
      (∀ f, P *ᵥ T f = T f) ∧ (∀ i, ∑ r, (P i r)^2 ≤ ρ) ∧
      (∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) := by
  obtain ⟨P, hP, hg, hp⟩ := image_projection T ht
  have hfix (i : I) : P *ᵥ P i = P i := by
    obtain ⟨f,hf⟩ := hg i
    rw [hf,hp]
  refine ⟨P, hP, hg, hp, ?_, ?_⟩
  · intro i
    have hh : P i ⬝ᵥ P i = P i i := congrFun (hfix i) i
    obtain ⟨f,hf⟩ := hg i
    have hl := hs f i
    rw [← hf, hh] at hl
    simp only [sq]
    change P i ⬝ᵥ P i ≤ ρ
    rw [hh]
    by_contra! h
    exact (not_lt.mpr hl) (by rw [sq]; exact mul_lt_mul_of_pos_right h (lt_of_le_of_lt hρ h))
  · intro v
    have hid : P *ᵥ (P *ᵥ v) = P *ᵥ v := by
      funext i
      change P i ⬝ᵥ (P *ᵥ v) = P i ⬝ᵥ v
      rw [dotProduct_mulVec, ← mulVec_transpose, hP, hfix]
    have hprod := dotProduct_transpose_mulVec P (P *ᵥ v) v
    rw [hP, hid] at hprod
    have hn : 0 ≤ (v - P *ᵥ v) ⬝ᵥ (v - P *ᵥ v) :=
      sum_nonneg fun _ _ => mul_self_nonneg _
    rw [sub_dotProduct, dotProduct_sub, dotProduct_sub, dotProduct_comm (P *ᵥ v) v] at hn
    simp only [sq]
    change (P *ᵥ v) ⬝ᵥ (P *ᵥ v) ≤ v ⬝ᵥ v
    linarith only [hn, hprod]

#print axioms low_frame
end Erdos585.Bands
