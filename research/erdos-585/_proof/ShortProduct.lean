/- Apache-2.0. Two short pieces together give a diagonal return. -/
import WordCover
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

variable {t : ℕ} {b : ℝ}

lemma m_nn (ha : ∀ i j, 0 ≤ A i j) (s : Finset ℕ) (x y : I) :
    0 ≤ mass A s x y := sum_nonneg fun _ _ => ap_nn ha _ _ _

lemma m_diag (hd : ∀ i n, 0 < n → (A^n) i i ≤ b) (t : ℕ) (x : I) :
    mass A (wide t) x x ≤ 5*(t:ℝ)*b := by
  apply (sum_le_sum (s:=wide t) fun i _ => hd x (i+1) (by omega)).trans
  simp [wide]

lemma m_prod (hd : ∀ i n, 0 < n → (A^n) i i ≤ b) (t : ℕ) (x : I) :
    (∑ v, mass A (wide t) x v * mass A (wide t) v x) ≤ (5*(t:ℝ))^2*b := by
  unfold mass
  simp only [sum_mul]
  simp only [mul_sum]
  rw [sum_comm]
  have h : ∀ i : ℕ, (∑ v, ∑ j ∈ wide t, (A^(i+1)) x v * (A^(j+1)) v x) ≤ 5*(t:ℝ)*b := by
    intro i
    rw [sum_comm]
    simp only [← Matrix.mul_apply,← pow_add]
    apply (sum_le_sum (s:=wide t) fun j _ => hd x (i+1+(j+1)) (by omega)).trans
    simp [wide]
  apply (sum_le_sum (s:=wide t) fun i _ => h i).trans
  rw [sum_const,nsmul_eq_mul,wide,card_range]
  push_cast
  exact le_of_eq (by ring)

lemma m_rows (hr : ∀ i, ∑ j, A i j = 1) (t : ℕ) (x : I) :
    ∑ v, mass A (wide t) x v = 5*(t:ℝ) := by
  unfold mass
  rw [sum_comm]
  simp [ap_rows hr,wide]

lemma m_cols (hc : ∀ n : ℕ, ∀ j, ∑ i, (A^n) i j ≤ 2) (t : ℕ) (x : I) :
    ∑ v, mass A (wide t) v x ≤ 5*(t:ℝ)*2 := by
  unfold mass
  rw [sum_comm]
  apply (sum_le_sum (s:=wide t) fun j _ => hc (j+1) x).trans
  simp [wide]

omit [Fintype I] [DecidableEq I] in
lemma m_sep {F : Finset I} {f g : I → ℝ} {u v : ℝ}
    (hf : ∀ i, f i ≤ u) (hg : ∀ i, 0 ≤ g i)
    (hu : 0 ≤ u) (hv : ∑ i ∈ F, g i ≤ v) : ∑ i ∈ F, f i * g i ≤ u*v := by
  apply le_trans _ (mul_le_mul_of_nonneg_left hv hu)
  rw [mul_sum]
  exact sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hf i) (hg i)

#print axioms m_prod
end
end Erdos585.Switching
