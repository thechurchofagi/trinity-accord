/- Apache-2.0. Variance comparison for local matrix changes with bounded overlap. -/
import Frame

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section

theorem local_change {I J Z : Type*} [Fintype I] [Fintype J] [Fintype Z] [DecidableEq Z]
    (D : J → Matrix I I ℝ) (U : J → Z → Matrix I I ℝ) (S : J → Finset Z)
    (a b : ℕ) (δ : ℝ) (hδ : 0 ≤ δ)
    (he : ∀ j, D j = ∑ z∈S j, U j z) (hs : ∀j, (S j).card ≤ a)
    (ht : ∀z, (Finset.univ.filter (fun j => z ∈ S j)).card ≤ b)
    (W : Z → (I → ℝ) → ℝ) (hn : ∀z v, 0 ≤ W z v) (hw : ∀ v, ∑ z, W z v ≤ v ⬝ᵥ v)
    (hl : ∀ j z, z ∈ S j → ∀ v, (U j z *ᵥ v) ⬝ᵥ (U j z *ᵥ v) ≤ δ * W z v)
    (v : I → ℝ) :
    (∑ j, (D j *ᵥ v) ⬝ᵥ (D j *ᵥ v)) ≤ ((a:ℝ) * b * δ) * (v ⬝ᵥ v) := by
  have hcoord (j : J) (i : I) :
      ((D j *ᵥ v) i)^2 ≤ (a:ℝ) * ∑ z ∈ S j, ((U j z *ᵥ v) i)^2 := by
    rw [he j, Matrix.sum_mulVec, Finset.sum_apply]
    have h := sum_mul_sq_le_sq_mul_sq (S j) (fun _ => (1:ℝ))
      (fun z => (U j z *ᵥ v) i)
    simp only [one_mul, one_pow, sum_const, nsmul_eq_mul, mul_one] at h
    exact h.trans (mul_le_mul_of_nonneg_right (by exact_mod_cast hs j)
      (sum_nonneg fun _ _ => sq_nonneg _))
  have hj (j : J) : (D j *ᵥ v) ⬝ᵥ (D j *ᵥ v) ≤ (a:ℝ) * δ * ∑ z∈S j, W z v := by
    have h := sum_le_sum (s := univ) fun i _ => hcoord j i
    rw [← mul_sum, sum_comm] at h
    simp only [dotProduct, ← sq] at hl ⊢
    apply h.trans
    rw [mul_assoc]
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    rw [mul_sum]
    exact sum_le_sum fun z hz => hl j z hz v
  have hov : (∑ j, ∑ z∈S j, W z v) ≤ (b:ℝ) * (v ⬝ᵥ v) := by
    apply le_trans _ (mul_le_mul_of_nonneg_left (hw v) (by positivity : 0 ≤ (b:ℝ)))
    calc
      _ = ∑ z, ∑ _j ∈ univ.filter (fun j => z ∈ S j), W z v := by
        simp only [sum_filter]
        rw [sum_comm]
        apply sum_congr rfl
        intro z _
        simp
      _ ≤ _ := by
        rw [mul_sum]
        apply sum_le_sum
        intro z _
        rw [sum_const, nsmul_eq_mul]
        exact mul_le_mul_of_nonneg_right (by exact_mod_cast ht z) (hn z v)
  apply (sum_le_sum (s := univ) fun j _ => hj j).trans
  rw [← mul_sum]
  apply (mul_le_mul_of_nonneg_left hov (by positivity : 0 ≤ (a:ℝ) * δ)).trans
  exact le_of_eq (by ring)

#print axioms local_change
end
end Erdos585.Rademacher
