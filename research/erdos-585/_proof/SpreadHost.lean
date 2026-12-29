/- Apache-2.0. Complete high degree branch by a lossy matching selection.
   In the conclusion no exact regular label system is required. -/
import HeavyParams
import PetalGrow
import AltScreened
import Order585
open Filter Finset SimpleGraph
namespace Erdos585.Dense

theorem spread_host {h : ℕ} (hh : 256 ≤ h) (A L : ℝ) (ha : 0 < A) (hl : 1 ≤ L) :
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n), ¬ K44 ⊑ G →
      Spread G h (groups n) → AtScale A L (HostCopy G h) := by
  filter_upwards [high_parameters hh A L ha hl] with n hp
  obtain ⟨T,g,q,r,D,ht,hv,hg,hq,hr,hD,hc,hw⟩ := hp
  intro G hG hs
  obtain ⟨X,Y,N,hdis,hx,hy,hn,hbig,hload⟩ := hs
  have hsize := (Nat.mul_lt_mul_of_pos_right hc (card_pos.mpr hx)).trans_le hbig
  obtain ⟨B,hB,hb,Z,hZ,hN,hcap,hdense⟩ := Petal.near_regular
    (fun y hy => ⟨(hn y hy).1,(hn y hy).2.1⟩) hx hy (by omega) (by omega) hload hsize
  have hn' : ∀ y ∈ Z, N y ⊆ B ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x :=
    fun y hy => ⟨hN y hy,(hn y (hZ hy)).2⟩
  obtain ⟨b,bad,hsc,hsum⟩ := heavy_screen (g:=g) hG hn' hcap hr hD (by omega) hq
  refine ⟨T,ht,g,hg,near_screen_to_host hsc (by simpa using hv) hb
    (hdis.mono hB hZ) hh hq hn' hcap hdense ?_⟩
  exact hsum.trans ((mul_le_mul_of_nonneg_left hw (Nat.cast_nonneg _)).trans_eq (by ring))

#print axioms spread_host
end Erdos585.Dense
