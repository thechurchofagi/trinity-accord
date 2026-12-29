/- Apache-2.0. Joint control of linear tests and local homogeneous matrix tests. -/
import LocalChange
import FlipMoment
import JointChoice
import Chaos

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section
variable {I J L R Z : Type*} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]
    [Fintype L] [Fintype R] [Fintype Z] [DecidableEq Z]

/-- Local quadratic variations can be estimated separately on each patch.
The two incidence bounds allow overlap between patches. -/
def LocalControl (M : (J → Bool) → Matrix I I ℝ) (Z : Type*) [Fintype Z] [DecidableEq Z]
    (ρ : ℝ) : Prop :=
  ∃ (S : J → Finset Z) (U : (J → Bool) → J → Z → Matrix I I ℝ)
      (W : Z → (I → ℝ) → ℝ) (a b : ℕ) (δ : ℝ),
    0 ≤ δ ∧ (a:ℝ) * b * δ ≤ ρ ∧
    (∀ w j, delta M w j = ∑ z ∈ S j, U w j z) ∧
    (∀ j, (S j).card ≤ a) ∧
    (∀ z, (univ.filter (fun j => z ∈ S j)).card ≤ b) ∧
    (∀ z v, 0 ≤ W z v) ∧ (∀ v, ∑ z, W z v ≤ v ⬝ᵥ v) ∧
    (∀ w j z, z ∈ S j → ∀ v, (U w j z *ᵥ v) ⬝ᵥ (U w j z *ᵥ v) ≤ δ * W z v)

def Pure (M : (J → Bool) → Matrix I I ℝ) : Prop :=
  (∃ A, M = series A) ∨ (∃ A, (∀ j, A j j = 0) ∧ M = chaos A)

omit [DecidableEq I] [Fintype I] in
theorem Pure.identity {M : (J → Bool) → Matrix I I ℝ} (h : Pure M) :
    ∃ d : ℝ, 1 ≤ d ∧ ∀ w, ∑ j, delta M w j = d • M w := by
  rcases h with ⟨A,rfl⟩ | ⟨A,ha,rfl⟩
  · refine ⟨1,le_rfl,fun w => ?_⟩
    unfold delta
    rw [← Finset.smul_sum,linear_flip,smul_smul]
    norm_num
  · refine ⟨2,by norm_num,fun w => ?_⟩
    unfold delta
    rw [← Finset.smul_sum,chaos_flip A ha,smul_smul]
    norm_num

/-- One word for all linear scalar tests, linear matrices, and centered squares
of linear forms with deterministic matrix coefficients. -/
theorem joint_local (M : L → (J → Bool) → Matrix I I ℝ) (c : R → J → ℝ)
    (k : L → ℕ) (p : R → ℕ) (ρ ε : L → ℝ) (b : R → ℝ)
    (he : ∀ l, 0 < ε l) (hb : ∀ r, 0 < b r)
    (hs : ∀ l w, (M l w)ᵀ = M l w) (hp : ∀ l, Pure (M l))
    (hl : ∀ l, LocalControl (M l) Z (ρ l))
    (hbudget : BudgetMany (Fintype.card I) c k p ρ ε b) :
    ∃ w, (∀ l, ∀ v : I → ℝ, |v ⬝ᵥ (M l w *ᵥ v)| ≤ ε l * (v ⬝ᵥ v)) ∧
      (∀ r, |∑ j, sgn w j * c r j| ≤ b r) := by
  apply joint_choice M c k p ρ ε b he hb hs _ hbudget
  intro l
  obtain ⟨d,hd,hm⟩ := (hp l).identity
  obtain ⟨S,U,W,a,n,t,ht,hρ,hu,ha,hn,hw,hw',hv⟩ := hl l
  refine flip_moment (M l) (hs l) d (ρ l) hd (le_trans (by positivity) hρ) hm ?_ _
  intro w v
  apply (local_change _ _ S a n t ht (hu w) ha hn W hw hw' (hv w) v).trans
  exact mul_le_mul_of_nonneg_right hρ (sum_nonneg fun _ _ => mul_self_nonneg _)

#print axioms Pure.identity
#print axioms joint_local
end
end Erdos585.Rademacher
