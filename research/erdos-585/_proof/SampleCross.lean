/- Apache-2.0. Polarization for the sampled energy and its normalized drift. -/
import RepairJoint

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
variable {V : Type*} [DecidableEq V] [Fintype V]

omit [DecidableEq V] in
private lemma mixed_degree (G : SimpleGraph V) [DecidableRel G.Adj] (w g : V → ℝ) :
    scale G w ⬝ᵥ scale G g = ∑ v, w v * ((G.degree v:ℝ) * g v) := by
  apply sum_congr rfl
  intro v _
  unfold scale
  rw [mul_mul_mul_comm, Real.mul_self_sqrt (Nat.cast_nonneg _)]
  ring

omit [DecidableEq V] in
private lemma mixed_adj (G : SimpleGraph V) [DecidableRel G.Adj]
    (hd : ∀ v, 0 < G.degree v) (w g : V → ℝ) :
    scale G w ⬝ᵥ (normAdj G *ᵥ scale G g) =
      ∑ v, w v * ∑ i ∈ G.neighborFinset v, g i := by
  have hp (v : V) : 0 < Real.sqrt (G.degree v:ℝ) :=
    Real.sqrt_pos.mpr (by exact_mod_cast hd v)
  apply sum_congr rfl
  intro v _
  change scale G w v * (∑ i, normAdj G v i * scale G g i) = _
  have he : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
  rw [he, sum_filter, mul_sum, mul_sum]
  apply sum_congr rfl
  intro i _
  simp only [scale,normAdj,of_apply]
  split
  · have hv := hp v
    have hi := hp i
    field_simp
  · ring

private lemma mixed_sum (G : SimpleGraph V) [DecidableRel G.Adj]
    (hd : ∀ v, 0 < G.degree v) (q : V → ℝ) (S : Finset V) (w g : V → ℝ) :
    scale G w ⬝ᵥ scale G g - scale G w ⬝ᵥ (normAdj G *ᵥ scale G g) +
      scale G w ⬝ᵥ scale G (drift G q S g) =
      ∑ v, ∑ i ∈ G.neighborFinset v, w v * (bit S i * q i) * (g v - g i) := by
  rw [mixed_degree, mixed_adj G hd, mixed_degree, ← sum_sub_distrib, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  have hp : 0 < (G.degree v:ℝ) := by exact_mod_cast hd v
  have he : (G.degree v:ℝ) * g v = ∑ _i ∈ G.neighborFinset v, g v := by simp
  rw [drift, mul_div_cancel₀ _ hp.ne', he, mul_sum, mul_sum, mul_sum,
    ← sum_sub_distrib, ← sum_add_distrib]
  exact sum_congr rfl fun _ _ => by ring

theorem trial_add (G : SimpleGraph V) [DecidableRel G.Adj] (hd : ∀ v, 0 < G.degree v)
    (q : V → ℝ) (S : Finset V) (g h : V → ℝ) :
    let w := fun v => bit S v*q v*h v
    trialEnergy G q S (g+h) = trialEnergy G q S g + trialEnergy G q S h +
      2 * (scale G w ⬝ᵥ scale G g - scale G w ⬝ᵥ (normAdj G *ᵥ scale G g) +
        scale G w ⬝ᵥ scale G (drift G q S g)) := by
  intro w
  let F (v i : V) := w v * (bit S i * q i) * (g v - g i)
  have hs : (∑ v, ∑ i ∈ G.neighborFinset v, F i v) =
      ∑ v, ∑ i ∈ G.neighborFinset v, F v i := by
    have hh (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
    simp_rw [hh, sum_filter]
    rw [sum_comm]
    apply sum_congr rfl
    intro v _
    apply sum_congr rfl
    intro i _
    simp only [adj_comm (G := G) (u := i) (v := v)]
  rw [mixed_sum G hd]
  have hs' : 2 * (∑ v, ∑ i ∈ G.neighborFinset v, w v * (bit S i * q i) * (g v - g i)) =
      (∑ v, ∑ i ∈ G.neighborFinset v, F v i) +
      ∑ v, ∑ i ∈ G.neighborFinset v, F i v := by
    rw [hs, two_mul]
  rw [hs', trialEnergy, trialEnergy, trialEnergy, sum_div, sum_div, sum_div,
      ← sum_add_distrib, ← sum_add_distrib, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  rw [sum_div, sum_div, sum_div, ← sum_add_distrib, ← sum_add_distrib, ← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  simp only [F, w, Pi.add_apply]
  ring

#print axioms trial_add
end Erdos585.Common
