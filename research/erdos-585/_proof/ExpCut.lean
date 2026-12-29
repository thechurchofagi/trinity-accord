/- Apache-2.0. A finite-space version of Wang-Yu (6.4). Histories
   are explicit and need not have positive probability. -/
import WalkSequence

namespace Erdos585.ExpCut
open Finset
noncomputable section
variable {Ω H : Type} {s : Finset Ω} {p X : Ω → ℝ} {m b : ℝ}

private lemma chord {x : ℝ} (hx : 0 ≤ x) (hx' : x ≤ 1) : Real.exp x ≤ 1+2*x := by
  have h := Real.exp_bound' hx hx' (by decide : 0 < 1)
  norm_num at h
  linarith

theorem step (hp : ∀ w ∈ s, 0 ≤ p w) (hb : 0 < b)
    (hx : ∀ w ∈ s, 0 ≤ X w ∧ X w ≤ b)
    (hm : (∑ w ∈ s, p w * X w) ≤ (∑ w ∈ s, p w) * m) :
    (∑ w ∈ s, p w * Real.exp ((X w - 2*m)/b)) ≤ ∑ w ∈ s, p w := by
  simp only [sub_div,Real.exp_sub,← mul_div_assoc,← sum_div]
  rw [div_le_iff₀ (Real.exp_pos _)]
  calc
    _ ≤ ∑ w ∈ s, (p w + (p w * X w)*(2/b)) := by
      apply sum_le_sum
      intro w hw
      have h := chord (div_nonneg (hx w hw).1 hb.le) ((div_le_one hb).mpr (hx w hw).2)
      exact (mul_le_mul_of_nonneg_left h (hp w hw)).trans_eq (by ring)
    _ ≤ (∑ w ∈ s, p w) * (2*m/b + 1) := by
      rw [sum_add_distrib,← sum_mul]
      exact (add_le_add le_rfl (mul_le_mul_of_nonneg_right hm (by positivity : 0 ≤ 2/b))).trans_eq
        (by ring)
    _ ≤ _ := mul_le_mul_of_nonneg_left (Real.add_one_le_exp _) (sum_nonneg hp)

variable [Fintype H] [DecidableEq H]
    {n : ℕ} {hist : ℕ → Ω → H} {cost : ℕ → Ω → ℝ} {cap : ℕ → H → ℝ}

def score (hist : ℕ → Ω → H) (cost : ℕ → Ω → ℝ) (cap : ℕ → H → ℝ)
    (i : ℕ) (w : Ω) : ℝ := ∑ j ∈ range i, (cost j w - 2 * cap j (hist j w))

/-- Every history determines the previous centered cost. Taking the
    full history is sufficient. The expectation bound is unnormalized. -/
structure HistoryBound (s : Finset Ω) (p : Ω → ℝ) (hist : ℕ → Ω → H)
    (cost : ℕ → Ω → ℝ) (cap : ℕ → H → ℝ) (b : ℝ) (n : ℕ) : Prop where
  nonneg : ∀ w ∈ s, 0 ≤ p w
  bound : ∀ i < n, ∀ w ∈ s, 0 ≤ cost i w ∧ cost i w ≤ b
  past : ∀ i < n, ∀ w ∈ s, ∀ v ∈ s, hist i w = hist i v →
    score hist cost cap i w = score hist cost cap i v
  means : ∀ i < n, ∀ h : H,
    (∑ w ∈ s.filter (fun w => hist i w = h), p w * cost i w) ≤
      (∑ w ∈ s.filter (fun w => hist i w = h), p w) * cap i h

theorem HistoryBound.decreases (h : HistoryBound s p hist cost cap b n)
    (hb : 0 < b) {i : ℕ} (hi : i < n) :
    (∑ w ∈ s, p w * Real.exp (score hist cost cap (i+1) w / b)) ≤
      ∑ w ∈ s, p w * Real.exp (score hist cost cap i w / b) := by
  rw [← sum_fiberwise s (hist i),← sum_fiberwise s (hist i)
    (fun w => p w * Real.exp (score hist cost cap i w / b))]
  apply sum_le_sum
  intro u _
  let S := s.filter (fun w => hist i w = u)
  by_cases he : S.Nonempty
  · obtain ⟨v,hv⟩ := he
    obtain ⟨hv',hu⟩ := mem_filter.mp hv
    let t := Real.exp (score hist cost cap i v / b)
    have ht : 0 ≤ t := (Real.exp_pos _).le
    have heq (w : Ω) (hw : w ∈ S) : score hist cost cap i w = score hist cost cap i v :=
      h.past i hi w (mem_filter.mp hw).1 v hv' ((mem_filter.mp hw).2.trans hu.symm)
    have hstep := step (fun w hw => h.nonneg w (mem_filter.mp hw).1) hb
      (fun w hw => h.bound i hi w (mem_filter.mp hw).1) (h.means i hi u)
    refine le_trans ?_ ((mul_le_mul_of_nonneg_right hstep ht).trans ?_)
    · rw [sum_mul]
      apply le_of_eq
      apply sum_congr rfl
      intro w hw
      rw [show score hist cost cap (i+1) w =
        score hist cost cap i w + (cost i w - 2 * cap i (hist i w)) by
         rw [score,score,sum_range_succ],heq w hw,(mem_filter.mp hw).2,add_div,Real.exp_add]
      unfold t
      ring
    · rw [sum_mul]
      exact le_of_eq (sum_congr rfl fun w hw => by rw [heq w hw])
  · rw [show s.filter (fun w => hist i w = u) = ∅ from not_nonempty_iff_eq_empty.mp he,sum_empty,sum_empty]

theorem HistoryBound.total (h : HistoryBound s p hist cost cap b n) (hb : 0 < b) :
    (∑ w ∈ s, p w * Real.exp (score hist cost cap n w / b)) ≤ ∑ w ∈ s, p w := by
  suffices ∀ k ≤ n, (∑ w ∈ s, p w * Real.exp (score hist cost cap k w / b)) ≤ ∑ w ∈ s, p w from
    this n le_rfl
  intro k
  induction k with
  | zero => intro _; simp [score]
  | succ k ih => exact fun hk => (h.decreases hb hk).trans (ih (Nat.le_of_succ_le hk))

/-- Finite sequential tail estimate. The weak inequality on the event
    also controls the strict upper tail. -/
theorem HistoryBound.tail (h : HistoryBound s p hist cost cap b n)
    (hp : ∑ w ∈ s, p w = 1) (hb : 0 < b) (a : ℝ) :
    (∑ w ∈ s.filter (fun w =>
      2 * (∑ i ∈ range n, cap i (hist i w)) + a ≤ ∑ i ∈ range n, cost i w), p w)
      ≤ Real.exp (-(a/b)) := by
  rw [Real.exp_neg,← one_div,le_div_iff₀ (Real.exp_pos _), sum_mul]
  refine le_trans ?_ ((h.total hb).trans_eq hp)
  apply le_trans _ (sum_le_sum_of_subset_of_nonneg (filter_subset (fun w => 2 * (∑ i ∈ range n, cap i (hist i w)) + a ≤ ∑ i ∈ range n, cost i w) s)
    (fun w hw _ => mul_nonneg (h.nonneg w hw) (Real.exp_pos _).le))
  apply sum_le_sum
  intro w hw
  obtain ⟨hw',hle⟩ := mem_filter.mp hw
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr
    (div_le_div_of_nonneg_right ?_ hb.le)) (h.nonneg w hw')
  rw [score,sum_sub_distrib,← mul_sum]
  linarith only [hle]

#print axioms HistoryBound.tail
#print axioms step
#print axioms HistoryBound.total
end
end Erdos585.ExpCut
