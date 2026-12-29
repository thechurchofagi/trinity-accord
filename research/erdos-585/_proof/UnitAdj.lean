/- Apache-2.0. The normalized adjacency fixes the scaled constant mode. -/
import Normalize
open Matrix Finset SimpleGraph
namespace Erdos585.Bands
noncomputable section
variable {V : Type*} [Fintype V]

theorem norm_constant (G : SimpleGraph V) [DecidableRel G.Adj]
    (hd : ∀v, 0 < G.degree v) (a : ℝ) :
    normAdj G *ᵥ scale G (fun _ => a) = scale G (fun _ => a) := by
  have hs (v : V) : 0 < Real.sqrt (G.degree v : ℝ) := Real.sqrt_pos.mpr (by exact_mod_cast hd v)
  funext v
  change (∑ u, normAdj G v u * scale G (fun _ => a) u) = Real.sqrt (G.degree v : ℝ) * a
  have hv := hs v
  calc
    _ = ∑ u, if G.Adj v u then a / Real.sqrt (G.degree v : ℝ) else 0 := by
      apply sum_congr rfl
      intro u _
      simp only [normAdj, of_apply, scale]
      split
      · have hu := hs u
        field_simp
      · ring
    _ = _ := by
      have hh : (univ.filter fun u => G.Adj v u) = G.neighborFinset v := by
        ext u
        simp [mem_neighborFinset]
      rw [← sum_filter, hh, sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree]
      rw [← mul_div_assoc, div_eq_iff hv.ne', mul_right_comm, Real.mul_self_sqrt (by positivity)]
#print axioms norm_constant
end
end Erdos585.Bands
