/- Apache-2.0. Local Walsh levels, support and column estimates. -/
import WalshLocal

namespace Erdos585.Common
open Erdos585.Rademacher Finset Matrix
noncomputable section
variable {J I : Type*} [Fintype J] [DecidableEq J] [Fintype I] [DecidableEq I]

def level (C : (J → Bool) → Matrix I I ℝ) (n : ℕ) (w : J → Bool) :=
  ∑ s ∈ (univ : Finset J).powersetCard n, charSign s w • walsh C s

structure LocalMatrix (C : (J → Bool) → Matrix I I ℝ) (P : J → Finset I)
    (b : ℕ) (B : ℝ) : Prop where
  symm : ∀ w, (C w)ᵀ = C w
  overlap : ∀ z, (univ.filter (fun j => z ∈ P j)).card ≤ b
  fixed : ∀ w j i z, z ∉ P j → C (flipAt j w) i z = C w i z
  col : ∀ w z, ∑ i, |C w i z| ≤ B

namespace LocalMatrix
variable {C : (J → Bool) → Matrix I I ℝ} {P : J → Finset I} {b : ℕ} {B : ℝ}
    (H : LocalMatrix C P b B)

omit [Fintype I] [DecidableEq I] in
private lemma diff_entry (n : ℕ) (w : J → Bool) (j : J) (i z : I) :
    delta (level C n) w j i z =
      ∑ s ∈ (univ : Finset J).powersetCard n, if j ∈ s then charSign s w * walsh C s i z else 0 := by
  simp only [delta,level,Matrix.smul_apply,Matrix.sub_apply,Matrix.sum_apply,smul_eq_mul]
  rw [← sum_sub_distrib, mul_sum]
  apply sum_congr rfl
  intro s _
  rw [char_flip]
  split <;> ring

include H

private lemma support (s : Finset J) (i z : I) (h : walsh C s i z ≠ 0) :
    s ⊆ univ.filter (fun j => z ∈ P j) := by
  intro j hj
  refine mem_filter.mpr ⟨mem_univ _,?_⟩
  by_contra hz
  exact h (walsh_zero C s i z hj (fun w => H.fixed w j i z hz))

theorem level_fixed (n : ℕ) (w : J → Bool) (j : J) (i z : I) (hz : z ∉ P j) :
    delta (level C n) w j i z = 0 := by
  rw [diff_entry]
  apply sum_eq_zero
  intro s _
  split
  · rename_i hj
    rw [walsh_zero C s i z hj (fun w => H.fixed w j i z hz),mul_zero]
  · rfl

theorem level_symm (n : ℕ) (w : J → Bool) : (level C n w)ᵀ = level C n w := by
  simp only [level,walsh,transpose_sum,transpose_smul,H.symm]

omit H in
theorem level_delta (_H : LocalMatrix C P b B) (n : ℕ) (w : J → Bool) :
    (∑ j, delta (level C n) w j) = (n:ℝ) • level C n w := by
  ext i z
  rw [Matrix.sum_apply]
  simp_rw [diff_entry]
  rw [sum_comm]
  simp only [level, Matrix.smul_apply, Matrix.sum_apply, smul_eq_mul]
  rw [mul_sum]
  apply sum_congr rfl
  intro s hs
  rw [← sum_filter]
  have he : univ.filter (· ∈ s) = s := by ext; simp
  rw [he,sum_const,nsmul_eq_mul,(mem_powersetCard.mp hs).2]

theorem split (w : J → Bool) :
    C w = walsh C ∅ + ∑ n ∈ range b, level C (n+1) w := by
  have h₀ : level C 0 w = walsh C ∅ := by simp [level,charSign]
  have hs : (∑ n ∈ range (b+1), level C n w) =
      ∑ s : Finset J, charSign s w • walsh C s := by
    simp only [level,powersetCard_eq_filter,powerset_univ,sum_filter]
    rw [sum_comm]
    apply sum_congr rfl
    intro s _
    rw [sum_ite_eq]
    split
    · rfl
    · rename_i h
      have hh : walsh C s = 0 := by
        ext i z
        change walsh C s i z = 0
        by_contra hn
        have he := (card_le_card (H.support s i z hn)).trans (H.overlap z)
        exact h (mem_range.mpr (Nat.lt_succ_of_le he))
      rw [hh,smul_zero]
  rw [sum_range_succ',h₀,walsh_expand,add_comm] at hs
  exact hs.symm

private lemma col_coeff (s : Finset J) (z : I) : ∑ i, |walsh C s i z| ≤ B := by
  have hn : 0 < (Fintype.card (J → Bool):ℝ) := by positivity
  have ht : ∑ i, |∑ w, charSign s w * C w i z| ≤ (Fintype.card (J → Bool):ℝ) * B := by
    apply le_trans (sum_le_sum (s := univ)
      (fun i _ => abs_sum_le_sum_abs (fun w => charSign s w * C w i z) univ))
    simp only [abs_mul,char_abs,one_mul]
    rw [sum_comm]
    apply le_trans (sum_le_sum (s := univ) fun w _ => H.col w z)
    simp only [sum_const,card_univ,nsmul_eq_mul,le_refl]
  simp only [walsh,Matrix.smul_apply,Matrix.sum_apply,smul_eq_mul,abs_mul,
    abs_of_pos (inv_pos.mpr hn)]
  rw [← mul_sum]
  exact (inv_mul_le_iff₀ hn).mpr ht

theorem level_col (n : ℕ) (w : J → Bool) (j : J) (z : I) :
    ∑ i, |delta (level C n) w j i z| ≤ (2:ℝ)^b * B := by
  let T := univ.filter (fun t => z ∈ P t)
  have hB : 0 ≤ B := le_trans (sum_nonneg (fun _ _ => abs_nonneg _)) (H.col w z)
  have hsum (i : I) : |delta (level C n) w j i z| ≤ ∑ s ∈ T.powerset, |walsh C s i z| := by
    rw [diff_entry]
    apply (abs_sum_le_sum_abs _ _).trans
    calc
      _ ≤ ∑ s ∈ (univ : Finset J).powersetCard n, |walsh C s i z| := by
        apply sum_le_sum
        intro s _
        split
        · rw [abs_mul,char_abs,one_mul]
        · rw [abs_zero]; exact abs_nonneg _
      _ ≤ ∑ s : Finset J, |walsh C s i z| :=
        sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => abs_nonneg _)
      _ = ∑ s ∈ T.powerset, |walsh C s i z| := by
        symm
        apply sum_subset (subset_univ _)
        intro s _ hs
        rw [abs_eq_zero]
        exact Classical.byContradiction (fun hu => hs (mem_powerset.mpr (H.support s i z hu)))
  apply le_trans (sum_le_sum fun i _ => hsum i)
  rw [sum_comm]
  apply le_trans (sum_le_sum (s := T.powerset) fun s _ => H.col_coeff s z)
  rw [sum_const,nsmul_eq_mul,card_powerset,Nat.cast_pow,Nat.cast_ofNat]
  exact mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by norm_num) (H.overlap z)) hB

#print axioms split
#print axioms level_delta
#print axioms level_fixed
#print axioms level_symm
#print axioms level_col
end LocalMatrix
end
end Erdos585.Common
