/- Apache-2.0. Local high-girth estimates persist through averaging. -/
import PairTree
import SlideWindow

namespace Erdos585.Switching
open Matrix Finset
variable {I : Type} [Fintype I] [DecidableEq I] {Q : Matrix I I ℝ}
  {a : ℝ} {u : ℕ}

def ShortMass (Q : Matrix I I ℝ) (S : Finset I) (a : ℝ) (u : ℕ) : Prop :=
  ∀ k : ℕ, 0 < k → k ≤ u → ∀ i : I, (Q^k) i i = 0 ∧
    (∀ j, (Q^k) i j ≤ a^k) ∧ (∑ j ∈ S, (Q^k) i j) ≤ 10*(4*(k:ℝ)+1)*a^k ∧
    (∑ j ∈ S, (Q^k) j i) ≤ 10*(4*(k:ℝ)+1)*a^k

variable {S : Finset I}

theorem ShortMass.after (h : ShortMass Q S a u) (hq : ∀ i j, 0 ≤ Q i j)
    (hr : ∀ i, ∑ j, Q i j = 1) (hc : ∀ m : ℕ, ∀ j, ∑ i, (Q^m) i j ≤ 2)
    (ha : 0 ≤ a) (hu : 1 ≤ u) {n : ℕ} (hn : u ≤ n) (i : I) :
    (∀ j, (Q^n) i j ≤ a^u) ∧
    (∑ j ∈ S, (Q^n) i j) ≤ 20*(4*(u:ℝ)+1)*a^u ∧
    (∑ j ∈ S, (Q^n) j i) ≤ 20*(4*(u:ℝ)+1)*a^u := by
  obtain ⟨m,rfl⟩ := Nat.exists_eq_add_of_le hn
  let B := 10*(4*(u:ℝ)+1)*a^u
  have hb : 0 ≤ B := by unfold B; positivity
  refine ⟨?_,?_,?_⟩
  · intro j
    rw [Nat.add_comm u m, pow_add,Matrix.mul_apply]
    calc
      _ ≤ ∑ z, (Q^m) i z * a^u :=
        sum_le_sum fun z _ => mul_le_mul_of_nonneg_left ((h u hu le_rfl z).2.1 j)
          (ap_nn hq _ _ _)
      _ = _ := by rw [← sum_mul,ap_rows hr,one_mul]
  · simp only [Nat.add_comm u m, pow_add,Matrix.mul_apply]
    rw [sum_comm]
    calc
      _ ≤ ∑ z, (Q^m) i z * B := by
        apply sum_le_sum
        intro z _
        rw [← mul_sum]
        exact mul_le_mul_of_nonneg_left (h u hu le_rfl z).2.2.1 (ap_nn hq _ _ _)
      _ ≤ _ := by
        rw [← sum_mul,ap_rows hr,one_mul]
        unfold B at *
        linarith only [hb]
  · simp only [pow_add,Matrix.mul_apply]
    rw [sum_comm]
    calc
      _ ≤ ∑ z, B * (Q^m) z i := by
        apply sum_le_sum
        intro z _
        rw [← sum_mul]
        exact mul_le_mul_of_nonneg_right (h u hu le_rfl z).2.2.2 (ap_nn hq _ _ _)
      _ ≤ _ := by
        rw [← mul_sum]
        exact (mul_le_mul_of_nonneg_left (hc m i) hb).trans_eq (by unfold B; ring)

theorem ShortMass.returns (h : ShortMass Q S a u) (hq : ∀ i j, 0 ≤ Q i j)
    (hr : ∀ i, ∑ j, Q i j = 1) (hc : ∀ m : ℕ, ∀ j, ∑ i, (Q^m) i j ≤ 2)
    (ha : 0 ≤ a) (hu : 1 ≤ u) (i : I) (n : ℕ) (hn : 0 < n) : (Q^n) i i ≤ a^u := by
  rcases Nat.le_total n u with hnu|hun
  · rw [(h n hn hnu i).1]
    exact pow_nonneg ha _
  · exact (h.after hq hr hc ha hu hun i).1 i

#print axioms ShortMass.after
#print axioms ShortMass.returns
end Erdos585.Switching
