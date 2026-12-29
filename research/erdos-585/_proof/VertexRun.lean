/- Apache-2.0. Paired signs at vertices after one walk step. -/
import VertexCoeff
import IntegralPool

namespace Erdos585.Bands
open Energy Common Rademacher Matrix Finset SimpleGraph
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    [Fintype J] [DecidableEq J]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

def vr (G : SimpleGraph V) [DecidableRel G.Adj] (a : V → ℝ) (tag : V → J)
    (w : J → Bool) := W G *ᵥ (fun u => a u * sgn w (tag u))

theorem vc_run (G : SimpleGraph V) [DecidableRel G.Adj] (a : V → ℝ) (tag : V → J)
    (w : J → Bool) (n : ℕ) :
    run (vc G a tag n) w = W G^n *ᵥ vr G a tag w := by
  funext v
  rw [vr,mulVec_mulVec,← pow_succ]
  change (∑ j, sgn w j * vc G a tag n v j) = ∑ u, (W G^(n+1)) v u * (a u * sgn w (tag u))
  simp only [vc,sum_filter,mul_sum,mul_ite,mul_zero]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  simp only [sum_ite_eq,mem_univ,ite_true]
  ring

theorem vt_run (G : SimpleGraph V) [DecidableRel G.Adj] (a : V → ℝ) (tag : V → J)
    (w : J → Bool) (n : ℕ) :
    run (vt G a tag n) w = (∑ i∈range n, W G^i) *ᵥ vr G a tag w := by
  funext v
  simp only [run,vt,mul_sum,Matrix.sum_mulVec,Finset.sum_apply]
  rw [sum_comm]
  exact sum_congr rfl fun i _ => congrFun (vc_run G a tag w i) v

omit [DecidablePred right] in
theorem Host.vt_abs (H : Host G x y right b k r d D C)
    (a : V → ℝ) (tag : V → J) (w : J → Bool)
    (hz : ∀ v, |vr G a tag w v| ≤ 1) (n : ℕ) (v : V) :
    |run (vt G a tag n) w v| ≤ n := by
  rw [vt_run, Matrix.sum_mulVec, Finset.sum_apply]
  apply (abs_sum_le_sum_abs _ _).trans
  calc
    _ ≤ ∑ _i∈range n, (1:ℝ) := by
      apply sum_le_sum
      intro i _
      change |∑ t, (W G^i) v t * vr G a tag w t| ≤ 1
      apply (abs_sum_le_sum_abs _ _).trans
      apply le_trans _ (H.walk_sum i v).le
      apply sum_le_sum
      intro t _
      rw [abs_mul, abs_of_nonneg (walk_nonneg G i v t)]
      exact mul_le_of_le_one_right (walk_nonneg G i v t) (hz t)
    _ = _ := by simp

lemma vertex_tail {s:ℕ} (hs : 8 ≤ s) :
    8 * (↑(2^(s+4):ℕ):ℝ) * (32*(1/4:ℝ)^(8*s)) ≤ (1/((2:ℝ)^s)^4)^2 := by
  have hX : (256:ℝ) ≤ 2^s := (show (256:ℝ) = 2^8 by norm_num).le.trans
    (pow_le_pow_right₀ (by norm_num) hs)
  have hp : (1/4:ℝ)^(8*s) = 1/((2:ℝ)^s)^16 := by
    rw [div_pow,one_pow,show (4:ℝ) = 2^2 by norm_num,← pow_mul,← pow_mul,
      show 2*(8*s)=s*16 by ring]
  rw [hp]
  push_cast
  rw [pow_add]
  generalize (2:ℝ)^s = X at hX ⊢
  have hx : 0 < X := by linarith
  have he : (256:ℝ)^2 ≤ X^7 :=
    (pow_le_pow_left₀ (by norm_num) hX _).trans (pow_le_pow_right₀ (by linarith) (by decide))
  field_simp
  linarith only [he]

lemma vertex_scale (hd : (2:ℝ)^3000 ≤ D) :
    0 < slack D ∧ slack D ≤ 1 ∧ 2*sparse D ≤ slack D ∧
    4096 / Real.sqrt D ≤ (slack D)^2 / 4 := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have h : (16384:ℝ) ≤ D^((1:ℝ)/96) := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hd (by norm_num : (0:ℝ) ≤ 1/96))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    exact (show (16384:ℝ) = 2^((14:ℕ):ℝ) by norm_num).le.trans
      (Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num))
  refine ⟨Real.rpow_pos_of_pos hD _, (slack_rate hd).2.2.1.trans (by norm_num),?_,?_⟩
  · unfold slack sparse
    rw [← mul_assoc]
    apply (mul_le_mul_of_nonneg_right (show 2 * 32 ≤ D^((1:ℝ)/96) by linarith only [h])
      (by positivity : 0 ≤ D^(-(1:ℝ)/24))).trans
    rw [← Real.rpow_add hD,show (1:ℝ)/96+-1/24 = -1/32 by norm_num]
  · rw [div_le_div_iff₀ (Real.sqrt_pos_of_pos hD) (by norm_num),slack,
        ← Real.rpow_mul_natCast hD.le,Real.sqrt_eq_rpow,← Real.rpow_add hD]
    exact (show (4096:ℝ)*4 ≤ 16384 by norm_num).trans (h.trans
      (Real.rpow_le_rpow_of_exponent_le h1 (by norm_num)))

#print axioms vt_run
#print axioms vertex_scale
end
end Erdos585.Bands
