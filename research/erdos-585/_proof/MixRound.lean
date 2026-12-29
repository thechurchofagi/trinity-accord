/- Apache-2.0. Dyadic averaging preserves integral coordinates exactly. -/
import SampleCore

namespace Erdos585.Common
open Energy Finset SimpleGraph

private lemma mix_pair (a b s : ℝ) (ha : a = 0 ∨ a = 1) (hb : b = 0 ∨ b = 1)
    (h₁ : a ≠ b → |s| = 1) (h₀ : a = b → s = 0) :
    a + b + s = 0 ∨ a + b + s = 2 := by
  by_cases h : a = b
  · rw [h₀ h,h]
    rcases hb with hb|hb <;> norm_num [hb]
  have hs : s = 1 ∨ s = -1 := by
    rcases _root_.le_total 0 s with hp|hn
    · exact Or.inl ((abs_of_nonneg hp).symm.trans (h₁ h))
    · right
      linarith only [h₁ h,abs_of_nonpos hn]
  rcases ha with rfl|rfl <;> rcases hb with rfl|rfl <;>
    rcases hs with rfl|rfl <;> norm_num at *

/-- One common rounding across all rows, preserving every coordinate
    already at zero or one. The truncation cost decreases geometrically. -/
theorem mix_round {V : Type*} [Fintype V] [DecidableEq V] (N : V → Finset V)
    (q B : V → ℝ) (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3) (hb : ∀ v, 0 ≤ B v)
    (hs : ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i ∈ U, |σ i| = 1) ∧
      (∀ i, i ∉ U → σ i = 0) ∧ ∀ v, |∑ i ∈ N v, σ i * q i| ≤ B v)
    (m : ℕ) (t : V → ℝ) (ht : ∀ i, 0 ≤ t i ∧ t i ≤ 1) :
    ∃ S : Finset V, (∀ i, t i = 0 ∨ t i = 1 → bit S i = t i) ∧
      ∀ v, |∑ i ∈ N v, (bit S i - t i) * q i| ≤ B v + (3/(2:ℝ)^m) * ((N v).card:ℝ) := by
  have hbit (A : Finset V) (i : V) : bit A i = 0 ∨ bit A i = 1 := by
    unfold bit
    split <;> simp
  induction m generalizing t with
  | zero =>
    let S := univ.filter (fun i => t i = 1)
    refine ⟨S,?_,?_⟩
    · intro i hi
      rcases hi with h|h <;> simp [S,bit,h]
    · intro v
      rw [pow_zero,div_one]
      apply le_trans _ (le_add_of_nonneg_left (hb v))
      rw [mul_comm,← nsmul_eq_mul,← sum_const]
      apply (abs_sum_le_sum_abs _ _).trans
      apply sum_le_sum
      intro i _
      rw [abs_mul,abs_of_nonneg (hq i).1]
      have hle : |bit S i - t i| ≤ 1 := by
        rcases hbit S i with h|h <;> rw [abs_le] <;> constructor <;>
          linarith only [h,(ht i).1,(ht i).2]
      exact (mul_le_of_le_one_left (hq i).1 hle).trans (hq i).2
  | succ m ih =>
    let Y := univ.filter (fun i => (1:ℝ)/2 ≤ t i)
    let r := fun i => 2*t i - bit Y i
    have hr (i : V) : 0 ≤ r i ∧ r i ≤ 1 := by
      by_cases h : (1:ℝ)/2 ≤ t i <;> simp only [r,bit,Y,mem_filter,mem_univ,true_and,h,
        ite_true,ite_false] <;> constructor <;> linarith only [h,(ht i).1,(ht i).2]
    obtain ⟨A,ha,hrow⟩ := ih r hr
    let U := univ.filter (fun i => bit Y i ≠ bit A i)
    obtain ⟨σ,ho,hz,hσ⟩ := hs U
    let S := univ.filter (fun i => bit Y i + bit A i + σ i = 2)
    have he (i : V) : 2 * bit S i = bit Y i + bit A i + σ i := by
      rcases mix_pair _ _ (σ i) (hbit Y i) (hbit A i)
        (fun h => ho i (mem_filter.mpr ⟨mem_univ _,h⟩))
        (fun h => hz i (fun h' => (mem_filter.mp h').2 h)) with h|h <;>
          rw [bit] <;> norm_num [S,h]
    refine ⟨S,?_,?_⟩
    · intro i hi
      have hy : bit Y i = t i := by
        rcases hi with h|h <;> norm_num [Y,bit,h]
      have hri : r i = t i := by unfold r; rw [hy]; ring
      have hai : bit A i = t i := (ha i (hri.symm ▸ hi)).trans hri
      have hzi := hz i (fun h' => (mem_filter.mp h').2 (hy.trans hai.symm))
      linarith only [he i,hzi,hy,hai]
    · intro v
      have hid : 2 * (∑ i ∈ N v, (bit S i - t i) * q i) =
          (∑ i ∈ N v, (bit A i - r i) * q i) + ∑ i ∈ N v, σ i * q i := by
        rw [mul_sum,← sum_add_distrib]
        apply sum_congr rfl
        intro i _
        rw [← mul_assoc,mul_sub,he]
        unfold r
        ring
      apply le_of_mul_le_mul_left _ (show (0:ℝ) < 2 by norm_num)
      rw [← abs_of_pos (show (0:ℝ) < 2 by norm_num),← abs_mul,
        abs_of_pos (show (0:ℝ) < 2 by norm_num),hid]
      apply (abs_add_le _ _).trans
      rw [pow_succ,← div_div]
      linarith only [hrow v,hσ v]

#print axioms mix_round
end Erdos585.Common
