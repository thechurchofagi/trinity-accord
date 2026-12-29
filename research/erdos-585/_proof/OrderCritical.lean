/- Apache-2.0. The two remaining goals are explicit proposition arguments. -/
import Critical
namespace Erdos585
open Filter Asymptotics Erdos585.Dense

theorem upper_of_core (low : CoreToHost) (ham : NoSparseTrap) :
    (fun n:ℕ => (maxEdges n:ℝ)) =O[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  obtain ⟨h,ht⟩ := critical_threshold low ham
  apply IsBigO.of_bound (384*(h:ℝ)^2)
  filter_upwards [ht,groups_le] with n hn hg
  rw [Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ maxEdges n)]
  have H : (maxEdges n:ℝ) ≤ 4*(n:ℝ)*(12*(h:ℝ)^2*groups n) := by
    unfold width at hn
    exact_mod_cast hn.le
  refine H.trans (le_trans ?_ (mul_le_mul_of_nonneg_left (Real.le_norm_self _) (by positivity)))
  linarith only [mul_le_mul_of_nonneg_left hg (by positivity : (0:ℝ) ≤ (n:ℝ)*(h:ℝ)^2)]

theorem order_of_core (low : CoreToHost) (ham : NoSparseTrap) :
    (fun n : ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  ⟨upper_of_core low ham, lower_order⟩

#print axioms upper_of_core
#print axioms order_of_core
end Erdos585
