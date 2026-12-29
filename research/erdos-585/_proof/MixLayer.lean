/- Apache-2.0. Averaging row neighborhoods for a gradual transition. -/
import SampleCore

namespace Erdos585.Common
open Energy Finset SimpleGraph

variable {V : Type*} [DecidableEq V] [Fintype V]

/-- Begin with all entries of bad rows. At each new level include every row
meeting the previous level. -/
noncomputable def zone (N : V → Finset V) (bad : Finset V) : ℕ → Finset V
  | 0 => bad.biUnion N
  | k + 1 =>
    let A := zone N bad k
    A ∪ (univ.filter (fun v => ∃ i ∈ N v, i ∈ A)).biUnion N

theorem mix_layer (N : V → Finset V) (bad : Finset V) (r : ℕ) (hr : 0 < r) :
    ∃ t : V → ℝ, (∀ i, 0 ≤ t i ∧ t i ≤ 1) ∧
      (∀ v ∈ bad, ∀ i ∈ N v, t i = 1) ∧
      (∀ i, i ∉ zone N bad r → t i = 0) ∧
      ∀ v, ∀ i ∈ N v, ∀ j ∈ N v, |t i - t j| ≤ 1/(r:ℝ) := by
  have hr' : 0 < (r:ℝ) := by exact_mod_cast hr
  have mono : Monotone (zone N bad) := by
    apply monotone_nat_of_le_succ
    intro k
    rw [zone]
    exact subset_union_left
  let f (i : V) (k : ℕ) := bit (zone N bad k) i
  have hf (i : V) (k : ℕ) : 0 ≤ f i k ∧ f i k ≤ 1 := by
    unfold f bit
    split <;> norm_num
  refine ⟨fun i => (∑ k ∈ range r, f i k) / r, ?_, ?_, ?_, ?_⟩
  · intro i
    refine ⟨div_nonneg (sum_nonneg fun k _ => (hf i k).1) hr'.le, ?_⟩
    apply (div_le_iff₀ hr').mpr
    simpa using sum_le_sum (s := range r) (fun k _ => (hf i k).2)
  · intro v hv i hi
    have hi₀ : i ∈ zone N bad 0 := by
      rw [zone]
      exact mem_biUnion.mpr ⟨v, hv, hi⟩
    have hall (k : ℕ) : f i k = 1 := by
      simp [f, bit, show i ∈ zone N bad k from mono (Nat.zero_le k) hi₀]
    simp [hall, div_self hr'.ne']
  · intro i hi
    have hz : ∑ k ∈ range r, f i k = 0 := by
      apply sum_eq_zero
      intro k hk
      have hn : i ∉ zone N bad k := fun hh => hi (mono (mem_range.mp hk).le hh)
      simp [f, bit, hn]
    simp only [hz, zero_div]
  · intro v i hi j hj
    have bound (x : V) (hx : x ∈ N v) (y : V) (hy : y ∈ N v) :
        (∑ k ∈ range r, f x k) - (∑ k ∈ range r, f y k) ≤ 1 := by
      have hstep (k : ℕ) : f x k ≤ f y (k+1) := by
        by_cases ha : x ∈ zone N bad k
        · have hb : y ∈ zone N bad (k+1) := by
            rw [zone]
            exact mem_union.mpr (Or.inr (mem_biUnion.mpr
              ⟨v, mem_filter.mpr ⟨mem_univ v, x, hx, ha⟩, hy⟩))
          simp [f, bit, ha, hb]
        · simpa [f, bit, ha] using (hf y (k+1)).1
      have hsum := sum_le_sum (s := range r) (fun k _ => hstep k)
      have hid := (sum_range_succ' (f y) r).symm.trans (sum_range_succ (f y) r)
      linarith only [hsum, hid, (hf y 0).1, (hf y r).2]
    rw [← sub_div, abs_div, abs_of_pos hr']
    apply div_le_div_of_nonneg_right _ hr'.le
    exact abs_sub_le_iff.mpr ⟨bound i hi j hj, bound j hj i hi⟩

#print axioms mix_layer
end Erdos585.Common
