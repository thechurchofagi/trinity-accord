/- Apache-2.0. Both degree regimes lead to an actual copy in the input.
   No regular subgraph, sunflower or weak extremal theorem is assumed. -/
import LocalScales
import MildNear
open Filter SimpleGraph Finset
namespace Erdos585.Dense

theorem low_host {h : ℕ} (hh : 256 ≤ h) (A L : ℝ) (ha : 0 < A) (hl : 1 ≤ L) :
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n), ¬ K44 ⊑ G →
      Low G (width h n) (cutoff h n) → AtScale A L (HostCopy G h) := by
  filter_upwards [local_scales hh A L ha hl] with n hn
  intro G hk hlow
  rcases hn G hk hlow with hd|⟨s,b,q,hq,hs,hm,hbad⟩
  · exact hd
  · exact (hbad (mild_near hm hq hs)).elim

theorem dense_host {h : ℕ} (hh : 256 ≤ h) (A L : ℝ) (ha : 0 < A) (hl : 1 ≤ L) :
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      4*n*width h n ≤ G.edgeSet.ncard → ¬ K44 ⊑ G → AtScale A L (HostCopy G h) := by
  filter_upwards [eventually_gt_atTop 0,low_host hh A L ha hl,
    spread_host hh A L ha hl] with n hn hlo hhi
  intro G he hk
  classical
  have hb := dense_bands G (by simpa using hn) (show 0 < h by omega) (by simpa using he)
  rw [Fintype.card_fin] at hb
  exact hb.elim (hlo G hk) (hhi G hk)

theorem joint_reduction :
    ∃ H : ℕ, 256 ≤ H ∧ ∀ h : ℕ, H ≤ h → ∀ A₀ L₀ : ℝ,
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n),
      4*n*width h n ≤ G.edgeSet.ncard →
      ¬ HasTwoEdgeDisjointCyclesSameVertexSet G → AtScale A₀ L₀ (Standoff G h) := by
  obtain ⟨H,hH,hfour⟩ := host_four
  refine ⟨H,hH,?_⟩
  intro h hh A₀ L₀
  obtain ⟨A,L,ha,hl,hstep⟩ := hfour h hh
  have H' := dense_host (hH.trans hh) (max A A₀) (max L L₀)
    (ha.trans_le (le_max_left ..)) (hl.trans (le_max_left ..))
  filter_upwards [H'] with n hn
  intro G he hg
  classical
  obtain ⟨T,hT,g,hg',hc⟩ := hn G he (no_K44 hg)
  obtain ⟨ht₁,ht₂⟩ := max_le_iff.mp hT
  have hlog := Real.log_nonneg (hl.trans ht₁)
  refine ⟨T,ht₂,g,(mul_le_mul_of_nonneg_right (le_max_right A A₀) hlog).trans hg',?_⟩
  exact hstep T ht₁ g ((mul_le_mul_of_nonneg_right (le_max_left A A₀) hlog).trans hg') G hc hg

#print axioms low_host
#print axioms dense_host
#print axioms joint_reduction
end Erdos585.Dense
