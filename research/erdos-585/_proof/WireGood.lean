/- Apache-2.0. The same deleted set controls the energy test and all
   original rows. Hence the uncovered induced graph has a Poincare bound. -/
import WireFinish
namespace Erdos585.Wiring
open Finset Link Common Bands Switching Extra
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U B : Finset V} {η d T C δ : ℝ} {g : ℕ}

def ResidualGap (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∀ F, InvertibleBand H F → ∀ U B : Finset V,
    (∀ i, load (W H i) U ≤ η/2) →
    (∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) →
    (∀ i, load (W H i) B ≤ η/2 + δ ∧ load ((W H ^ (100*pairRadius d T)) i) B ≤ 2/T^10) →
    Avoid H (U ∪ B) (4*δ) ∧ Good H (univ \ (U ∪ B)) d (1/128) (2*max 1 C) T

theorem residual_gap [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hd' : (144:ℝ)^1000000 ≤ d) (he : 0 < η) (hle : η ≤ δ) (hδ : δ ≤ 1/40000)
    (ht : d ≤ T) (hb : 16*max 1 C/η ≤ T) :
    ResidualGap H d C T η δ := by
  intro F hF U B hu hf hm
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have ht₀ := hd₀.trans_le ht
  have hpos (v) : 0 < H.degree v :=
    Nat.cast_pos.mp (lt_of_lt_of_le (by positivity) (ham_degrees a hd v).1)
  have hc : 0 < max 1 C := zero_lt_one.trans_le (le_max_left ..)
  have hcost := light_cost he hc hd' ht hb
  have hhalf : η/2 ≤ 4*δ/2 := by linarith only [he,hle]
  have hav : Avoid H (U ∪ B) (4*δ) := by
    apply combine_test hF.1 (fun i => (hu i).trans hhalf)
      (fun i => (hm i).1.trans (by linarith only [he,hle]))
    · exact fun f => (hf f).trans
        (mul_le_mul_of_nonneg_right hhalf (by unfold massEn; positivity))
    · exact fun f => (light_energy (enlarge_cost a) hpos hF (by positivity)
        (fun i => (hm i).2) f).trans (mul_le_mul_of_nonneg_right
          (hcost.trans hhalf) (by unfold massEn; positivity))
  have hh : 4*δ ≤ 1/10000 := by linarith only [hδ]
  have hs : 4*δ ≤ tol 2/4 := hh.trans (by norm_num [tol])
  have hb' : (4/tol 2)^40 ≤ d := by
    rw [show 4/tol 2 = (2:ℝ)^9 by norm_num [tol],← pow_mul]
    exact (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 9*40 ≤ 400)).trans hd
  refine ⟨hav,?_⟩
  rw [show (1:ℝ)/128 = tol 2 by norm_num [tol]]
  exact start_good (enlarge_cost a) hd hc (by linarith only [he,hle]) hh hs hb' hav

#print axioms residual_gap
end
end Erdos585.Wiring
