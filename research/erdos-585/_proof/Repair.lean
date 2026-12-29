/- Apache-2.0. Local repair of an arbitrary provisional vertex set.
   A single rounding proof handles all rows without changing frozen vertices. -/
import Blend
import MixLayer
import MixRound

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V]

def invRate (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ) (v : V) :=
  1 / ((G.degree v:ℝ)/D)

def repairZone (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ) (X : Finset V) :=
  let δ := D^(-(1:ℝ)/16)
  zone (fun v => G.neighborFinset v) (badRows (fun v => G.neighborFinset v) (invRate G D) X δ) ⌈16/δ⌉₊

variable (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
include hd hdeg

omit [DecidableEq V] in
lemma inv_bounds (i : V) :
    (0 < (G.degree i:ℝ)/D ∧ (G.degree i:ℝ)/D ≤ 1) ∧
    (0 ≤ invRate G D i ∧ invRate G D i ≤ 3) := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hl : 1/3 ≤ (G.degree i:ℝ)/D := (le_div_iff₀ hD).mpr (by linarith only [(hdeg i).1])
  have hp : 0 < (G.degree i:ℝ)/D := lt_of_lt_of_le (by norm_num) hl
  exact ⟨⟨hp,(div_le_iff₀ hD).mpr (by simpa using (hdeg i).2)⟩,
    (one_div_pos.mpr hp).le, (div_le_iff₀ hp).mpr (by linarith only [hl])⟩

theorem local_repair (X : Finset V) :
    ∃ S : Finset V, Rows G S D ∧ ∀ i, i ∉ repairZone G D X → bit S i = bit X i := by
  let δ := D^(-(1:ℝ)/16)
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hδ : 0 < δ := Real.rpow_pos_of_pos hD _
  let N := (fun v => G.neighborFinset v)
  let p := fun v => (G.degree v:ℝ)/D
  let q := invRate G D
  let r := ⌈16/δ⌉₊
  have hr₀ : 16/δ ≤ (r:ℝ) := Nat.le_ceil _
  have hr : 0 < (r:ℝ) := lt_of_lt_of_le (by positivity) hr₀
  have hstep : 1/(r:ℝ) ≤ δ/16 := by
    rw [div_le_div_iff₀ hr (by norm_num)]
    linarith only [(div_le_iff₀ hδ).mp hr₀]
  have hp (i : V) : 0 < p i ∧ p i ≤ 1 := (inv_bounds G hd hdeg i).1
  have hq (i : V) : 0 ≤ q i ∧ q i ≤ 3 := (inv_bounds G hd hdeg i).2
  have he (i : V) : p i * q i = 1 := mul_one_div_cancel (hp i).1.ne'
  obtain ⟨t,ht,hb,hz,hl⟩ := mix_layer N (badRows N q X δ) r (by exact_mod_cast hr)
  have hu := blend_bound N X hq he hδ.le ht hb
    (fun v i hi j hj => (hl v i hi j hj).trans hstep)
  obtain ⟨m,hm⟩ := pow_unbounded_of_one_lt (24/δ) (show (1:ℝ) < 2 by norm_num)
  have hsmall : 3/(2:ℝ)^m ≤ δ/8 := by
    rw [div_le_div_iff₀ (by positivity) (by norm_num)]
    linarith only [(div_lt_iff₀ hδ).mp hm]
  obtain ⟨S,hS,hw⟩ := mix_round N q (fun v => δ/2*(G.degree v:ℝ)) hq
    (fun v => by positivity) (row_sign G hd hdeg) m _ (blend_range X hp ht)
  refine ⟨S,?_,?_⟩
  · intro v
    have hh : (∑ i ∈ (N v).filter (· ∈ S), q i) - (G.degree v:ℝ) =
        (∑ i ∈ N v, (bit S i - blend X p t i)*q i) +
        ∑ i ∈ N v, (blend X p t i * q i - 1) := by
      have h1 : (G.degree v:ℝ) = ∑ _i ∈ N v, (1:ℝ) := by
        simp [N]
      rw [h1,sum_filter,← sum_sub_distrib,← sum_add_distrib]
      apply sum_congr rfl
      intro i _
      by_cases h : i ∈ S <;> simp [bit,h] <;> ring
    change |(∑ i ∈ (N v).filter (· ∈ S), q i) - (G.degree v:ℝ)| ≤ δ * (G.degree v:ℝ)
    rw [hh]
    apply (abs_add_le _ _).trans
    have hN : (N v).card = G.degree v := card_neighborFinset_eq_degree G _
    have h₁ := hu v
    have h₂ := hw v
    rw [hN] at h₁ h₂
    linarith only [h₁,h₂,mul_le_mul_of_nonneg_right hsmall (Nat.cast_nonneg (G.degree v))]
  · intro i hi
    have e : blend X p t i = bit X i := by simp [blend,hz i hi]
    apply Eq.trans _ e
    apply hS
    rw [e,bit]
    split <;> simp

#print axioms local_repair
end
end Erdos585.Common
