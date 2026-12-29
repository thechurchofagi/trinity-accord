/- Apache-2.0. Attach the independently formalized PRS lower bound.
   The upper bound still has three explicit hypotheses. -/
import Growth
import LowerPRS
namespace Erdos585
open Filter Asymptotics Erdos585.Dense
noncomputable section

theorem lower_order :
    (fun n:ℕ => (n:ℝ) * Real.log (Real.log n)) =O[atTop] (fun n => (maxEdges n : ℝ)) := by
  obtain ⟨c,hc,ht⟩ := erdos_585.variants.lower_bound
  have t : Tendsto (fun n:ℕ => Real.log (Real.log n)) atTop atTop :=
    Real.tendsto_log_atTop.comp (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop)
  apply IsBigO.of_bound c⁻¹
  filter_upwards [ht,t.eventually (eventually_ge_atTop 0)] with n hn hlog
  obtain ⟨G,hG,he⟩ := hn
  have hx : G.edgeSet.ncard ≤ maxEdges n :=
    le_csSup (bounded n) (show Realized n G.edgeSet.ncard from ⟨G,hG,rfl⟩)
  change 0 ≤ Real.log (Real.log n) at hlog
  rw [Real.norm_of_nonneg (mul_nonneg (Nat.cast_nonneg _) hlog),
    Real.norm_of_nonneg (Nat.cast_nonneg _),le_inv_mul_iff₀ hc,← mul_assoc]
  exact he.trans (Nat.cast_le.mpr hx)

theorem order_of_three_inputs (low : LowExtraction) (high : HighExtraction) (ham : NoStandoff) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  theta_of_inputs low high ham lower_order

#print axioms lower_order
#print axioms order_of_three_inputs
end
end Erdos585
