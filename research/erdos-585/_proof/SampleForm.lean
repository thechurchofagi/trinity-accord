/- Apache-2.0. Quadratic lower bound on the high part of a sampled function. -/
import RepairJoint

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V]

def sampleMass (G : SimpleGraph V) [DecidableRel G.Adj] (q : V → ℝ) (S : Finset V)
    (h : V → ℝ) := ∑ v, (G.degree v:ℝ)*bit S v*q v*(h v)^2

def liftH (q : V → ℝ) (S : Finset V) (h : V → ℝ) (v : V) := bit S v*q v*h v

theorem lift_bound (G : SimpleGraph V) [DecidableRel G.Adj] {q : V → ℝ}
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3) (S : Finset V) (h : V → ℝ) :
    scale G (liftH q S h) ⬝ᵥ scale G (liftH q S h) ≤ 3 * sampleMass G q S h := by
  unfold sampleMass dotProduct
  rw [mul_sum]
  apply sum_le_sum
  intro v _
  simp only [scale,liftH,← sq,mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)]
  by_cases hv : v ∈ S
  · simp only [bit,ite_eq_left hv,one_pow,one_mul,mul_one]
    have he := mul_le_mul_of_nonneg_right (hq v).2 (hq v).1
    linarith only [mul_le_mul_of_nonneg_left he (mul_nonneg (Nat.cast_nonneg (G.degree v)) (sq_nonneg (h v)))]
  · simp [bit,hv]

omit [DecidableEq V] in
theorem scale_product (G : SimpleGraph V) [DecidableRel G.Adj]
    (hdeg : ∀ v, 0 < G.degree v) (f g : V → ℝ) :
    scale G f ⬝ᵥ (normAdj G *ᵥ scale G g) = ∑ v, ∑ u ∈ G.neighborFinset v, f v * g u := by
  have hs (v : V) : 0 < Real.sqrt (G.degree v:ℝ) :=
    Real.sqrt_pos.mpr (by exact_mod_cast hdeg v)
  apply sum_congr rfl
  intro v _
  have hh : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
  change scale G f v * (∑ u, normAdj G v u * scale G g u) = _
  rw [hh, sum_filter, mul_sum]
  apply sum_congr rfl
  intro u _
  simp only [scale, normAdj, of_apply]
  split
  · have hv := hs v
    have hu := hs u
    field_simp
  · ring

theorem trial_eq (G : SimpleGraph V) [DecidableRel G.Adj] (hdeg : ∀ v, 0 < G.degree v)
    (q : V → ℝ) (S : Finset V) (h : V → ℝ) :
    trialEnergy G q S h =
      (∑ v, (∑ i ∈ (G.neighborFinset v).filter (·∈S), q i) * bit S v * q v * (h v)^2) -
      scale G (liftH q S h) ⬝ᵥ (normAdj G *ᵥ scale G (liftH q S h)) := by
  let b := fun v i => bit S v * bit S i * q v * q i * (h v)^2
  have hl : (∑ v, (∑ i ∈ (G.neighborFinset v).filter (·∈S), q i) * bit S v * q v * (h v)^2) =
      ∑ v, ∑ i ∈ G.neighborFinset v, b v i := by
    apply sum_congr rfl
    intro v _
    rw [sum_filter,sum_mul,sum_mul,sum_mul]
    apply sum_congr rfl
    intro i _
    by_cases hi : i ∈ S
    · simp only [ite_eq_left hi,b,show bit S i = 1 by simp [bit,hi]]
      ring
    · simp [b,bit,hi]
  have hr : (∑ v, ∑ i ∈ G.neighborFinset v, b v i) =
      ∑ v, ∑ i ∈ G.neighborFinset v, b i v := by
    have hh (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
    simp_rw [hh,sum_filter]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    apply sum_congr rfl
    intro v _
    simp only [G.adj_comm v i]
  rw [trialEnergy,div_eq_iff (by norm_num : (2:ℝ) ≠ 0),hl,scale_product G hdeg]
  rw [show ∀ a b : ℝ, (a - b) * 2 = a + a - 2*b by intro a b; ring]
  conv_rhs => arg 1; arg 2; rw [hr]
  rw [← sum_add_distrib,mul_sum,← sum_sub_distrib]
  apply sum_congr rfl
  intro v _
  rw [← sum_add_distrib,mul_sum,← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  unfold b liftH
  ring

theorem sample_high (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    {S : Finset V} (hs : Rows G S D) (h : V → ℝ)
    (hp : let w := liftH (invRate G D) S h
          scale G w ⬝ᵥ (normAdj G *ᵥ scale G w) ≤ 1/12 * (scale G w ⬝ᵥ scale G w)) :
    1/2 * sampleMass G (invRate G D) S h ≤ trialEnergy G (invRate G D) S h := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hpos : ∀ v, 0 < G.degree v := by
    intro v
    exact_mod_cast (lt_of_lt_of_le (by positivity) (hdeg v).1 : 0 < (G.degree v:ℝ))
  have he : D^(-(1:ℝ)/16) ≤ 1/4 := by
    have hl : (2:ℝ)^32 ≤ D :=
      (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 32 ≤ 2000)).trans hd
    rw [neg_div, Real.rpow_neg hD.le, ← one_div]
    apply one_div_le_one_div_of_le (by norm_num)
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hl (by norm_num : (0:ℝ) ≤ 1/16))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    norm_num
  have hq := fun i => (inv_bounds G hd hdeg i).2
  have hdiag : (3:ℝ)/4 * sampleMass G (invRate G D) S h ≤
      ∑ v, (∑ i ∈ (G.neighborFinset v).filter (·∈S), invRate G D i) *
        bit S v * invRate G D v * (h v)^2 := by
    rw [sampleMass,mul_sum]
    apply sum_le_sum
    intro v _
    have hv : 3/4 * (G.degree v:ℝ) ≤ ∑ i ∈ (G.neighborFinset v).filter (·∈S), invRate G D i := by
      have ht := (abs_le.mp ((hs v).trans
        (mul_le_mul_of_nonneg_right he (Nat.cast_nonneg _)))).1
      dsimp only at ht
      unfold invRate
      linarith only [ht]
    have hb : 0 ≤ bit S v := by unfold bit; split <;> norm_num
    rw [← mul_assoc,← mul_assoc,← mul_assoc]
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hv hb) (hq v).1) (sq_nonneg _)
  rw [trial_eq G hpos]
  dsimp only at hp
  linarith only [hp,hdiag,lift_bound G hq S h]

#print axioms lift_bound
#print axioms scale_product
#print axioms trial_eq
#print axioms sample_high
end
end Erdos585.Common
