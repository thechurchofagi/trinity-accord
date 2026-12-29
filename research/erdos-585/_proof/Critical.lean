/- Apache-2.0. An unconditional reduction on the original n-vertex graph.
   The orientation branch only needs a bounded-block host, not a regular graph. -/
import SparseTrap
import LowCore
namespace Erdos585.Dense
open Finset SimpleGraph Common Filter
noncomputable section

def slots (h n : ℕ) := 3*h*groups n*h

private lemma threshold_target (M : ℝ) : ∃ n : ℕ, ∀ h : ℕ, n ≤ h → M ≤ target h := by
  obtain ⟨n,hn⟩ := exists_nat_gt (M*512/9)
  refine ⟨n,?_⟩
  intro h hh
  have ht : (n:ℝ) ≤ h := Nat.cast_le.mpr hh
  unfold target
  linarith only [hn,ht]

theorem critical_reduction :
    ∀ᶠ h : ℕ in atTop, ∀ A₀ L₀ : ℝ, ∃ A L : ℝ, 0 < A ∧ 1 ≤ L ∧ A₀ ≤ A ∧ L₀ ≤ L ∧
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
    4*n*width h n ≤ G.edgeSet.ncard → ¬ HasTwoEdgeDisjointCyclesSameVertexSet G →
    ¬ K44 ⊑ G ∧
    ((LowCore G (slots h n) (cutoff h n) ∧ ¬Spread G h (groups n) ∧
       ¬AtScale A L (HostCopy G h)) ∨ AtScale A L (SparseTrap G h)) := by
  classical
  have high := high_extraction
  unfold HighExtraction at high
  obtain ⟨H,hH,hh⟩ := host_four
  obtain ⟨m,hm⟩ := threshold_target (2^3000)
  filter_upwards [high,eventually_ge_atTop H,eventually_ge_atTop m] with h hu hh' hmh
  have hd := hm h hmh
  obtain ⟨a,l,ha,hl,hf⟩ := hh h hh'
  intro A₀ L₀
  let A := max a A₀
  let L := max l L₀
  have hA : 0 < A := ha.trans_le (le_max_left ..)
  have hL : 1 ≤ L := hl.trans (le_max_left ..)
  refine ⟨A,L,hA,hL,le_max_right ..,le_max_right ..,?_⟩
  filter_upwards [eventually_gt_atTop 0,hu A L hA hL] with n hn hhigh
  intro G he hp
  have hk := no_K44 hp
  refine ⟨hk,?_⟩
  by_cases hhost : AtScale A L (HostCopy G h)
  · obtain ⟨T,ht,g,hg,host⟩ := hhost
    have hl' := (le_max_left l L₀).trans ht
    have hg' : a * Real.log T ≤ (g:ℝ) := (mul_le_mul_of_nonneg_right (le_max_left a A₀)
      (Real.log_nonneg (hl.trans hl'))).trans hg
    exact .inr ⟨T,ht,g,hg,sparse_trap hd (hf T hl' g hg' G host hp)⟩
  have nh : ¬Spread G h (groups n) := by
    intro hs
    obtain ⟨T,hT,g,hg,hv,X,Y,N,B,_,b,bad,q,hsc,hx,hd',hq,hun,hr,hw⟩ := hhigh G hk hs
    exact hhost ⟨T,hT,g,hg,screen_to_host hsc hv hx hd' (by omega) hq hun hr hw⟩
  have hband := dense_bands G (by simpa using hn) (show 0 < h by omega) (by simpa using he)
  rw [Fintype.card_fin] at hband
  have eq : width h n = 4*slots h n := by rw [width_eq,slots,mul_assoc 4]
  exact .inl ⟨low_core (by rw [← eq]; exact hband.resolve_right nh),nh,hhost⟩

def CoreToHost : Prop :=
  ∀ᶠ h : ℕ in atTop, ∀ A L : ℝ, 0 < A → 1 ≤ L →
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      4*n*width h n ≤ G.edgeSet.ncard → ¬ K44 ⊑ G →
      ¬ HasTwoEdgeDisjointCyclesSameVertexSet G → ¬ Spread G h (groups n) →
      LowCore G (slots h n) (cutoff h n) → AtScale A L (HostCopy G h)

theorem critical_threshold (low : CoreToHost) (ham : NoSparseTrap) :
    ∃ h : ℕ, ∀ᶠ n : ℕ in atTop, maxEdges n < 4*n*width h n := by
  unfold CoreToHost at low
  unfold NoSparseTrap at ham
  obtain ⟨h,hr,hl,hh⟩ := (critical_reduction.and (low.and ham)).exists
  obtain ⟨A₀,L₀,hno⟩ := hh
  obtain ⟨A,L,hA,hL,hA₀,hL₀,hc⟩ := hr A₀ L₀
  refine ⟨h,?_⟩
  filter_upwards [hc,hl A L hA hL] with n hn hlow
  obtain ⟨G,hG,he⟩ := attainable n
  by_contra! ht
  have hd := ht.trans_eq he.symm
  obtain ⟨hk,hf⟩ := hn G hd hG
  rcases hf with ⟨hcore,hs,hhost⟩|ho
  · exact hhost (hlow G hd hk hG hs hcore)
  · exact hno n G (ho.weaken hA₀ hL₀ hL)

#print axioms critical_reduction
#print axioms critical_threshold
end
end Erdos585.Dense
