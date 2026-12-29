/- Apache-2.0. Build the switching chain directly on a bipartite subgraph J of H. -/
import MixWalkData
import PartnerScale
import PairConditional
namespace Erdos585.Switching
open SimpleGraph Finset Common
noncomputable section
variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  [Nonempty W] {H : SimpleGraph V} [DecidableRel H.Adj]
  {J : SimpleGraph W} [DecidableRel J.Adj] {T C D d : ℝ} {g : ℕ}

def WeightedGraph (J : SimpleGraph W) [DecidableRel J.Adj] (D C T : ℝ) : Prop :=
  (∃ (p : W → Prop) (_ : DecidablePred p),
    (∀ v w, J.Adj v w → (p v ↔ ¬p w)) ∧ Gap J p (C*T^2)) ∧
  ∃ w : Sym2 W → ℝ, (∀ e ∈ J.edgeFinset, |w e - 1| ≤ 1/2) ∧
    ∀ v, ∑ u ∈ J.neighborFinset v, w s(v,u) = D

omit [DecidableEq V] [DecidableRel H.Adj] in
theorem matching_data (e : W ↪ V) (he : ∀ i j, J.Adj i j → H.Adj (e i) (e j))
    (hj : WeightedGraph J D C T) (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H g) (hd : 16 ≤ d) (hD : 4000000 ≤ D)
    (hdT : d ≤ T) (hcomp : 16*d ≤ D^2) (hc : 0 < C)
    (hT : max (10^16) (max (160*C+1) (1/C)) ≤ T)
    (hg' : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I)
      (l r : I ↪ W) (P : Matrix I I ℝ),
      (∀ i j, l i ≠ r j) ∧ (∀ x, (∃ i, l i = x) ∨ ∃ i, r i = x) ∧
      (∀ i j, 0 < P i j ↔ J.Adj (l i) (r j)) ∧
      MatchingData H (l.trans e) (r.trans e) P (4/D) (4*(C*T^2))
        (pairRadius d T / 2) (pairSteps C T) := by
  obtain ⟨⟨p,_,hb,hgap⟩,w,hw,hs⟩ := hj
  have hD' : 0 < D := by linarith only [hD]
  obtain ⟨I,_,_,_,l,r,P,hsep,hall,hpos,hcap,hrow,hcol,hvar⟩ :=
    weighted_matrix hb hgap hw hs hD' hc
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hT
  obtain ⟨hl,hk⟩ := max_le_iff.mp h₂
  obtain ⟨_,hgir,hbu⟩ := pair_radius_size (by linarith only [hd]) (by linarith only [h₁]) hg'
  obtain ⟨ht,hm,hex,hbt⟩ := pair_steps_size hc (by linarith only [h₁]) hl hk
  have hn' : (Fintype.card I:ℝ) ≤ Real.exp T :=
    le_trans (Nat.cast_le.mpr (Fintype.card_le_of_injective _ (l.trans e).injective)) hn
  refine ⟨I,inferInstance,inferInstance,inferInstance,l,r,P,hsep,hall,hpos,
    fun i j h => hsep i j (e.injective h),
    fun i j h => he _ _ ((hpos _ _).mp h),hcap,hrow,hcol,hvar,
    fun i z hz => lt_of_le_of_lt (by omega : 4*(pairRadius d T/2)+4 ≤ g) (hg _ z hz),by positivity,?_,hm,(half_radius hd hdT).1,ht,?_,
    partner_cost hdT hd hD' hcomp h₁ hbu hbt⟩
  · rw [div_le_iff₀ hD']
    linarith only [hD]
  · exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) hn' 2)
       (by norm_num : (0:ℝ) ≤ 32)).trans hex

#print axioms matching_data
end
end Erdos585.Switching
