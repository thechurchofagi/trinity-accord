/- Apache-2.0. Weighted orthogonal approximation on the sampled vertices. -/
import SampleForm

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
  {G : SimpleGraph V} [DecidableRel G.Adj] {S X : Finset V}
  {right : V → Prop} [DecidablePred right] {C D : ℝ}

section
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
end
omit [DecidableEq V] in
lemma scale_pair (G : SimpleGraph V) [DecidableRel G.Adj] (f g : V → ℝ) :
    scale G f ⬝ᵥ scale G g = ∑ v, (G.degree v:ℝ) * f v * g v := by
  apply sum_congr rfl
  intro i _
  unfold scale
  rw [mul_mul_mul_comm, Real.mul_self_sqrt (by positivity),mul_assoc]

theorem sample_projection (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V)
    (q : V → ℝ) (hq : ∀ i, 0 ≤ q i) (L : (V → ℝ) → V → ℝ)
    (hl : ∀ f g (a:ℝ), L (f - a • g) = L f - a • L g) (f : V → ℝ) :
    ∃ a, ∀ b, scale G (liftH q S (f - L a)) ⬝ᵥ scale G (L b) = 0 := by
  let d := fun i => (G.degree i:ℝ) * bit S i * q i
  let K := fun (h : V → ℝ) i => Real.sqrt (d i) * h i
  have hc (g h : V → ℝ) (t : ℝ) : K (g-t • h) = K g - t • K h := by
    funext i; simp only [K,Pi.sub_apply,Pi.smul_apply,smul_eq_mul]; ring
  let T := fun h => K (L h)
  have ht (g h : V → ℝ) (t : ℝ) : T (g-t • h) = T g - t • T h := by
    unfold T; rw [hl,hc]
  obtain ⟨a,_,ha⟩ := project_supported T ht univ (K f)
  refine ⟨a,fun b => ?_⟩
  have hh : K (f - L a) ⬝ᵥ T b = 0 := by
    have hx := hc f (L a) 1
    rw [one_smul,one_smul] at hx
    rw [hx, sub_dotProduct, ← ha b (by simp)]
    exact sub_self _
  rw [scale_pair, ← hh]
  apply sum_congr rfl
  intro i _
  have hd : 0 ≤ d i :=
    mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (by unfold bit; split <;> norm_num)) (hq i)
  unfold T K
  rw [mul_mul_mul_comm (Real.sqrt _) _ (Real.sqrt _),Real.mul_self_sqrt hd]
  unfold d liftH
  ring

#print axioms sample_projection
end
end Erdos585.Common
