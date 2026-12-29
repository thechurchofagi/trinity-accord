/- Apache-2.0. Section 4.2 in the normalization used by the router.
   The spectral test for a sparse added set follows from its walk loads. -/
import LightUnion
import LightScale
import LightWalk

namespace Erdos585.Link
open Common Energy Bands Switching Finset Matrix
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U R : Finset V} {η d C T β : ℝ} {k g : ℕ}

theorem light_energy (a : HamInput H d C T g) (hd : ∀ v, 0 < H.degree v)
    {L : (V → ℝ) → V → ℝ} (hL : InvertibleBand H L) (hβ : 0 ≤ β)
    (hs : ∀ v, load ((W H ^ k) v) R ≤ β) (f : V → ℝ) :
    zoneMass H R (L f) ≤ 4*β*144^k*(C*T^2) * massEn H (L f) := by
  obtain ⟨p,inst,hb,hp⟩ := a.2.2.1
  obtain ⟨z,hz⟩ := center hb hp (L f)
  let x := fun v => L f v - z
  obtain ⟨w,hw,hn⟩ := hL.2 k f z
  have h : zoneMass H R (L f) = zoneMass H R x := by
    simp only [zoneMass,x,sub_sub_sub_cancel_right]
  rw [h]
  refine (sparse_norm H hd R hs x w hw).trans ?_
  rw [mul_assoc (4*β*144^k),mul_assoc (4*β)]
  exact mul_le_mul_of_nonneg_left (hn.trans (mul_le_mul_of_nonneg_left hz (by positivity)))
    (by positivity)

theorem light_test (a : HamInput H d C T g) (hd : ∀ v, 0 < H.degree v)
    (he : 0 < η) (hc : 0 < C) (hd' : (144:ℝ)^1000000 ≤ d)
    (ht : d ≤ T) (hb : 16*C/η ≤ T) :
    ∃ L, InvertibleBand H L ∧ ∀ U R : Finset V,
      (∀ i, load (W H i) U ≤ η/2) → (∀ i, load (W H i) R ≤ η/2) →
      (∀ f, zoneMass H U (L f) ≤ η/2 * massEn H (L f)) →
      (∀ i, load ((W H ^ (100*pairRadius d T)) i) R ≤ 2/T^10) →
      Avoid H (U ∪ R) η := by
  obtain ⟨L,hL,hpre⟩ := get_band H hd
  have hband : InvertibleBand H L := ⟨hL,hpre⟩
  refine ⟨L,hband,?_⟩
  intro U R hu hr hU hs
  apply combine_test hL hu hr hU
  intro f
  have hp : 0 < T := lt_of_lt_of_le (by positivity) hb
  exact (light_energy a hd hband (by positivity) hs f).trans
    (mul_le_mul_of_nonneg_right (light_cost he hc hd' ht hb) (by unfold massEn; positivity))

#print axioms light_energy
#print axioms light_test
end
end Erdos585.Link
