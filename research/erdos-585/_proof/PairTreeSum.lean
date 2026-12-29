/- Apache-2.0. Two-sided estimates for paths hitting a fixed partially
   exposed matching. All times in the interval are covered simultaneously. -/
import PairTreeCost

namespace Erdos585.Switching
open SimpleGraph Matrix Finset
variable {I V : Type} [Fintype I] [DecidableEq I] [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj]
  {Q : Matrix I I ℝ} {a : ℝ} {u t : ℕ} {S : Finset I}

omit [Fintype I] in
private lemma with_start (x : I) (f : I → ℝ) {A B : ℝ}
    (h : ∑ i ∈ S, f i ≤ A) (h0 : 0 ≤ f x) (hb : f x ≤ B) :
    ∑ i ∈ insert x S, f i ≤ A + B := by
  by_cases hx : x ∈ S
  · rw [insert_eq_of_mem hx]
    exact le_trans h (le_add_of_nonneg_right (h0.trans hb))
  · rw [sum_insert hx,add_comm]
    exact add_le_add h hb

theorem ShortMass.sum (h : ShortMass Q S a u) (hq : ∀ i j, 0 ≤ Q i j)
    (hr : ∀ i, ∑ j, Q i j = 1) (hc : ∀ m : ℕ, ∀ j, ∑ i, (Q^m) i j ≤ 2)
    (ha : 0 ≤ a) (ha' : a ≤ 1/1000000) (hu : 1 ≤ u) (ht : 1 ≤ t)
    (hsmall : (5*(t:ℝ))^3 * (1000*(u:ℝ)+1000)*a^u ≤ 1/100000) (x : I) :
    (∑ i ∈ insert x S, ∑ r ∈ range (5*t), (Q^(r+1)) x i) ≤ 1/1000 ∧
    (∑ i ∈ insert x S, ∑ r ∈ range (5*t), (Q^(r+1)) i x) ≤ 1/1000 := by
  let B := 20*(4*(u:ℝ)+1)*a^u
  let A (k : ℕ) := (1/2:ℝ)^k * (50*a)
  have bound (k : ℕ) :
      (∑ i ∈ S, (Q^(k+1)) x i) ≤ A k + B ∧ (∑ i ∈ S, (Q^(k+1)) i x) ≤ A k + B := by
    rcases Nat.le_total (k+1) u with hk|hk
    · obtain ⟨_,_,h₁,h₂⟩ := h _ (Nat.succ_pos k) hk x
      have hz := (short_decay ha ha' k).trans (le_add_of_nonneg_right
        (by unfold B; positivity : 0 ≤ B))
      exact ⟨h₁.trans hz,h₂.trans hz⟩
    · obtain ⟨_,h₁,h₂⟩ := h.after hq hr hc ha hu hk x
      have hz : B ≤ A k + B := le_add_of_nonneg_left (by unfold A; positivity)
      exact ⟨h₁.trans hz,h₂.trans hz⟩
  constructor
  · rw [sum_comm]
    apply le_trans _ (exposure_total ha ha' ht hsmall)
    apply sum_le_sum
    intro k _
    rw [← add_assoc]
    exact with_start x _ (bound k).1 (ap_nn hq _ _ _) (h.returns hq hr hc ha hu x _ (Nat.succ_pos k))
  · rw [sum_comm]
    apply le_trans _ (exposure_total ha ha' ht hsmall)
    apply sum_le_sum
    intro k _
    rw [← add_assoc]
    exact with_start x _ (bound k).2 (ap_nn hq _ _ _) (h.returns hq hr hc ha hu x _ (Nat.succ_pos k))

theorem pair_tree_sum (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
    (hg : Split.NoShort H (4*u+4)) (hq : ∀ i j, 0 ≤ Q i j ∧ Q i j ≤ a)
    (hz : ∀ i, Q i i = 0) (he : ∀ i j, 0 < Q i j → H.Adj (l i) (r j))
    (S : Finset I) (hs : ∀ i k, 0 < k → k ≤ u →
      #(S.filter fun j => l j ∈ Energy.ball H (l i) (2*k)) ≤ 10*(4*k+1))
    (hr : ∀ i, ∑ j, Q i j = 1) (hc : ∀ m : ℕ, ∀ j, ∑ i, (Q^m) i j ≤ 2)
    (ha : 0 ≤ a) (ha' : a ≤ 1/1000000) (hu : 1 ≤ u) (ht : 1 ≤ t)
    (hsmall : (5*(t:ℝ))^3 * (1000*(u:ℝ)+1000)*a^u ≤ 1/100000) (x : I) :
    (∀ i n, 0 < n → (Q^n) i i ≤ a^u) ∧
    (∑ i ∈ insert x S, ∑ r ∈ range (5*t), (Q^(r+1)) x i) ≤ 1/1000 ∧
    (∑ i ∈ insert x S, ∑ r ∈ range (5*t), (Q^(r+1)) i x) ≤ 1/1000 := by
  have h : ShortMass Q S a u := pair_tree l r hsep hm hg hq hz he S hs
  have h0 : ∀ i j, 0 ≤ Q i j := fun i j => (hq i j).1
  exact ⟨h.returns h0 hr hc ha hu,h.sum h0 hr hc ha ha' hu ht hsmall x⟩

#print axioms ShortMass.sum
#print axioms pair_tree_sum
end Erdos585.Switching
