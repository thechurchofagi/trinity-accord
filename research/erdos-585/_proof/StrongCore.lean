/- Apache-2.0. A deterministic route for a core with a stronger spectral gap. -/
import Selection
import GrowingGap
import GrowingBalance
import RetainRows

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}


theorem sampled_gap (H : Gap G right (7/6))
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    {S : Finset V} (hr : Rows G S D) :
    Gap (G.induce (↑S : Set V)) (fun v => right v.val) 10 := by
  have hp := (gap_links_iff G right hs firstEnd lastEnd (fun i _ => ends_eq i)).mpr H
  have hl := rows_lost G right hs firstEnd lastEnd (fun i _ => ends_eq i) hd hdeg S hr
  have ht := growing_gap_aux hp (by norm_num) (by norm_num : (3:ℝ)/4*(7/6) ≤ 7/8) hl
  rw [kept,Finset.sdiff_sdiff_eq_self (subset_univ S)] at ht
  apply induced_gap G right S hs
  intro f
  obtain ⟨z,hz⟩ := ht f
  exact ⟨z,hz.trans (mul_le_mul_of_nonneg_right (by norm_num) (en_pos _ _ _ _))⟩

theorem small_cost (hd : (2:ℝ)^3000 ≤ D) :
    sparse D * 320 ≤ 1/8 ∧ 100*(1+320)*sparse D ≤ tau D := by
  have h₁ : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ)≤2)).trans hd
  have hp := zero_lt_one.trans_le h₁
  have h₂ : (2:ℝ)^50 ≤ D^((1:ℝ)/60) := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hd (by norm_num : (0:ℝ) ≤ 1/60))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    norm_num
  have h₃ := mul_le_mul_of_nonneg_right h₂ (by positivity : 0 ≤ D^(-(1:ℝ)/24))
  rw [← Real.rpow_add hp,show (1:ℝ)/60 + -1/24 = -1/40 by norm_num] at h₃
  have ht : 100*(1+320)*sparse D ≤ tau D := by
    unfold sparse tau
    linarith only [h₃, (Real.rpow_pos_of_pos hp (-(1:ℝ)/24)).le]
  have hu : tau D ≤ 1 := Real.rpow_le_one_of_one_le_of_nonpos h₁ (by norm_num)
  exact ⟨by linarith only [ht,hu],ht⟩

theorem Near.prepare_small (H : Near G x y right b F m D C) (hc : 320 ≤ C)
    (hp : Poincare F x y 320) (hd : (2:ℝ)^3000 ≤ D)
    {Z : Finset V} (hz : LocalChoice F x y right Z D) :
    Prepared G right b x y F Z m D C := by
  obtain ⟨h₁,h₂⟩ := small_cost hd
  have hb := hz.2.growing_balance hp (by norm_num) h₁
  have hg := hz.2.growing_gap hp (by norm_num) (h₁.trans (by norm_num))
  apply restrict_state G x y right b F H.sub H.ends H.sides H.size (univ \ Z)
  · intro f
    obtain ⟨a,ha⟩ := hg f
    exact ⟨a,ha.trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left hc (by norm_num)) (en_pos _ _ _ _))⟩
  · intro S hS
    exact (hb S hS).trans (mul_le_mul_of_nonneg_right h₂ (sum_nonneg fun _ _ => abs_nonneg _))

#print axioms sampled_gap
#print axioms small_cost
#print axioms Near.prepare_small
end
end Erdos585.Common
