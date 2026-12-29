/- Apache-2.0. Variance bounds for signing pairs of projected edges. -/
import Rademacher
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.DotProduct

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section
variable {I : Type*} [Fintype I] [DecidableEq I]

def atom (P : Matrix I I ℝ) (F : Finset I) (a : I→ℝ) (t:I→I) (j:I) : Matrix I I ℝ :=
  Matrix.of fun r s => ∑ i ∈ F.filter (fun i=> t i=j), a i * P i r * P i s

def route (P : Matrix I I ℝ) (F : Finset I) (a : I→ℝ) (t:I→I) (r j:I) : ℝ :=
  ∑ i∈F.filter (fun i=>t i=j), a i * P i r

lemma pair_variance (F : Finset I) (a : I→ℝ) (t:I→I)
    (ha : ∀i∈F, |a i|=1) (hp : ∀ j, (F.filter (fun i => t i=j)).card ≤ 2)
    (g : I → ℝ) :
    (∑ j, (∑ i ∈ F.filter (fun i => t i=j), a i * g i)^2) ≤ 2 * ∑ i ∈ F, (g i)^2 := by
  rw [← sum_fiberwise F t (fun i => (g i)^2), mul_sum]
  apply sum_le_sum
  intro j _
  apply (sum_mul_sq_le_sq_mul_sq _ a g).trans
  apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => sq_nonneg _)
  calc
    _ = ∑ _i ∈ F.filter (fun i => t i=j), (1:ℝ) := by
      apply sum_congr rfl
      intro i hi
      rw [← sq_abs, ha i (mem_filter.mp hi).1, one_pow]
    _ ≤ 2 := by
      rw [sum_const, nsmul_eq_mul, mul_one]
      exact_mod_cast hp j

theorem route_variance (P : Matrix I I ℝ) (F : Finset I) (a : I→ℝ) (t:I→I) (ρ : ℝ)
    (ha : ∀i∈F, |a i|=1) (hp : ∀ j, (F.filter (fun i => t i=j)).card ≤ 2)
    (r : I) (hr : ∑ i∈F, (P i r)^2 ≤ ρ) :
    ∑ j, (route P F a t r j)^2 ≤ 2*ρ :=
  (pair_variance F a t ha hp (fun i => P i r)).trans
    (mul_le_mul_of_nonneg_left hr (by norm_num))

omit [Fintype I] in
lemma atom_transpose (P : Matrix I I ℝ) (F : Finset I) (a : I→ℝ) (t:I→I) (j:I) :
    (atom P F a t j)ᵀ = atom P F a t j := by
  ext r s
  simp only [atom, transpose_apply, of_apply]
  apply sum_congr rfl
  intro i _
  ring

lemma atom_mulVec (P : Matrix I I ℝ) (F : Finset I) (a : I→ℝ) (t:I→I)
    (j:I) (v : I → ℝ) (r : I) :
    (atom P F a t j *ᵥ v) r =
      ∑ i ∈ F.filter (fun i => t i=j), a i * (P i r * (P *ᵥ v) i) := by
  change (∑ s, atom P F a t j r s * v s) = _
  simp only [atom, of_apply, sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  change _ = a i * (P i r * ∑ s, P i s * v s)
  simp only [mul_sum, mul_assoc]

theorem atom_variance (P : Matrix I I ℝ) (F : Finset I) (a : I→ℝ) (t:I→I) (ρ : ℝ)
    (hρ : 0 ≤ ρ) (ha : ∀i∈F, |a i|=1) (hp : ∀ j, (F.filter (fun i => t i=j)).card ≤ 2)
    (hr : ∀i∈F, ∑ r, (P i r)^2 ≤ ρ) (hc : ∀ v : I→ℝ, ∑ i∈F, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (v : I → ℝ) :
    (∑ j, (atom P F a t j *ᵥ v) ⬝ᵥ (atom P F a t j *ᵥ v)) ≤ 2*ρ * (v ⬝ᵥ v) := by
  change ∑ j, ∑ r, (atom P F a t j *ᵥ v) r * (atom P F a t j *ᵥ v) r ≤ _
  rw [sum_comm]
  calc
    _ ≤ ∑ r, 2 * ∑ i∈F, (P i r * (P *ᵥ v) i)^2 := by
      apply sum_le_sum
      intro r _
      simp only [← sq, atom_mulVec]
      exact pair_variance F a t ha hp (fun i => P i r * (P *ᵥ v) i)
    _ ≤ 2 * ρ * ∑ i∈F, ((P *ᵥ v) i)^2 := by
      rw [← mul_sum, sum_comm, mul_assoc]
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      rw [mul_sum]
      apply sum_le_sum
      intro i hi
      simp only [mul_pow, ← sum_mul]
      exact mul_le_mul_of_nonneg_right (hr i hi) (sq_nonneg _)
    _ ≤ _ := mul_le_mul_of_nonneg_left (hc v) (by positivity)

#print axioms route_variance
#print axioms atom_variance
end
end Erdos585.Rademacher
