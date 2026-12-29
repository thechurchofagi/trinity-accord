/- Apache-2.0. Weighted ordered records for forced ends in Lemma 6.2.
   The compatibility relation need not be symmetric. -/
import WalkSequence

namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} {s : ℕ}

def OrderedStarts (A : Finset I) (R : I → I → Prop) (z : Fin s → I) : Prop :=
  (∀ i, z i ∈ A) ∧ ∀ i j, i < j → R (z i) (z j)

instance [DecidableEq I] (A : Finset I) (R : I → I → Prop) [DecidableRel R]
    (z : Fin s → I) : Decidable (OrderedStarts A R z) := by
  unfold OrderedStarts
  infer_instance

variable [Fintype I] [DecidableEq I] {A : Finset I} {R : I → I → Prop} [DecidableRel R]
    {w : I → ℝ} {B t : ℝ}

def startsMass (A : Finset I) (R : I → I → Prop) [DecidableRel R] (w : I → ℝ) (s : ℕ) : ℝ :=
  ∑ z : Fin s → I, if OrderedStarts A R z then ∏ i, w (z i) else 0

omit [Fintype I] [DecidableEq I] in
lemma ordered_cons (x : I) (z : Fin s → I) :
    OrderedStarts A R (Fin.cons (α:=fun _ => I) x z) ↔ x ∈ A ∧ OrderedStarts (A.filter (R x)) R z := by
  simp only [OrderedStarts,Fin.forall_fin_succ,Fin.cons_zero,Fin.cons_succ,
    Fin.succ_lt_succ_iff,Fin.succ_pos,Fin.not_lt_zero,mem_filter,forall_and]
  simp [and_assoc,and_left_comm,and_comm]

lemma startsMass_next (A : Finset I) (R : I → I → Prop) [DecidableRel R] (w : I → ℝ) (s : ℕ) :
    startsMass A R w (s+1) =
      ∑ x ∈ A, w x * startsMass (A.filter (R x)) R w s := by
  unfold startsMass
  rw [← Equiv.sum_comp (Fin.consEquiv (fun _ : Fin (s+1) => I)),Fintype.sum_prod_type]
  conv_rhs =>
    lhs
    rw [show A = univ.filter (fun x => x ∈ A) from by ext; simp]
  rw [sum_filter]
  apply sum_congr rfl
  intro x _
  simp only [Fin.consEquiv_apply,ordered_cons,Fin.prod_univ_succ,Fin.cons_zero,Fin.cons_succ]
  by_cases hx : x ∈ A
  · simp [hx,mul_sum,mul_ite]
  · simp [hx]

theorem startsMass_nonneg (hw : ∀ i, 0 ≤ w i) : 0 ≤ startsMass A R w s := by
  unfold startsMass
  apply sum_nonneg
  intro z _
  split
  · exact prod_nonneg (fun i _ => hw _)
  · exact le_rfl

/-- At each of s steps at least t weight can be chosen from the remaining
    starts, because the weight forbidden by one choice is at most B. -/
theorem startsMass_lower (hw : ∀ i, 0 ≤ w i) (hB : 0 ≤ B) (ht : 0 ≤ t)
    (hc : ∀ i ∈ A, ∑ j ∈ A.filter (fun j => ¬R i j), w j ≤ B)
    (hm : s*B+t ≤ ∑ i ∈ A, w i) : t^s ≤ startsMass A R w s := by
  induction s generalizing A with
  | zero =>
    simp [startsMass,OrderedStarts]
  | succ s ih =>
    rw [startsMass_next,pow_succ']
    have h₁ : t ≤ ∑ i ∈ A, w i :=
      le_trans (le_add_of_nonneg_left (by positivity : 0 ≤ ((s+1:ℕ):ℝ)*B)) hm
    refine le_trans (mul_le_mul_of_nonneg_right h₁ (pow_nonneg ht s)) ?_
    rw [sum_mul]
    apply sum_le_sum
    intro i hi
    apply mul_le_mul_of_nonneg_left _ (hw i)
    apply ih
    · intro j hj
      apply le_trans _ (hc j (mem_filter.mp hj).1)
      exact sum_le_sum_of_subset_of_nonneg (filter_subset_filter _ (filter_subset _ _))
        (fun v _ _ => hw v)
    · rw [Nat.cast_succ] at hm
      linarith only [hm,hc i hi,sum_filter_add_sum_filter_not A (R i) w]

#print axioms startsMass_next
#print axioms startsMass_lower
end
end Erdos585.Switching
