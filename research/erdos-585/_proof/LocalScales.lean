/- Apache-2.0. The small graph at the second radius admits heavy screening. -/
import LocalPass
import MidSplit
open Finset SimpleGraph Filter
namespace Erdos585.Dense
noncomputable section

theorem local_scales {h : ℕ} (hh : 256 ≤ h) (A L : ℝ) (ha : 0 < A) (hl : 1 ≤ L) :
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n), ¬ K44 ⊑ G →
      Low G (width h n) (cutoff h n) →
      AtScale A L (HostCopy G h) ∨
        ∃ s b q : ℕ, 0 < q ∧ 2^100*(b+1)^12*q^10 ≤ s ∧ Low G s (2^b) ∧ ¬Nearly G q := by
  obtain ⟨C,hC,htiny⟩ := tiny_host hh
  obtain ⟨K,hK,hg⟩ := Scale.last_power hC ha
  filter_upwards [Scale.choose_low hh K hK A L ha hl] with n hs
  obtain ⟨z,hz,hr,hzt,haz,hlz,ht,hq,hd,hstep,hcost,hbig,hsmall⟩ := hs
  let t := groups n
  let r := z^K
  let q := r^10
  have hzr : z ≤ r := Nat.le_pow hK
  have hrq : r ≤ q := Nat.le_pow (by decide)
  have hhq : h ≤ q := ((Nat.le_pow (by decide : 0 < 2)).trans
    (show h^2 ≤ z by omega)).trans (hzr.trans hrq)
  have hq0 : 0 < q := hz.trans_le (hzr.trans hrq)
  obtain ⟨hs₀,hg₀,hs₁,hg₁,hs₂,ht₁,ht₂⟩ := Scale.radii hz hzt ha haz hlz ht hq
  intro G hk hlow
  by_cases hn : Nearly G q
  · left
    have hV : (Fintype.card (Fin n):ℝ) ≤ Real.exp ((2:ℝ)^t) := by
      rw [Fintype.card_fin]
      exact size_groups n
    rcases Nearly.first hV hn hh hhq (t^2) with h0|h0
    · exact ⟨_,hs₀,_,hg₀,h0⟩
    rcases second_pass (r:=r) h0 ht₁ hh (hr.trans hzr) (z^2) with h1|h1
    · exact ⟨_,hs₁,_,hg₁,h1⟩
    obtain ⟨U,_,_,_,J,_,p,hj,hv,hb,hdeg⟩ := h1
    have hsize : (Fintype.card U:ℝ) ≤ Real.exp ((z:ℝ)^3) := by
      apply le_trans _ ht₂
      exact Nat.cast_le.mpr (hv.trans (Nat.pow_le_pow_left (Nat.succ_le_succ hrq) _))
    obtain ⟨g,hg',hgq⟩ := hg z (by omega)
    exact ⟨_,hs₂,g,hg',(htiny J p hb (fun h => hk (h.trans hj)) hsize hdeg hgq).push hj⟩
  · right
    unfold cutoff at hlow
    exact ⟨_,_,q,hq0,hsmall,(mid_split hlow hq0 (pow_pos hz 2)
      (pow_pos hq0 4) hd hstep hcost hbig).resolve_right hn,hn⟩

#print axioms local_scales
end
end Erdos585.Dense
