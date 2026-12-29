/- Apache-2.0. Local return and exposure bounds in the two time directions. -/
import PairTreeBase

namespace Erdos585.Switching
open SimpleGraph Finset Matrix
variable {I V : Type} [Fintype I] [DecidableEq I] [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj]
  {Q : Matrix I I ℝ} {a : ℝ} {u : ℕ}

theorem inside_ball {x y : V} (p : H.Walk x y) :
    x ∈ Energy.ball H y p.length := by
  induction p with
  | nil => simp [Energy.ball]
  | cons h _ ih => exact Energy.near H ih h

omit [Fintype I] [DecidableEq I] in
private lemma local_sum (S : Finset I) (f : I → ℝ) (v : I → Prop) [DecidablePred v]
    {k : ℕ} {b : ℝ} (hb : 0 ≤ b)
    (hs : #(S.filter v) ≤ 10*(4*k+1)) (hf : ∀ j, 0 < f j → f j ≤ b ∧ v j) :
    (∑ j ∈ S, f j) ≤ 10*(4*(k:ℝ)+1)*b := by
  calc
    _ ≤ ∑ j ∈ S, if v j then b else 0 := by
      apply sum_le_sum
      intro j _
      by_cases h : 0 < f j
      · rw [ite_eq_left (hf j h).2]
        exact (hf j h).1
      · exact (le_of_not_gt h).trans (by split <;> first | exact hb | exact le_rfl)
    _ ≤ _ := by
      rw [← sum_filter,sum_const,nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast hs) hb

theorem pair_tree (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
    (hg : Split.NoShort H (4*u+4)) (hq : ∀ i j, 0 ≤ Q i j ∧ Q i j ≤ a)
    (hz : ∀ i, Q i i = 0) (he : ∀ i j, 0 < Q i j → H.Adj (l i) (r j))
    (S : Finset I) (hs : ∀ i k, 0 < k → k ≤ u →
      #(S.filter fun j => l j ∈ Energy.ball H (l i) (2*k)) ≤ 10*(4*k+1))
    (k : ℕ) (hk : 0 < k) (hu : k ≤ u) (i : I) :
    (Q^k) i i = 0 ∧ (∀ j, (Q^k) i j ≤ a^k) ∧
    (∑ j ∈ S, (Q^k) i j) ≤ 10*(4*(k:ℝ)+1)*a^k ∧
    (∑ j ∈ S, (Q^k) j i) ≤ 10*(4*(k:ℝ)+1)*a^k := by
  have hroute := single_route l r hsep hm hg hq hz he k hu
  have hka : 0 ≤ a^k := pow_nonneg ((hq i i).1.trans (hq i i).2) k
  refine ⟨?_,?_,?_,?_⟩
  · apply le_antisymm _ (pow_apply_nonneg (fun i j => (hq i j).1) _ i i)
    by_contra! h
    obtain ⟨_,_,_,_,hne,_⟩ := hroute _ _ h
    exact hne hk rfl
  · intro j
    by_cases h : 0 < (Q^k) i j
    · exact (hroute _ _ h).1
    · exact (le_of_not_gt h).trans hka
  · refine local_sum S _ _ hka (hs i k hk hu) ?_
    intro j hj
    obtain ⟨hb,p,hp,_⟩ := hroute _ _ hj
    have hv := inside_ball p.reverse
    rw [Walk.length_reverse,hp] at hv
    exact ⟨hb,hv⟩
  · refine local_sum S _ _ hka (hs i k hk hu) ?_
    intro j hj
    obtain ⟨hb,p,hp,_⟩ := hroute _ _ hj
    have hv := inside_ball p
    rw [hp] at hv
    exact ⟨hb,hv⟩

#print axioms inside_ball
#print axioms pair_tree
end Erdos585.Switching
