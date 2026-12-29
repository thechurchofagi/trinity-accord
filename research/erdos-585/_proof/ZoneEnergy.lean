/- Apache-2.0. The effect on sampled energy of changing a set of vertices. -/
import SampleCore

namespace Erdos585.Common
open Energy Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V]

noncomputable def trialEnergy (G : SimpleGraph V) [DecidableRel G.Adj] (q : V → ℝ)
    (X : Finset V) (f : V → ℝ) :=
  (∑ v, ∑ i ∈ G.neighborFinset v, bit X v * bit X i * q v * q i * (f v-f i)^2) / 2

theorem trial_change (G : SimpleGraph V) [DecidableRel G.Adj] {q : V → ℝ}
    {X S Z : Finset V} (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3)
    (hs : ∀ i, i ∉ Z → bit S i = bit X i) (f : V → ℝ) :
    |trialEnergy G q S f - trialEnergy G q X f| ≤
      9 * ∑ v, ∑ i ∈ G.neighborFinset v, bit Z i*(f v-f i)^2 := by
  have he : (∑ v, ∑ i ∈ G.neighborFinset v, bit Z v*(f v-f i)^2) =
      ∑ v, ∑ i ∈ G.neighborFinset v, bit Z i*(f v-f i)^2 := by
    have hh (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
    simp_rw [hh,sum_filter]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    apply sum_congr rfl
    intro v _
    simp only [adj_comm (G := G) (u := v) (v := i),sub_sq_comm (f v) (f i)]
  have hb (A : Finset V) (v i : V) : 0 ≤ bit A v * bit A i ∧ bit A v * bit A i ≤ 1 := by
    unfold bit
    split_ifs <;> norm_num
  have hd (v i : V) : |bit S v * bit S i - bit X v * bit X i| ≤ bit Z v + bit Z i := by
    by_cases hv : v ∈ Z
    · rw [show bit Z v = 1 by simp [bit,hv]]
      have hi : 0 ≤ bit Z i := by unfold bit; split <;> norm_num
      rw [abs_le]
      constructor <;> linarith only [(hb S v i).1,(hb S v i).2,(hb X v i).1,(hb X v i).2,hi]
    · rw [show bit Z v = 0 by simp [bit,hv],zero_add]
      by_cases hi : i ∈ Z
      · rw [show bit Z i = 1 by simp [bit,hi],abs_le]
        constructor <;> linarith only [(hb S v i).1,(hb S v i).2,(hb X v i).1,(hb X v i).2]
      · rw [hs v hv,hs i hi]; simp [bit,hi]
  unfold trialEnergy
  rw [← sub_div,abs_div,abs_of_pos (by norm_num : (0:ℝ) < 2),div_le_iff₀ (by norm_num : (0:ℝ) < 2)]
  rw [show ∀ a : ℝ, 9*a*2 = 9*(a+a) by intro a; ring]
  conv_rhs => arg 2; arg 1; rw [← he]
  rw [← sum_sub_distrib,← sum_add_distrib,mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro v _
  rw [← sum_sub_distrib,← sum_add_distrib,mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro i _
  rw [← sub_mul,← sub_mul,← sub_mul,abs_mul,abs_of_nonneg (sq_nonneg (f v - f i)),abs_mul,
    abs_of_nonneg (hq i).1,abs_mul,abs_of_nonneg (hq v).1,← add_mul,← mul_assoc]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  rw [mul_assoc,mul_comm 9]
  have hq2 : q v * q i ≤ 9 := by
    linarith only [(hq v).2,mul_le_mul_of_nonneg_left (hq i).2 (hq v).1]
  exact mul_le_mul (hd v i) hq2 (mul_nonneg (hq v).1 (hq i).1)
    ((abs_nonneg _).trans (hd v i))
#print axioms trial_change
end Erdos585.Common
