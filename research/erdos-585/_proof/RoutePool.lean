/- Apache-2.0. Assemble the small mixing region and the private trees,
   with an explicit degree, scale and girth budget. -/
import ExtStart
import GrowConnect

namespace Erdos585.Link
open Common Extra Bands Finset Switching Coupling
noncomputable section

def Routable {V : Type} (H : SimpleGraph V) [Fintype V] [DecidableEq V] [DecidableRel H.Adj]
    (d T η δ : ℝ) : Prop :=
  let u := pairRadius d T
  ∀ B : Finset V, Avoid H B η →
  ∀ S : Finset V, S ⊆ B → (∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5) →
  ∀ {I : Type} [Fintype I] [DecidableEq I] (z : I × Bool ↪ ↥S),
    Connections H (fun i => (z (i,false)).val) (fun i => (z (i,true)).val) B u T δ

variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {g n b : ℕ}

set_option maxRecDepth 6000 in
set_option maxHeartbeats 800000 in
theorem finish_routes (a : HamInput H d C T g)
    (hd : max (2^2000) ((32/δ)^16) ≤ d) (hc : 0 < C)
    (hδ : 0 < δ) (hδ' : δ ≤ 1/4) (het : η ≤ 1/8)
    (hl : δ/16 ≤ 1/(2:ℝ)^n) (hu : 1/(2:ℝ)^n ≤ δ/8)
    (hb : 1 ≤ b) (hr : (8*(b:ℝ)/(δ/32))^100 < d^3)
    (hn : T^80 ≤ ((b^pairRadius d T:ℕ):ℝ))
    (ht : 4 ≤ T) (hct : 320*(216^n*(2*C))+4 ≤ T) (hlt : 1/(216^n*(2*C)) ≤ T)
    (hg : 2*(100*pairRadius d T)+2 ≤ g)
    (hpool : ∀ B, Avoid H B η → ∃ J ⊆ univ \ B,
      Good H J (d/2^n) (1/8) (216^n*(2*C)) T) :
    Routable H d T η δ := by
  have hd₁ : 2^400 ≤ d := (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : 400 ≤ 2000)).trans ((le_max_left ..).trans hd)
  intro B hB S hS hs I _ _ z
  obtain ⟨J,hj,hne,hrow,p,inst,hbi,hgap⟩ := hpool B hB
  have hJ : Disjoint B J :=
    disjoint_left.mpr fun _ hv hi => (mem_sdiff.mp (hj hi)).2 hv
  have hj' := end_rows a hd₁ hδ hl hu hrow
  obtain ⟨D,Q,k,hBD,hDJ,hD,hj₀,hlo,hq,hrow',hcol,he,hk,hm⟩ :=
    complete_pool a hd hδ hδ' (fun v => (hB.1 v).trans het) hJ hj' hbi hgap
      (by positivity) ht hct hlt
  let : Nonempty ↥J := hne.to_subtype
  have h : Spread Q k := ⟨hq,hrow',hcol,fun i j => (hm i j).1⟩
  exact grow_connect a hd₁ hc hg (by linarith only [ht]) rfl hs hS hBD hJ hDJ
    (by positivity) hD hj₀ hlo hb hr hn h he hk z

#print axioms finish_routes
end
end Erdos585.Link
