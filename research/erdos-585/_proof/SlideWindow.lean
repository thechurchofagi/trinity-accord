/- Apache-2.0. Compare sums of actual move probabilities with one lazy mixing time.
   Averaging over displacements from zero through t costs only endpoint margins. -/
import MixWalkBase
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

lemma ap_nn (ha : ∀ i j, 0 ≤ A i j) (m : ℕ) (i j : I) : 0 ≤ (A^m) i j := by
  induction m generalizing i with
  | zero => rw [pow_zero, Matrix.one_apply]; split <;> norm_num
  | succ m ih =>
    rw [pow_succ', Matrix.mul_apply]
    exact sum_nonneg (fun k _ => mul_nonneg (ha _ _) (ih k))

lemma ap_rows (hr : ∀ i, ∑ j, A i j = 1) (m : ℕ) (i : I) : ∑ j, (A^m) i j = 1 := by
  induction m generalizing i with
  | zero => simp [Matrix.one_apply]
  | succ m ih =>
    simp only [pow_succ', Matrix.mul_apply]
    rw [sum_comm]
    simp only [← mul_sum,ih,mul_one,hr]

lemma ap_columns {μ : I → ℝ} (ha : ∀ i j, 0 ≤ A i j)
    (hm : ∀ i, 1/2 ≤ μ i ∧ μ i ≤ 1) (hs : ∀ j, ∑ i, μ i * A i j = μ j)
    (m : ℕ) (j : I) : ∑ i, (A^m) i j ≤ 2 := by
  have h : ∑ i, μ i * (A^m) i j = μ j := by
    induction m generalizing j with
    | zero => simp [Matrix.one_apply]
    | succ m ih =>
      simp only [pow_succ,Matrix.mul_apply,mul_sum,← mul_assoc]
      rw [sum_comm]
      simp only [← sum_mul,ih,hs]
  have hl : (1/2:ℝ) * ∑ i, (A^m) i j ≤ ∑ i, μ i * (A^m) i j := by
    rw [mul_sum]
    exact sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hm i).1 (ap_nn ha _ _ _)
  linarith only [hl,h,(hm j).2]

private theorem slide (A : Matrix I I ℝ) (x y : I) (t : ℕ) (s : Finset ℕ)
    (f : ℕ → ℕ) (a : ℕ) :
    (∑ r ∈ s, (A^(f r+a) * lazyQ A^(t+1)) x y) =
    (1/2:ℝ) * ((∑ r ∈ s, (A^(f r+a) * lazyQ A^t) x y) +
      ∑ r ∈ s, (A^(f r+(a+1)) * lazyQ A^t) x y) := by
  rw [← sum_add_distrib,mul_sum]
  apply sum_congr rfl
  intro r _
  rw [pow_succ' (lazyQ A),← mul_assoc, lazyQ, Matrix.mul_smul, Matrix.smul_mul,
    Matrix.smul_apply,smul_eq_mul,mul_add,mul_one,add_mul,Matrix.add_apply,
    ← Nat.add_assoc, pow_succ A (f r+a)]

theorem lazy_window (A : Matrix I I ℝ) (x y : I) (t : ℕ) (s : Finset ℕ)
    (f : ℕ → ℕ) (a : ℕ) (lo hi : ℝ)
    (hl : ∀ i : ℕ, a ≤ i → i ≤ a+t →
      lo ≤ ∑ r ∈ s, (A^(f r+i)) x y ∧ (∑ r ∈ s, (A^(f r+i)) x y) ≤ hi) :
    lo ≤ (∑ r ∈ s, (A^(f r+a) * lazyQ A^t) x y) ∧
    (∑ r ∈ s, (A^(f r+a) * lazyQ A^t) x y) ≤ hi := by
  induction t generalizing a with
  | zero => simpa using hl a le_rfl le_rfl
  | succ t ih =>
    have h₁ := ih a (fun i h h' => hl i h (by omega))
    have h₂ := ih (a+1) (fun i h h' => hl i (by omega) (by omega))
    rw [slide]
    constructor <;> linarith only [h₁.1,h₁.2,h₂.1,h₂.2]

def Mixed (A : Matrix I I ℝ) (t : ℕ) : Prop :=
  ∀ x y, 1/(4*(Fintype.card I:ℝ)) ≤ ((lazyQ A)^t) x y ∧
    ((lazyQ A)^t) x y ≤ 4/(Fintype.card I:ℝ)

variable {t : ℕ}
lemma Mixed.window (ha : ∀ i j, 0 ≤ A i j) (hr : ∀ i, ∑ j, A i j = 1)
    (hm : Mixed A t) (m : ℕ) (x y : I) :
    1/(4*(Fintype.card I:ℝ)) ≤ (A^m * lazyQ A^t) x y ∧
    (A^m * lazyQ A^t) x y ≤ 4/(Fintype.card I:ℝ) := by
  rw [Matrix.mul_apply]
  constructor
  · exact (show _ = ∑ i, (A^m) x i * (1/(4*(Fintype.card I:ℝ))) by
      rw [← sum_mul,ap_rows hr,one_mul]).trans_le
      (sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hm i y).1 (ap_nn ha _ _ _))
  · exact (sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hm i y).2
      (ap_nn ha m x i)).trans_eq (by rw [← sum_mul,ap_rows hr,one_mul])

#print axioms lazy_window
end
end Erdos585.Switching
