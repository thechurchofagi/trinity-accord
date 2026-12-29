/- Apache-2.0. Simultaneous control on a common outcome with positive probability. -/
import ForceTail

namespace Erdos585.Switching
open Finset
noncomputable section
variable {I Ω K : Type} [Fintype I] [DecidableEq I] [Fintype Ω]
    {law : Ω → ℝ} {bad : Ω → Finset I} {sep : Ω → I → I → Prop}
    [∀ u, DecidableRel (sep u)] {p q : ℝ} {s : ℕ}

theorem RecordBound.simultaneous (h : RecordBound law bad sep s p) (hl : ∀ u, 0 ≤ law u)
    (hs : ∑ u, law u = 1) (hp : 0 ≤ p) (hq : 0 < q)
    (tests : Finset K) (W : K → I → ℝ) (B : K → ℝ)
    (hw : ∀ k ∈ tests, ∀ i, 0 ≤ W k i) (hB : ∀ k ∈ tests, 0 ≤ B k)
    (hc : ∀ k ∈ tests, BlockedWeight bad sep (W k) (B k))
    (hsmall : (tests.card:ℝ)*(p/q)^s < 1) :
    ∃ u, 0 < law u ∧ ∀ k ∈ tests, ∑ i ∈ bad u, W k i ≤ s * B k + q * ∑ i, W k i := by
  let F (u : Ω) (k : K) := if s * B k + q * (∑ i, W k i) < ∑ i ∈ bad u, W k i then law u else 0
  have hf (u : Ω) (k : K) : 0 ≤ F u k := by
    unfold F
    split
    · exact hl u
    · exact le_rfl
  have hb (k : K) (hk : k ∈ tests) : ∑ u, F u k ≤ (p/q)^s := by
    simpa only [sum_filter,F] using h.tail hl hp hq (hw k hk) (hB k hk) (hc k hk)
  have hmean : (∑ u, ∑ k ∈ tests, F u k) < ∑ u, law u := by
    rw [sum_comm,hs]
    refine lt_of_le_of_lt (sum_le_sum hb) ?_
    rw [sum_const,nsmul_eq_mul]
    exact hsmall
  obtain ⟨u,_,hu⟩ := exists_lt_of_sum_lt hmean
  refine ⟨u,lt_of_le_of_lt (sum_nonneg (fun k _ => hf u k)) hu,?_⟩
  intro k hk
  have hlt : F u k < law u := lt_of_le_of_lt (single_le_sum (f := F u) (fun i _ => hf u i) hk) hu
  by_contra! hgt
  unfold F at hlt
  rw [ite_eq_left hgt] at hlt
  exact lt_irrefl _ hlt

#print axioms RecordBound.simultaneous
end
end Erdos585.Switching
