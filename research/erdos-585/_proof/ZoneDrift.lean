/- Apache-2.0. Localized perturbations of the normalized neighbor sums. -/
import SampleCore

namespace Erdos585.Common
open Energy Finset SimpleGraph

variable {V : Type*} [DecidableEq V] [Fintype V]

noncomputable def drift (G : SimpleGraph V) [DecidableRel G.Adj]
    (q : V → ℝ) (X : Finset V) (f : V → ℝ) (v : V) :=
  (∑ i ∈ G.neighborFinset v, (bit X i * q i - 1)*(f v-f i)) / (G.degree v:ℝ)

theorem drift_change (G : SimpleGraph V) [DecidableRel G.Adj] {q : V → ℝ}
    {X S Z : Finset V} (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3)
    (hs : ∀ i, i ∉ Z → bit S i = bit X i) (f : V → ℝ) :
    (∑ v, (G.degree v:ℝ)*(drift G q S f v - drift G q X f v)^2) ≤
    9 * ∑ v, ∑ i ∈ G.neighborFinset v, bit Z i*(f v-f i)^2 := by
  rw [mul_sum]
  apply sum_le_sum
  intro v _
  by_cases hv : G.degree v = 0
  · have he : G.neighborFinset v = ∅ := card_eq_zero.mp (by simpa using hv)
    simp [he, hv]
  have hd : 0 < (G.degree v:ℝ) := by exact_mod_cast Nat.pos_of_ne_zero hv
  let g := fun i => (bit S i * q i - 1)*(f v-f i) - (bit X i * q i - 1)*(f v-f i)
  have hcs := sum_mul_sq_le_sq_mul_sq (G.neighborFinset v) (fun _ => (1:ℝ)) g
  simp at hcs
  rw [drift, drift, ← sub_div, ← sum_sub_distrib, div_pow, ← mul_div_assoc]
  apply (div_le_iff₀ (pow_pos hd 2)).mpr
  apply (mul_le_mul_of_nonneg_left hcs hd.le).trans
  rw [← mul_assoc, ← sq, mul_comm _ ((G.degree v:ℝ)^2)]
  apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
  rw [mul_sum]
  apply sum_le_sum
  intro i _
  by_cases hi : i ∈ Z
  · have hq' := pow_le_pow_left₀ (hq i).1 (hq i).2 2
    have ht := mul_le_mul_of_nonneg_right hq' (sq_nonneg (f v-f i))
    unfold g bit
    simp only [hi, ↓reduceIte]
    split_ifs <;> nlinarith only [ht, sq_nonneg (f v-f i)]
  · simp [g, hs i hi, show bit Z i = 0 by simp [bit, hi]]

#print axioms drift_change
end Erdos585.Common
