/- Apache-2.0. Dyadic grid approximation with an exact integral signed sum. -/
import Round

namespace Erdos585.Common
open Finset
variable {V : Type*} {U : Finset V}

/-- Round down first, then distribute the integer deficit among coordinates
    that have not reached the upper bound. -/
private lemma grid_total {f : V → ℝ} {M : ℕ} (hf : ∀ i ∈ U, 0 ≤ f i ∧ f i ≤ M)
    (K : ℤ) (hK : (∑ i ∈ U, f i) = (K:ℝ)) :
    ∃ b : V → ℕ, (∀ i ∈ U, b i ≤ M) ∧ (∑ i ∈ U, (b i:ℝ)) = (K:ℝ) ∧
      ∀ i ∈ U, |(b i:ℝ) - f i| ≤ 1 := by
  classical
  let a (i : V) := ⌊f i⌋₊
  let A := U.filter fun i => a i < M
  have ha (i : V) (hi : i ∈ U) : a i ≤ M := Nat.floor_le_of_le (hf i hi).2
  have hlo (i : V) (hi : i ∈ U) : (a i:ℝ) ≤ f i := Nat.floor_le (hf i hi).1
  have hhi (i : V) (hi : i ∈ U) : f i ≤ (a i:ℝ) + if a i < M then 1 else 0 := by
    split
    · exact (Nat.lt_floor_add_one _).le
    · rename_i h
      rw [add_zero]
      exact (hf i hi).2.trans (Nat.cast_le.mpr (le_of_not_gt h))
  let d := K - (∑ i ∈ U, (a i:ℤ))
  have hd : (d:ℝ) = (K:ℝ) - ∑ i ∈ U, (a i:ℝ) := by simp [d]
  have hn : 0 ≤ d := by
    have hh : 0 ≤ (d:ℝ) := by
      rw [hd,← hK]
      exact sub_nonneg.mpr (sum_le_sum hlo)
    exact_mod_cast hh
  have hu : d.toNat ≤ #A := by
    have ht := sum_le_sum hhi
    rw [hK,sum_add_distrib,sum_boole] at ht
    have hle : (d:ℝ) ≤ (#A:ℝ) := by
      rw [hd]
      exact sub_le_iff_le_add'.mpr ht
    have hle' : d ≤ (#A:ℤ) := by exact_mod_cast hle
    omega
  obtain ⟨R,hR,hc⟩ := exists_subset_card_eq hu
  let b (i : V) := a i + if i ∈ R then 1 else 0
  refine ⟨b,?_,?_,?_⟩
  · intro i hi
    unfold b
    split
    · rename_i hr
      exact (mem_filter.mp (hR hr)).2
    · exact ha i hi
  · have he : (∑ i ∈ U, (b i:ℝ)) = (∑ i ∈ U, (a i:ℝ)) + (#R:ℝ) := by
      have hr : R ⊆ U := hR.trans (filter_subset _ _)
      have heq : U.filter (· ∈ R) = R := by
        ext i
        rw [mem_filter]
        exact ⟨And.right,fun h => ⟨hr h,h⟩⟩
      simp only [b,Nat.cast_add,Nat.cast_ite,Nat.cast_zero,Nat.cast_one,sum_add_distrib,
        sum_boole,heq]
    have hdc : (#R:ℝ) = (d:ℝ) := by
      rw [hc]
      exact_mod_cast Int.toNat_of_nonneg hn
    rw [he,hdc,hd,add_sub_cancel]
  · intro i hi
    have ht : f i < (a i:ℝ) + 1 := Nat.lt_floor_add_one _
    unfold b
    split <;> push_cast <;> rw [abs_le] <;> constructor <;> linarith only [hlo i hi,ht]

/-- Reflect the negatively signed coordinates in the midpoint of the grid.
    This changes the target sum by a known integer. -/
theorem signed_grid {p w : V → ℝ} (hp : ∀ i, p i = 1 ∨ p i = -1)
    (hw : ∀ i ∈ U, 0 ≤ w i ∧ w i ≤ 1) (k : ℤ)
    (hk : (∑ i ∈ U, w i * p i) = (k:ℝ)) (m : ℕ) :
    ∃ a : V → ℕ, (∀ i ∈ U, a i ≤ 2^m) ∧
      (∑ i ∈ U, (a i:ℝ) * p i) = (2:ℝ)^m * k ∧
      ∀ i ∈ U, |(a i:ℝ) - (2:ℝ)^m * w i| ≤ 1 := by
  classical
  let c (i : V) : ℤ := if p i = 1 then 0 else 2^m
  let f (i : V) := (2:ℝ)^m * (w i * p i) + (c i:ℝ)
  let K := (2:ℤ)^m*k + ∑ i ∈ U, c i
  have hK : (K:ℝ) = (2:ℝ)^m*k + ∑ i ∈ U, (c i:ℝ) := by simp [K]
  have hf (i : V) (hi : i ∈ U) : 0 ≤ f i ∧ f i ≤ ((2^m:ℕ):ℝ) := by
    rcases hp i with h|h <;> norm_num [f,c,h] <;> constructor <;> linarith only [hw i hi]
  have ht : (∑ i ∈ U, f i) = (K:ℝ) := by
    unfold f
    rw [sum_add_distrib,← mul_sum,hk,hK]
  obtain ⟨b,hb,hb',herr⟩ := grid_total hf K ht
  let a (i : V) := if p i = 1 then b i else 2^m - b i
  have ha (i : V) (hi : i ∈ U) : (a i:ℝ) * p i + (c i:ℝ) = (b i:ℝ) := by
    rcases hp i with h | h
    · simp [a,c,h]
    · norm_num [a,c,h,Nat.cast_sub (hb i hi)]
  refine ⟨a,?_,?_,?_⟩
  · intro i hi
    unfold a
    split
    · exact hb i hi
    · exact Nat.sub_le _ _
  · apply add_right_cancel (b := ∑ i ∈ U, (c i:ℝ))
    rw [← sum_add_distrib,← hK,← hb']
    exact sum_congr rfl ha
  · intro i hi
    have he : |p i| = 1 := by rcases hp i with h|h <;> simp [h]
    have eq : ((a i:ℝ) - (2:ℝ)^m * w i) * p i = (b i:ℝ) - f i := by
      rw [← ha i hi]
      unfold f
      ring
    rw [← mul_one |(a i:ℝ) - (2:ℝ)^m * w i|,← he,← abs_mul,eq,he]
    exact herr i hi

#print axioms signed_grid
end Erdos585.Common
