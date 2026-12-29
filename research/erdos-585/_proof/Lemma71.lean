/- Apache-2.0. Disjoint connections for one prescribed pairing.
   Large graph thresholds are uniform over the forbidden region, terminals
   and pairing. No hypotheses on pools, trees, walks or path distributions. -/
import RouteScale
namespace Erdos585.Link
open Common Extra Finset Switching
noncomputable section

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {C T η η' d : ℝ} {B : Finset V} {g : ℕ}

theorem Avoid.mono (h : Avoid H B η) (he : η ≤ η') : Avoid H B η' := by
  obtain ⟨hb,L,hL,hl⟩ := h
  refine ⟨fun v => (hb v).trans he,L,hL,fun f => (hl f).trans ?_⟩
  exact mul_le_mul_of_nonneg_right he (by positivity)

omit [DecidableEq V] in
theorem enlarge_cost (a : HamInput H d C T g) :
    HamInput H d (max 1 C) T g := by
  obtain ⟨hn,hg,⟨p,inst,hb,hp⟩,hw⟩ := a
  refine ⟨hn,hg,⟨p,inst,hb,?_⟩,hw⟩
  intro f
  obtain ⟨z,hz⟩ := hp f
  refine ⟨z,hz.trans ?_⟩
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (le_max_right ..)
    (sq_nonneg _)) (by positivity)

set_option maxRecDepth 6000 in
set_option maxHeartbeats 800000 in
theorem lemma71 {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/4) :
    ∃ η D : ℝ, 0 < η ∧ 2^400 ≤ D ∧
      ∀ d : ℝ, D ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 4 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj], HamInput H d C T g →
          Routable H d T η δ := by
  obtain ⟨n,hlo,hhi⟩ := thin_steps hδ hδ'
  obtain ⟨D,hD,hb⟩ := grow_branch (show 0 < δ/32 by positivity)
  let η := min (1/10000) (tol n/4)
  have hη : 0 < η := lt_min (by norm_num) (div_pos (tol_pos n) (by norm_num))
  have hsm : η ≤ 1/10000 := min_le_left ..
  have ht₀ : η ≤ tol n/4 := min_le_right ..
  refine ⟨η,floorDegree δ D n,hη,hD.trans (le_max_left ..),?_⟩
  intro d hd C
  let c := max 1 C
  have hc : 1 ≤ c := le_max_left ..
  have hc₀ := zero_lt_one.trans_le hc
  obtain ⟨hdd,hdp,hτ,hcol,hn,he⟩ := floor_spec hd
  have hd₁ : 2^400 ≤ d := hD.trans hdd
  have hd₂ : 1 < d := lt_of_lt_of_le (one_lt_pow₀ (by norm_num) (by decide)) hd₁
  obtain ⟨b,hb₁,hr,hb₂⟩ := hb d hdd
  obtain ⟨A,T₁,ha,ht₁,hthin⟩ := thin n d (2*c) (by linarith only [hc]) hn he
  let c' := 216^n*(2*c)
  let T₀ := max 4 (max T₁ (max (Real.exp 1) (max (320*c'+4) (1/c'))))
  refine ⟨max A (radiusCost d),T₀,ha.trans_le (le_max_left ..),le_max_left ..,?_⟩
  intro T ht g hg V _ _ _ H _ a
  obtain ⟨ht₄,ht'⟩ := max_le_iff.mp ht
  obtain ⟨hT₁,ht'⟩ := max_le_iff.mp ht'
  obtain ⟨htE,ht'⟩ := max_le_iff.mp ht'
  obtain ⟨hct,hlt⟩ := max_le_iff.mp ht'
  have hl := Real.log_nonneg (ht₁.trans hT₁)
  have hrad := girth_cost hd₂ htE
    ((mul_le_mul_of_nonneg_right (le_max_right ..) hl).trans hg)
  have ha' : HamInput H d c T g := enlarge_cost a
  refine finish_routes ha' hdp hc₀ hδ hδ' (hsm.trans (by norm_num)) hlo hhi hb₁ hr
    (hb₂ T (by linarith only [ht₄])) ht₄ hct hlt hrad ?_
  intro B hB
  exact hthin T hT₁ g ((mul_le_mul_of_nonneg_right (le_max_left ..) hl).trans hg)
    H a.1 a.2.1 (ambient_col a hd₁ hcol) _
    (start_good ha' hd₁ hc₀ hη.le hsm ht₀ hτ hB)

#print axioms Avoid.mono
#print axioms enlarge_cost
#print axioms lemma71
end
end Erdos585.Link
