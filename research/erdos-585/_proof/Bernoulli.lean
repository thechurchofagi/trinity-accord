/- Apache-2.0. Independent vertex sampling on a finite set, including
   the boundary probabilities zero and one. -/
import DenseCount

open Finset

namespace Erdos585.Dense

/-- The probability of selecting exactly `S` when `S ⊆ Y`. -/
noncomputable def law {V : Type*} [DecidableEq V] (Y : Finset V) (p : ℝ) (S : Finset V) :=
  p^S.card * (1-p)^(Y.card-S.card)

variable {V : Type*} [DecidableEq V] {Y B S : Finset V}

theorem law_nonneg {p : ℝ} (hp : 0 ≤ p) (hp' : p ≤ 1) : 0 ≤ law Y p S :=
  mul_nonneg (pow_nonneg hp _) (pow_nonneg (sub_nonneg.mpr hp') _)

/-- Prescribing the inclusion of every element of `B` costs a factor of
`p` for each of them. Unprescribed elements have total weight one. -/
theorem law_hit (p : ℝ) (h : B ⊆ Y) :
    ∑ S ∈ Y.powerset, law Y p S * (if B ⊆ S then (1:ℝ) else 0) = p^B.card := by
  have he : (∏ y ∈ Y, (p + if y ∉ B then 1-p else 0)) = p^B.card := by
    calc
      _ = ∏ y ∈ Y, if y ∈ B then p else 1 := by
        apply prod_congr rfl
        intro y _
        by_cases hy : y ∈ B <;> simp [hy]
      _ = _ := by
        rw [prod_ite,filter_mem_eq_inter,inter_eq_right.mpr h,prod_const,prod_const,one_pow,mul_one]
  rw [← he,prod_add]
  apply sum_congr rfl
  intro S hS
  have heq : (∀ y ∈ Y \ S, y ∉ B) ↔ B ⊆ S := by
    constructor
    · intro ha y hy
      exact by_contra fun hn => ha y (mem_sdiff.mpr ⟨h hy,hn⟩) hy
    · exact fun ha _ hy hb => (mem_sdiff.mp hy).2 (ha hb)
  rw [prod_const,prod_ite_zero,prod_const,card_sdiff_of_subset (mem_powerset.mp hS)]
  simp only [heq]
  by_cases hb : B ⊆ S <;> simp [hb,law]

theorem law_mass (Y : Finset V) (p : ℝ) : ∑ S ∈ Y.powerset, law Y p S = 1 := by
  simpa using law_hit p (empty_subset Y)

private lemma card_indicators (S B : Finset V) :
    (↑(S ∩ B).card : ℝ) = ∑ v ∈ B, if v ∈ S then (1:ℝ) else 0 := by
  rw [sum_boole,filter_mem_eq_inter,inter_comm]

theorem law_mean (p : ℝ) (h : B ⊆ Y) :
    ∑ S ∈ Y.powerset, law Y p S * (↑(S ∩ B).card : ℝ) = p*B.card := by
  simp_rw [card_indicators,mul_sum]
  rw [sum_comm,mul_comm p,← nsmul_eq_mul,← sum_const]
  apply sum_congr rfl
  intro v hv
  simpa using law_hit p (singleton_subset_iff.mpr (h hv))

private lemma law_second (p : ℝ) (h : B ⊆ Y) :
    ∑ S ∈ Y.powerset, law Y p S * (↑(S ∩ B).card : ℝ)^2 =
      B.card * (B.card * p^2 + (p-p^2)) := by
  calc
    _ = ∑ S ∈ Y.powerset, ∑ v ∈ B, ∑ w ∈ B,
        law Y p S * (if {v,w} ⊆ S then (1:ℝ) else 0) := by
      apply sum_congr rfl
      intro S _
      rw [card_indicators,sq,sum_mul_sum,mul_sum]
      apply sum_congr rfl
      intro v _
      rw [mul_sum]
      apply sum_congr rfl
      intro w _
      by_cases hv : v ∈ S <;> simp [insert_subset_iff,hv]
    _ = ∑ v ∈ B, ∑ w ∈ B, (p^2 + if w = v then p-p^2 else 0) := by
      rw [sum_comm]
      apply sum_congr rfl
      intro v hv
      rw [sum_comm]
      apply sum_congr rfl
      intro w hw
      have hy : {v,w} ⊆ Y := insert_subset_iff.mpr ⟨h hv,singleton_subset_iff.mpr (h hw)⟩
      rw [law_hit p hy]
      by_cases he : w = v
      · subst w
        simp
      · simp [he,card_pair (Ne.symm he)]
    _ = _ := by
      rw [← nsmul_eq_mul,← sum_const]
      apply sum_congr rfl
      intro v hv
      rw [sum_add_distrib,sum_ite_eq',ite_eq_left hv,sum_const,nsmul_eq_mul]

theorem law_variance (p : ℝ) (h : B ⊆ Y) :
    ∑ S ∈ Y.powerset, law Y p S * ((↑(S ∩ B).card : ℝ) - p*B.card)^2 ≤ p*B.card := by
  have hexp (S : Finset V) :
      law Y p S * ((↑(S ∩ B).card : ℝ) - p*B.card)^2 =
        law Y p S * (↑(S ∩ B).card : ℝ)^2 -
          (law Y p S * (↑(S ∩ B).card : ℝ)) * (2*p*B.card) +
          law Y p S * (p*B.card)^2 := by ring
  simp_rw [hexp]
  rw [sum_add_distrib,sum_sub_distrib,← sum_mul,← sum_mul,law_second p h,law_mean p h,
    law_mass]
  linarith only [mul_nonneg (Nat.cast_nonneg (α := ℝ) B.card) (sq_nonneg p)]

#print axioms law_nonneg
#print axioms law_hit
#print axioms law_mass
#print axioms law_mean
#print axioms law_variance
end Erdos585.Dense
