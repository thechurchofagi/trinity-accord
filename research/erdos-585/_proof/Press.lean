/- Apache-2.0. Projection of locally changing matrix functions. -/
import LocalJoint
import LowFrame

open Erdos585.Rademacher Finset Matrix
namespace Erdos585.Bands
noncomputable section
variable {I J : Type*} [Fintype I]

/-- Compress a matrix-valued function using a fixed change of coordinates. -/
def press (P : Matrix I I ℝ) (C : (J → Bool) → Matrix I I ℝ) (w : J → Bool) :
    Matrix I I ℝ := Pᵀ * C w * P

lemma press_symm (P : Matrix I I ℝ) (C : (J → Bool) → Matrix I I ℝ)
    (hs : ∀ w, (C w)ᵀ = C w) (w : J → Bool) : (press P C w)ᵀ = press P C w := by
  rw [press, transpose_mul, transpose_mul, transpose_transpose, hs, Matrix.mul_assoc]

lemma press_eval (P : Matrix I I ℝ) (C : (J → Bool) → Matrix I I ℝ)
    (w : J → Bool) (v : I → ℝ) :
    v ⬝ᵥ (press P C w *ᵥ v) = (P *ᵥ v) ⬝ᵥ (C w *ᵥ (P *ᵥ v)) := by
  rw [press, ← mulVec_mulVec, ← mulVec_mulVec, dotProduct_mulVec, vecMul_transpose]

lemma press_pure [Fintype J] (P : Matrix I I ℝ) (C : (J → Bool) → Matrix I I ℝ)
    (h : Pure C) : Pure (press P C) := by
  rcases h with ⟨A,rfl⟩ | ⟨A,hA,rfl⟩
  · left
    refine ⟨fun j => Pᵀ * A j * P, ?_⟩
    funext w
    simp only [press, series, Matrix.mul_sum, Matrix.sum_mul, Matrix.mul_smul, Matrix.smul_mul]
  · right
    refine ⟨fun j k => Pᵀ * A j k * P, ?_, ?_⟩
    · intro j
      simp only [hA, Matrix.mul_zero, Matrix.zero_mul]
    · funext w
      simp only [press, chaos, Matrix.mul_sum, Matrix.sum_mul, Matrix.mul_smul, Matrix.smul_mul]

/-- Pairwise row inner products are bounded by the common row energy.
Expanding the square gives the bound for an arbitrary linear combination. -/
private lemma row_mix (P : Matrix I I ℝ) (c : I → ℝ) (ρ B : ℝ)
    (hρ : 0 ≤ ρ) (hP : ∀ i, ∑ r, (P i r)^2 ≤ ρ) (hl : ∑ i, |c i| ≤ B) :
    (c ᵥ* P) ⬝ᵥ (c ᵥ* P) ≤ B^2 * ρ := by
  have hpair (i j : I) : |P i ⬝ᵥ P j| ≤ ρ := by
    apply le_of_sq_le_sq _ hρ
    rw [sq_abs, sq ρ]
    exact (sum_mul_sq_le_sq_mul_sq univ (P i) (P j)).trans
      (mul_le_mul (hP i) (hP j) (sum_nonneg fun _ _ => sq_nonneg _) hρ)
  apply le_trans _ (mul_le_mul_of_nonneg_right
    (pow_le_pow_left₀ (sum_nonneg fun i _ => abs_nonneg (c i)) hl 2) hρ)
  rw [vecMul_eq_sum, sum_dotProduct, sq, Finset.sum_mul, Finset.sum_mul]
  apply sum_le_sum
  intro i _
  rw [dotProduct_sum, Finset.mul_sum, Finset.sum_mul]
  apply sum_le_sum
  intro j _
  rw [smul_dotProduct, dotProduct_smul, smul_eq_mul, smul_eq_mul, ← mul_assoc]
  apply (le_abs_self _).trans
  rw [abs_mul, abs_mul]
  exact mul_le_mul_of_nonneg_left (hpair i j) (by positivity)

private def piece (P D : Matrix I I ℝ) (z : I) : Matrix I I ℝ :=
  vecMulVec ((Pᵀ * D).col z) (P z)

private lemma piece_sum (P D : Matrix I I ℝ) (S : Finset I)
    (hz : ∀ i z, z ∉ S → D i z = 0) :
    Pᵀ * D * P = ∑ z ∈ S, piece P D z := by
  ext r s
  rw [Matrix.mul_apply, Matrix.sum_apply]
  symm
  change ∑ z ∈ S, (Pᵀ * D) r z * P z s = _
  apply sum_subset (subset_univ S)
  intro z _ h
  simp [Matrix.mul_apply, hz _ z h]

private lemma piece_energy (P D : Matrix I I ℝ) (z : I) (v : I → ℝ)
    (ρ B : ℝ) (hρ : 0 ≤ ρ) (hP : ∀ i, ∑ r, (P i r)^2 ≤ ρ)
    (hl : ∑ i, |D i z| ≤ B) :
    (piece P D z *ᵥ v) ⬝ᵥ (piece P D z *ᵥ v) ≤ (B^2*ρ) * ((P *ᵥ v) z)^2 := by
  have he : piece P D z *ᵥ v = (P *ᵥ v) z • (D.col z ᵥ* P) := by
    rw [← mulVec_transpose]
    funext i
    change (∑ j, (Pᵀ * D) i z * P z j * v j) = (∑ j, P z j * v j) * (Pᵀ * D) i z
    rw [Finset.sum_mul]
    apply sum_congr rfl
    intro j _
    ring
  rw [he, smul_dotProduct, dotProduct_smul, smul_eq_mul, smul_eq_mul,
    ← mul_assoc, ← sq, mul_comm]
  exact mul_le_mul_of_nonneg_right (row_mix P (D.col z) ρ B hρ hP hl) (sq_nonneg _)

/-- Sparse flip columns give local control after projection. Each column
uses a single coordinate of the projected vector. The two incidence bounds
count active columns per flip and flips affecting any given column. -/
theorem press_local [DecidableEq I] [Fintype J] [DecidableEq J]
    (P : Matrix I I ℝ) (C : (J → Bool) → Matrix I I ℝ) (ρ B : ℝ) (hρ : 0 ≤ ρ)
    (hP : ∀ i, ∑ r, (P i r)^2 ≤ ρ)
    (hc : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (S : J → Finset I) (a b : ℕ) (hs : ∀ j, (S j).card ≤ a)
    (ht : ∀ z, (univ.filter (fun j => z ∈ S j)).card ≤ b)
    (hz : ∀ w j i z, z ∉ S j → delta C w j i z = 0)
    (hl : ∀ w j z, ∑ i, |delta C w j i z| ≤ B) :
    LocalControl (press P C) I ((a : ℝ)*b*(B^2*ρ)) := by
  refine ⟨S, fun w j z => piece P (delta C w j) z,
    fun z v => ((P *ᵥ v) z)^2, a, b, B^2*ρ, by positivity, le_rfl, ?_,
    hs, ht, fun _ _ => sq_nonneg _, hc, ?_⟩
  · intro w j
    rw [← piece_sum P (delta C w j) (S j) (hz w j)]
    simp only [delta, press, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_sub, Matrix.sub_mul]
  · intro w j z _ v
    exact piece_energy P (delta C w j) z v ρ B hρ hP (hl w j z)

#print axioms press_pure
#print axioms press_symm
#print axioms press_eval
#print axioms press_local
end
end Erdos585.Bands
