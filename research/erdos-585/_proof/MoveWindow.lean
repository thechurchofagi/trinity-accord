/- Apache-2.0. Lower and upper sums over actual, non-lazy move counts. -/
import SlideWindow
namespace Erdos585.Switching
open Matrix Finset
noncomputable section

def wide (t : ℕ) := range (5*t)
def far (t : ℕ) := Ico t (5*t)
def band (t : ℕ) := Ico (3*t) (5*t)
def rate (I : Type) [Fintype I] (t : ℕ) := (t:ℝ) / (Fintype.card I:ℝ)

variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ} {t : ℕ}

private lemma move_shift (A : Matrix I I ℝ) (x y : I) (k a b i : ℕ) :
    (∑ r ∈ Ico a b, (A^(r+k+i)) x y) =
      ∑ r ∈ Ico (a+i) (b+i), (A^(r+k)) x y := by
  rw [← sum_Ico_add' (fun r => (A^(r+k)) x y)]
  apply sum_congr rfl
  intro r _
  rw [Nat.add_right_comm]

theorem Mixed.lower (hm : Mixed A t) (ha : ∀ i j, 0 ≤ A i j)
    (hr : ∀ i, ∑ j, A i j = 1) (x y : I) :
    rate I t / 4 ≤ ∑ r ∈ band t, (A^(r+1)) x y := by
  let B := ∑ r ∈ band t, (A^(r+1)) x y
  have h (i : ℕ) (_ : 0 ≤ i) (hi : i ≤ 0+t) :
      0 ≤ ∑ r ∈ Ico (3*t) (4*t), (A^(r+1+i)) x y ∧
      (∑ r ∈ Ico (3*t) (4*t), (A^(r+1+i)) x y) ≤ B := by
    rw [move_shift]
    refine ⟨sum_nonneg fun _ _ => ap_nn ha _ _ _,?_⟩
    unfold B band
    apply sum_le_sum_of_subset_of_nonneg _ (fun _ _ _ => ap_nn ha _ _ _)
    intro r hr'
    rw [mem_Ico] at hr' ⊢
    omega
  refine le_trans ?_ (lazy_window A x y t (Ico (3*t) (4*t)) (·+1) 0 0 B h).2
  refine le_trans ?_ (sum_le_sum (s := Ico (3*t) (4*t)) fun r _ =>
    (hm.window ha hr (r+1+0) x y).1)
  rw [sum_const,Nat.card_Ico,show 4*t-3*t=t by omega,nsmul_eq_mul,rate]
  exact le_of_eq (by ring)

theorem Mixed.upper (hm : Mixed A t) (ha : ∀ i j, 0 ≤ A i j)
    (hr : ∀ i, ∑ j, A i j = 1) (x y : I) (k : ℕ) :
    (∑ r ∈ far t, (A^(r+k)) x y) ≤ 20 * rate I t := by
  let B := ∑ r ∈ far t, (A^(r+k)) x y
  let D := ∑ r ∈ Ico 0 (6*t+1), (A^(r+k)) x y
  have h (i : ℕ) (_ : 0 ≤ i) (hi : i ≤ 0+t) :
      B ≤ ∑ r ∈ Ico 0 (5*t), (A^(r+k+i)) x y ∧
      (∑ r ∈ Ico 0 (5*t), (A^(r+k+i)) x y) ≤ D := by
    rw [move_shift]
    unfold B D far
    constructor <;> apply sum_le_sum_of_subset_of_nonneg _ (fun _ _ _ => ap_nn ha _ _ _)
    all_goals
      intro r hr'
      rw [mem_Ico] at hr' ⊢
      omega
  refine le_trans (lazy_window A x y t (Ico 0 (5*t)) (·+k) 0 B D h).1 ?_
  refine le_trans (sum_le_sum (s := Ico 0 (5*t)) fun r _ =>
    (hm.window ha hr (r+k+0) x y).2) ?_
  rw [sum_const,Nat.card_Ico,Nat.sub_zero,nsmul_eq_mul,rate]
  push_cast
  exact le_of_eq (by ring)

#print axioms Mixed.lower
#print axioms Mixed.upper
end
end Erdos585.Switching
