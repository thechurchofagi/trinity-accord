/- Apache-2.0. Graph form of the sharp upper bound, and the weaker
   logarithmic upper bound in Formal Conjectures. The final K5 test is
   from the Formal Conjectures Authors (2026), ErdosProblems/585.lean,
   Git blob de5b0cbcde9fa7c41d07167f12b80e6fd34d9614, Apache-2.0. -/
import Solution585

open Filter Asymptotics SimpleGraph
namespace Erdos585
noncomputable section

/-- A graph with at least C n log log n edges contains the required two cycles. -/
theorem upper_sharp :
    ∃ c : ℝ, 0 < c ∧ ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      c * (n : ℝ) * Real.log (Real.log n) ≤ G.edgeSet.ncard →
      HasTwoEdgeDisjointCyclesSameVertexSet G := by
  obtain ⟨C,hC⟩ := order_585.1
  have hlog : Tendsto (fun n : ℕ => Real.log (Real.log n)) atTop atTop :=
    Real.tendsto_log_atTop.comp (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop)
  refine ⟨|C|+1,by positivity,?_⟩
  filter_upwards [hC.bound,hlog.eventually (eventually_gt_atTop 0),
    eventually_gt_atTop 0] with n h hn hn'
  change 0 < Real.log (Real.log n) at hn
  change ‖(maxEdges n:ℝ)‖ ≤ C*‖(n:ℝ)*Real.log (Real.log n)‖ at h
  have hp : 0 < (n:ℝ)*Real.log (Real.log n) := by positivity
  rw [Real.norm_of_nonneg (Nat.cast_nonneg _),Real.norm_of_nonneg hp.le] at h
  intro G hg
  by_contra hG
  have he : G.edgeSet.ncard ≤ maxEdges n :=
    le_csSup (bounded n) (show Realized n G.edgeSet.ncard from ⟨G,hG,rfl⟩)
  rw [mul_assoc] at hg
  exact (mul_lt_mul_of_pos_right (lt_add_of_le_of_pos (le_abs_self C) zero_lt_one) hp).not_ge
    (hg.trans ((Nat.cast_le.mpr he).trans h))

theorem erdos_585.variants.upper_bound :
    ∃ t c : ℝ, 0 < c ∧ ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      c * (n : ℝ) * (Real.log n) ^ t ≤ G.edgeSet.ncard →
      HasTwoEdgeDisjointCyclesSameVertexSet G := by
  obtain ⟨c,hc,h⟩ := upper_sharp
  refine ⟨1,c,hc,?_⟩
  filter_upwards [h,eventually_gt_atTop 1] with n hn hn'
  intro G hg
  apply hn G
  rw [Real.rpow_one] at hg
  have hp := Real.log_pos (by exact_mod_cast hn' : (1:ℝ) < n)
  have he : Real.log (Real.log n) ≤ Real.log n := by linarith only [Real.log_le_sub_one_of_pos hp]
  exact (mul_le_mul_of_nonneg_left he (by positivity)).trans hg

theorem hasTwoEdgeDisjointCyclesSameVertexSet_top_five :
    HasTwoEdgeDisjointCyclesSameVertexSet (⊤ : SimpleGraph (Fin 5)) := by
  refine ⟨0, 0,
    .cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 0 1)
      (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 1 2)
        (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 2 3)
          (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 3 4)
            (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 4 0) .nil)))),
    .cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 0 2)
      (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 2 4)
        (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 4 1)
          (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 1 3)
            (.cons (by decide : (⊤ : SimpleGraph (Fin 5)).Adj 3 0) .nil)))),
    ?_, ?_, ?_, ?_⟩
  · rw [Walk.isCycle_def, Walk.isTrail_def]
    exact ⟨by decide, by simp, by decide⟩
  · rw [Walk.isCycle_def, Walk.isTrail_def]
    exact ⟨by decide, by simp, by decide⟩
  · ext w
    fin_cases w <;> simp
  · exact List.disjoint_toFinset_iff_disjoint.mp (by decide)


#print axioms upper_sharp
#print axioms erdos_585.variants.upper_bound
#print axioms hasTwoEdgeDisjointCyclesSameVertexSet_top_five
end
end Erdos585
