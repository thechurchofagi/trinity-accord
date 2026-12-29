/- Apache-2.0. Repeated vertices cost little relative to t/N. -/
import ShortProduct
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

variable {t : ℕ} {b : ℝ}
lemma small_repeats (hm : Mixed A t) (ha : ∀ i j, 0 ≤ A i j)
    (hr : ∀ i, ∑ j, A i j = 1)
    (hc : ∀ n : ℕ, ∀ j, ∑ i, (A^n) i j ≤ 2)
    (hd : ∀ i n, 0 < n → (A^n) i i ≤ b) (hb : 0 ≤ b)
    (he : (5*(t:ℝ))^2*b ≤ 1/10000) (x : I) :
    (∑ l ∈ repeatAt I (far t) (wide t) (wide t), pathWt A x l x) ≤ rate I t / 100 ∧
    (∑ l ∈ repeatAt I (wide t) (far t) (wide t), pathWt A x l x) ≤ rate I t / 100 ∧
    (∑ l ∈ repeatAt I (wide t) (wide t) (far t), pathWt A x l x) ≤ rate I t / 100 := by
  have h0 : 0 ≤ rate I t := by unfold rate; positivity
  have hf (i j : I) : mass A (far t) i j ≤ 20*rate I t := hm.upper ha hr i j 1
  have hε := mul_le_mul_of_nonneg_left he h0
  have hm' := m_diag hd t
  refine ⟨(repeat_cost ha x _ _ _).trans ?_,(repeat_cost ha x _ _ _).trans ?_,
    (repeat_cost ha x _ _ _).trans ?_⟩
  · have h := m_sep (fun i => hm' i) (fun i => m_nn ha (wide t) i x)
      (by positivity) (m_cols hc t x)
    apply (m_sep (hf x) (fun i => mul_nonneg (m_nn ha _ i i) (m_nn ha _ i x))
      (by positivity) h).trans
    linarith only [hε,h0]
  · have h := m_sep (fun i => hf i i) (fun i => mul_nonneg (m_nn ha _ x i) (m_nn ha _ i x))
      (by positivity) (m_prod hd t x)
    apply le_trans _ (h.trans (by linarith only [hε,h0] : _ ≤ rate I t / 100))
    exact le_of_eq (sum_congr rfl fun _ _ => by ring)
  · have h := m_sep hm' (fun i => m_nn ha (wide t) x i)
      (by positivity) (m_rows hr t x).le
    have hr' := m_sep (fun i => hf i x) (fun i => mul_nonneg (m_nn ha _ i i) (m_nn ha _ x i))
      (by positivity) h
    apply le_trans _ (hr'.trans (by linarith only [hε,h0] : _ ≤ rate I t / 100))
    exact le_of_eq (sum_congr rfl fun _ _ => by ring)

lemma small_hits (hm : Mixed A t) (ha : ∀ i j, 0 ≤ A i j)
    (hr : ∀ i, ∑ j, A i j = 1) (x : I) (F : Finset I)
    (ho : ∑ i ∈ F, mass A (wide t) x i ≤ 1/1000)
    (hi : ∑ i ∈ F, mass A (wide t) i x ≤ 1/1000) :
    (∑ l ∈ hit F (far t) (wide t), pathWt A x l x) ≤ rate I t / 50 ∧
    (∑ l ∈ hit F (wide t) (far t), pathWt A x l x) ≤ rate I t / 50 := by
  have h0 : 0 ≤ rate I t := by unfold rate; positivity
  have hf (i j : I) : mass A (far t) i j ≤ 20*rate I t := hm.upper ha hr i j 1
  constructor
  · apply (hit_cost ha x _ _ _).trans
    exact (m_sep (hf x) (fun i => m_nn ha _ i x) (by positivity) hi).trans_eq (by ring)
  · apply (hit_cost ha x _ _ _).trans
    simp_rw [mul_comm (mass A (wide t) x _)]
    exact (m_sep (fun i => hf i x) (fun i => m_nn ha _ x i) (by positivity) ho).trans_eq (by ring)

#print axioms small_repeats
#print axioms small_hits
end
end Erdos585.Switching
