/- Apache-2.0. A weighted tail inequality from separated record probabilities. -/
import ForceTailBase

namespace Erdos585.Switching
open Finset
noncomputable section
variable {I Ω : Type} [Fintype I] [DecidableEq I] [Fintype Ω]
    {law : Ω → ℝ} {bad : Ω → Finset I} {sep : Ω → I → I → Prop}
    [∀ u, DecidableRel (sep u)] {w : I → ℝ} {B p q : ℝ} {s : ℕ}

/-- Each ordered s-tuple has small probability of being recorded, with
    each new record separated from its predecessors. -/
def RecordBound (law : Ω → ℝ) (bad : Ω → Finset I) (sep : Ω → I → I → Prop)
    [∀ u, DecidableRel (sep u)] (s : ℕ) (p : ℝ) : Prop :=
  ∀ z : Fin s → I,
    (∑ u ∈ univ.filter (fun u => OrderedStarts (bad u) (sep u) z), law u) ≤ p^s

/-- The total weight removed by one selected start. The diagonal is
    included if a record is incompatible with itself. -/
def BlockedWeight (bad : Ω → Finset I) (sep : Ω → I → I → Prop)
    [∀ u, DecidableRel (sep u)] (w : I → ℝ) (B : ℝ) : Prop :=
  ∀ u, ∀ i ∈ bad u, ∑ j ∈ (bad u).filter (fun j => ¬sep u i j), w j ≤ B

theorem RecordBound.expect (h : RecordBound law bad sep s p) (hw : ∀ i, 0 ≤ w i) :
    (∑ u, law u * startsMass (bad u) (sep u) w s) ≤ p^s * (∑ i, w i)^s := by
  have full : (∑ i, w i)^s = ∑ z : Fin s → I, ∏ i, w (z i) := by
    rw [← Fintype.prod_sum (κ:=fun _ : Fin s => I) (fun _ i => w i),prod_const,
      card_univ,Fintype.card_fin]
  simp only [startsMass,mul_sum]
  rw [sum_comm,full,mul_sum]
  apply sum_le_sum
  intro z _
  have he := mul_le_mul_of_nonneg_right (h z)
    (prod_nonneg (s:=univ) (f:=fun i => w (z i)) fun i _ => hw _)
  rw [sum_mul,sum_filter] at he
  simpa only [mul_ite,mul_zero] using he

/-- The conclusion does not need normalization of law, only pointwise
    nonnegativity and the single-tuple bounds. -/
theorem RecordBound.tail (h : RecordBound law bad sep s p) (hl : ∀ u, 0 ≤ law u)
    (hp : 0 ≤ p) (hq : 0 < q) (hw : ∀ i, 0 ≤ w i) (hB : 0 ≤ B)
    (hc : BlockedWeight bad sep w B) :
    (∑ u ∈ univ.filter (fun u =>
       s*B + q*(∑ i, w i) < ∑ i ∈ bad u, w i), law u) ≤ (p/q)^s := by
  let m := ∑ i, w i
  have hm : 0 ≤ m := sum_nonneg fun i _ => hw i
  by_cases h0 : m = 0
  · have he : univ.filter (fun u =>
        s*B + q*(∑ i, w i) < ∑ i ∈ bad u, w i) = ∅ := by
      apply eq_empty_of_forall_notMem
      intro u hu
      have hz : ∑ i ∈ bad u, w i ≤ 0 :=
        (sum_le_univ_sum_of_nonneg hw).trans_eq h0
      exact (mem_filter.mp hu).2.not_ge (hz.trans (by change 0 ≤ s*B+q*m; positivity))
    rw [he,sum_empty]
    positivity
  have hm' := lt_of_le_of_ne hm (Ne.symm h0)
  apply le_of_mul_le_mul_right _ (by positivity : 0 < (q*m)^s)
  rw [← mul_pow,← mul_assoc (p/q),div_mul_cancel₀ _ hq.ne',mul_pow p,sum_mul]
  refine le_trans ?_ (h.expect hw)
  apply le_trans _ (sum_le_sum_of_subset_of_nonneg
    (filter_subset (fun u => s*B+q*m < ∑ i ∈ bad u, w i) univ)
    (fun u _ _ => mul_nonneg (hl u) (startsMass_nonneg hw)))
  apply sum_le_sum
  intro u hu
  exact mul_le_mul_of_nonneg_left (startsMass_lower hw hB
    (mul_nonneg hq.le hm) (hc u) (mem_filter.mp hu).2.le) (hl u)

#print axioms RecordBound.expect
#print axioms RecordBound.tail
end
end Erdos585.Switching
