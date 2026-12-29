/- Apache-2.0. Common witness for local repair and both quadratic perturbation bounds. -/
import Repair
import ZoneDrift
import ZoneEnergy
import CommonEnd

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V]

def zoneMass (G : SimpleGraph V) [DecidableRel G.Adj] (Z : Finset V) (f : V → ℝ) :=
  ∑ v, ∑ i ∈ G.neighborFinset v, bit Z i*(f v-f i)^2

def driftCost (G : SimpleGraph V) [DecidableRel G.Adj] (q : V → ℝ) (S : Finset V) (f : V → ℝ) :=
  ∑ v, (G.degree v:ℝ)*(drift G q S f v)^2

structure Repaired (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ) (X S : Finset V) : Prop where
  nonempty : S.Nonempty
  rows : Rows G S D
  sample : Sample (G.induce (↑S : Set V)) D
  fixed : ∀ i, i ∉ repairZone G D X → bit S i = bit X i
  energy : ∀ f, |trialEnergy G (invRate G D) S f - trialEnergy G (invRate G D) X f| ≤
    9 * zoneMass G (repairZone G D X) f
  drift_sq : ∀ f, (∑ v, (G.degree v:ℝ)*(drift G (invRate G D) S f v -
    drift G (invRate G D) X f v)^2) ≤ 9 * zoneMass G (repairZone G D X) f

variable {G : SimpleGraph V} [DecidableRel G.Adj] {D : ℝ} {X S : Finset V}

theorem repair_joint [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (hd : (2:ℝ)^2000 ≤ D) (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (X : Finset V) : ∃ S, Repaired G D X S := by
  obtain ⟨W,hw,hz⟩ := local_repair G hd hdeg X
  have hq := fun i => (inv_bounds G hd hdeg i).2
  refine ⟨W,?_,hw,sample_rows G W hd hdeg hw,hz,trial_change G hq hz,drift_change G hq hz⟩
  obtain ⟨v⟩ := ‹Nonempty V›
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hf : 0 < (↑((G.neighborFinset v).filter (· ∈ W)).card:ℝ) :=
    lt_of_lt_of_le (by linarith only [hp,(hdeg v).1]) (hw.retained hd hdeg v)
  obtain ⟨i,hi⟩ := card_pos.mp (by exact_mod_cast hf : 0 < ((G.neighborFinset v).filter (· ∈ W)).card)
  exact ⟨i,(mem_filter.mp hi).2⟩

theorem Repaired.transfer (H : Repaired G D X S) (f : V → ℝ) (e ε : ℝ)
    (h₀ : 0 ≤ e)
    (h₁ : 3/4 * e ≤ trialEnergy G (invRate G D) X f)
    (h₂ : trialEnergy G (invRate G D) X f ≤ 7/4 * e)
    (h₃ : driftCost G (invRate G D) X f ≤ ε * e)
    (h₄ : zoneMass G (repairZone G D X) f ≤ ε * e) (he : ε ≤ 1/36) :
    1/2 * e ≤ trialEnergy G (invRate G D) S f ∧
    trialEnergy G (invRate G D) S f ≤ 2 * e ∧
    driftCost G (invRate G D) S f ≤ 20 * ε * e := by
  obtain ⟨hl,hu⟩ := abs_le.mp (H.energy f)
  have hb := mul_le_mul_of_nonneg_right he h₀
  refine ⟨by linarith only [hl,h₁,h₄,hb],by linarith only [hu,h₂,h₄,hb],?_⟩
  let z := drift G (invRate G D) S f
  let a := drift G (invRate G D) X f
  have h : driftCost G (invRate G D) S f ≤
      2 * (∑ v, (G.degree v:ℝ)*(z v-a v)^2) + 2 * driftCost G (invRate G D) X f := by
    unfold driftCost
    rw [mul_sum,mul_sum,← sum_add_distrib]
    apply sum_le_sum
    intro v _
    change (G.degree v:ℝ)*(z v)^2 ≤ _ + 2*((G.degree v:ℝ)*(a v)^2)
    linarith only [mul_nonneg (Nat.cast_nonneg (α:=ℝ) (G.degree v)) (sq_nonneg (z v-2*a v))]
  apply h.trans
  have hh : (∑ v, (G.degree v:ℝ)*(z v-a v)^2) ≤ 9 * zoneMass G (repairZone G D X) f :=
    H.drift_sq f
  linarith only [hh,h₃,h₄]

#print axioms repair_joint
#print axioms Repaired.transfer
end
end Erdos585.Common
