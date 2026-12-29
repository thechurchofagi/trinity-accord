/- Apache-2.0. Passing to the induced graph by weighted orthogonal projection. -/
import SampleProjection
import SampleCross
import SampleBand
import SampleLift

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
  {G : SimpleGraph V} [DecidableRel G.Adj] {S X : Finset V}
  {right : V → Prop} [DecidablePred right] {C D : ℝ}

def baseEn (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (f : V → ℝ) := ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2

def Initial (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (L : (V → ℝ) → V → ℝ) (D : ℝ) (X : Finset V) :=
  ∀ a,
    let g := L a
    let e := baseEn G right g
    let q := invRate G D
    3/4*e ≤ trialEnergy G q X g ∧ trialEnergy G q X g ≤ 7/4*e ∧
      driftCost G q X g ≤ 1/4096 * e ∧
      zoneMass G (repairZone G D X) g ≤ 1/4096 * e

omit [DecidableEq V] in
private lemma mixed_cost (x y : V → ℝ) :
    -(x ⬝ᵥ x)/12 - 12*(y ⬝ᵥ y) ≤ 2*(x ⬝ᵥ y) := by
  have hh : 0 ≤ (x + (12:ℝ) • y) ⬝ᵥ (x + (12:ℝ) • y) :=
    sum_nonneg fun _ _ => mul_self_nonneg _
  simp only [add_dotProduct,dotProduct_add,smul_dotProduct,dotProduct_smul,smul_eq_mul,
    dotProduct_comm y x] at hh
  linarith

variable {L : (V → ℝ) → V → ℝ}

theorem Repaired.coercive (H : Repaired G D X S) (hl : Band G L)
    (ht : Initial G right L D X) (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (f : V → ℝ) : ∃ a, baseEn G right (L a) + sampleMass G (invRate G D) S (f-L a)
        ≤ 4 * trialEnergy G (invRate G D) S f := by
  let q := invRate G D
  have hq (i) := (inv_bounds G hd hdeg i).2
  obtain ⟨a,ha⟩ := sample_projection G S q (fun i => (hq i).1) L hl.lin f
  let h := f-L a
  let w := liftH q S h
  let r := drift G q S (L a)
  have he : 0 ≤ baseEn G right (L a) := sum_nonneg fun _ _ => sq_nonneg _
  obtain ⟨h₁,h₂,h₃,h₄⟩ := ht a
  obtain ⟨hb,_,hc⟩ := H.transfer _ _ _ he h₁ h₂ h₃ h₄ (by norm_num)
  have hhigh := sample_high G hd hdeg H.rows h (hl.high w ha)
  have hpos (v) : 0 < G.degree v := by
    have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
    exact_mod_cast (lt_of_lt_of_le (by positivity : 0 < D/3) (hdeg v).1)
  have hx := trial_add G hpos q S (L a) h
  change trialEnergy G q S (L a+h) = trialEnergy G q S (L a) + trialEnergy G q S h +
      2 * (scale G w ⬝ᵥ scale G (L a) - scale G w ⬝ᵥ (normAdj G *ᵥ scale G (L a)) +
        scale G w ⬝ᵥ scale G r) at hx
  obtain ⟨b,hz⟩ := hl.closed a
  rw [show L a+h=f from add_sub_cancel _ _,hz,ha,ha] at hx
  have hr : scale G r ⬝ᵥ scale G r = driftCost G q S (L a) := by
    rw [scale_pair]
    exact sum_congr rfl fun _ _ => by unfold r; ring
  have hm := mixed_cost (scale G w) (scale G r)
  rw [hr] at hm
  refine ⟨a,?_⟩
  have hw := lift_bound G hq S h
  change scale G w ⬝ᵥ scale G w ≤ 3 * sampleMass G q S h at hw
  change baseEn G right (L a) + sampleMass G q S h ≤ 4 * trialEnergy G q S f
  linarith only [he,hb,hc,hhigh,hx,hm,hw]

theorem Repaired.gap (H : Repaired G D X S) (hl : Band G L)
    (ht : Initial G right L D X) (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hp : Gap G right C) (hc : 1 ≤ C) :
    Gap (G.induce (↑S : Set V)) (fun v => right v.val) (216*C) := by
  intro f
  let g := fun v => if hv : v ∈ S then f ⟨v,hv⟩ else 0
  have hgf (v : ↥S) : g v.val = f v := by simp [g,v.property]
  let q := invRate G D
  have hq (i) : 1 ≤ q i ∧ q i ≤ 3 := by
    obtain ⟨⟨h₁,h₂⟩,_,h₃⟩ := inv_bounds G hd hdeg i
    exact ⟨(le_div_iff₀ h₁).mpr (by simpa using h₂),h₃⟩
  obtain ⟨a,ha⟩ := H.coercive hl ht hd hdeg g
  obtain ⟨z,hz⟩ := hp (L a)
  change _ ≤ C*baseEn G right (L a) at hz
  have hh := induced_mass G q hq S (fun i => g i-z)
  have hi := induced_trial G right hs q hq S g
  simp only [hgf] at hh hi
  refine ⟨z,hh.trans ?_⟩
  have hm : sampleMass G q S (fun i => g i-z) ≤
      2 * sampleMass G q S (g-L a) + 6 * ∑ v, (G.degree v:ℝ)*(L a v-z)^2 := by
    unfold sampleMass
    rw [mul_sum,mul_sum,← sum_add_distrib]
    apply sum_le_sum
    intro i _
    let u := (G.degree i:ℝ)*bit S i*q i
    have hq' : 0 ≤ q i := zero_le_one.trans (hq i).1
    have hu : 0 ≤ u := mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (by unfold bit; split <;> norm_num)) hq'
    have hu' : u ≤ 3*(G.degree i:ℝ) := by
      unfold u bit
      split
      · rw [mul_one,mul_comm]; exact mul_le_mul_of_nonneg_right (hq i).2 (Nat.cast_nonneg _)
      · simp
    change u*(g i-z)^2 ≤ 2*(u*(g i-L a i)^2) + _
    linarith only [mul_nonneg hu (sq_nonneg (g i-2*L a i+z)),
      mul_le_mul_of_nonneg_right hu' (sq_nonneg (L a i-z))]
  have hx : 0 ≤ sampleMass G q S (g-L a) := by
    apply sum_nonneg
    intro i _
    exact mul_nonneg (mul_nonneg (mul_nonneg (Nat.cast_nonneg _)
      (by unfold bit; split <;> norm_num)) (zero_le_one.trans (hq i).1)) (sq_nonneg _)
  have hc' := zero_le_one.trans hc
  apply hm.trans
  change baseEn G right (L a) + sampleMass G q S (g-L a) ≤ 4 * trialEnergy G q S g at ha
  linarith only [hz,mul_le_mul_of_nonneg_left ha hc',mul_le_mul_of_nonneg_left hi hc',
    mul_le_mul_of_nonneg_right hc hx,hx]

#print axioms Repaired.coercive
#print axioms Repaired.gap
end
end Erdos585.Common
