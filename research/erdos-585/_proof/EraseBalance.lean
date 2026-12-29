/- Apache-2.0. Transfer a smoothed cut estimate through vertex deletion. -/
import EraseEnergy
import State

namespace Erdos585.Common
open Energy Finset Rademacher
noncomputable section
variable {V I : Type*} [DecidableEq V]

/-- The ramp argument for a general load of total mass zero. Only the
    potential for smoothing is needed, without any edge representation of z. -/
theorem smoothed_load (F : Finset I) (x y : I → V) (z u r : V → ℝ) (C b ε : ℝ)
    (hb : 0 ≤ b) (hε : 0 ≤ ε) (hs : ε ≤ b) (hc : ε*C ≤ b)
    (hp : Poincare F x y C) (hz : ∀ v, |z v| ≤ b) (hr : ∀ v, |r v| ≤ ε)
    (hzero : ∀ c, load F x y z (fun _ => c) = 0)
    (hpois : ∀ f, load F x y z f - load F x y r f =
      ∑ i ∈ F, grad x y f i * grad x y u i)
    (hlow : ∀ f : V → ℝ, ∃ g : V → ℝ,
      vol F x y (fun v => g v - f v) ≤ 2 * en F x y f ∧
      en F x y g ≤ en F x y f ∧ weighted F x y u g ≤ b^2 * en F x y g)
    (T : Finset V) : |load F x y z (bit T)| ≤ 100 * b * cut F x y T := by
  let f := bit T
  have hf (v : V) : f v = 0 ∨ f v = 1 := by by_cases h : v ∈ T <;> simp [f,bit,h]
  have he := en_pos F x y f
  obtain ⟨g,hv,hg,hw⟩ := hlow f
  let a := fun v => ramp (g v)
  have hrzero (c : ℝ) : load F x y r (fun _ => c) = 0 := by
    simpa [grad,hzero] using hpois (fun _ => c)
  have hres : |load F x y r f| ≤ 4 * b * en F x y f := by
    have hh := centered_load F x y r f C ε hε hp hr hrzero hf
    linarith only [hh,mul_le_mul_of_nonneg_right hc he]
  have herr (s : V → ℝ) (h : ∀ v, |s v| ≤ b) :
      |load F x y s a - load F x y s f| ≤ 32 * b * en F x y f := by
    have ht := load_bound F x y s (fun v => a v - f v) (fun v => g v - f v) b 16 h
      (fun v => ramp_error (g v) (f v) (hf v))
    rw [load_sub] at ht
    linarith only [ht,mul_le_mul_of_nonneg_left hv hb]
  have hflux : |load F x y z a - load F x y r a| ≤ 32 * b * en F x y f := by
    rw [hpois]
    apply le_of_sq_le_sq _ (by positivity)
    rw [sq_abs]
    apply (ramp_flux F x y f g u hf).trans
    have hu := hw.trans (mul_le_mul_of_nonneg_left hg (sq_nonneg b))
    have hv' : vol F x y (fun v => g v - f v) + en F x y g ≤ 3 * en F x y f := by
      linarith only [hg,hv]
    have hn : 0 ≤ weighted F x y u g :=
      sum_nonneg fun _ _ => mul_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _)
    have ht := mul_le_mul_of_nonneg_left hv' hn
    have ht' := mul_le_mul_of_nonneg_right hu (show 0 ≤ 3 * en F x y f by positivity)
    unfold weighted at ht ht'
    linarith only [ht,ht',sq_nonneg (b * en F x y f)]
  rw [← cut_bit]
  change |load F x y z f| ≤ 100 * b * en F x y f
  have h₁ := abs_le.mp (herr z hz)
  have h₂ := abs_le.mp (herr r (fun v => (hr v).trans hs))
  have h₃ := abs_le.mp hres
  have h₄ := abs_le.mp hflux
  rw [abs_le]
  constructor <;> linarith only [h₁.1,h₁.2,h₂.1,h₂.2,h₃.1,h₃.2,h₄.1,h₄.2]

private lemma flux_cap {F : Finset I} {x y : I → V} {u : V → ℝ} {b : ℝ}
    (h : ∀ i ∈ F, |grad x y u i| ≤ b) (T : Finset V) :
    |∑ i ∈ F, grad x y (bit T) i * grad x y u i| ≤ b * cut F x y T := by
  apply (abs_sum_le_sum_abs _ _).trans
  rw [cut,mul_sum]
  apply sum_le_sum
  intro i hi
  rw [abs_mul,mul_comm]
  exact mul_le_mul_of_nonneg_right (h i hi) (abs_nonneg _)

variable [Fintype V] [DecidableEq I] {F : Finset I} {x y : I → V}
    {Z : Finset V} {p : V → ℝ} {η κ D C b ε : ℝ}

/-- The prescribed demand is supported on the surviving vertices.
    Removed edges have a separate allowance in the error estimate. -/
def EraseDemand (F : Finset I) (x y : I → V) (Z : Finset V) (p : V → ℝ)
    (D κ : ℝ) : Prop :=
  ∀ T, |flow F x y T - D * ∑ v ∈ T \ Z, p v| ≤
    κ * cut F x y T + 5 * cut (F \ kept F x y Z) x y T

/-- The original potential contributes at most b on a surviving edge
    and at most five on any removed edge. -/
theorem smooth_demand (z u r w : V → ℝ)
    (hb : 0 ≤ b) (hε : 0 ≤ ε) (hs : ε ≤ b) (hc : ε*C ≤ b)
    (hp : Poincare F x y C) (hz : ∀ v, |z v| ≤ b) (hr : ∀ v, |r v| ≤ ε)
    (hzero : ∀ c, load F x y z (fun _ => c) = 0)
    (hpois : ∀ f, load F x y z f - load F x y r f =
      ∑ i ∈ F, grad x y f i * grad x y w i)
    (hlow : ∀ f : V → ℝ, ∃ g : V → ℝ,
      vol F x y (fun v => g v - f v) ≤ 2 * en F x y f ∧
      en F x y g ≤ en F x y f ∧ weighted F x y w g ≤ b^2 * en F x y g)
    (hkeep : ∀ i ∈ kept F x y Z, |grad x y u i| ≤ b)
    (herase : ∀ i ∈ F \ kept F x y Z, |grad x y u i| ≤ 5)
    (hd : ∀ T, flow F x y T - D * ∑ v ∈ T \ Z, p v =
      load F x y z (bit T) + ∑ i ∈ F, grad x y (bit T) i * grad x y u i) :
    EraseDemand F x y Z p D (101*b) := by
  intro T
  let R := kept F x y Z
  have hR : R ⊆ F := filter_subset _ _
  have hh := smoothed_load F x y z w r C b ε hb hε hs hc hp hz hr hzero hpois hlow T
  have hsub : cut R x y T ≤ cut F x y T :=
    sum_le_sum_of_subset_of_nonneg hR (fun _ _ _ => abs_nonneg _)
  rw [hd, ← sum_sdiff (f := fun i => grad x y (bit T) i * grad x y u i) hR]
  apply (abs_add_le _ _).trans
  apply (add_le_add hh ((abs_add_le _ _).trans
    (add_le_add (flux_cap herase T) (flux_cap hkeep T)))).trans
  change 100 * b * cut F x y T + (5 * cut (F \ R) x y T + b * cut R x y T) ≤
    101 * b * cut F x y T + 5 * cut (F \ R) x y T
  linarith only [mul_le_mul_of_nonneg_left hsub hb]

/-- Extend a cut to the host, apply the demand bound there, and remove
    the remaining contribution of the discarded edges. -/
theorem EraseControl.balance (H : EraseControl F x y Z η) (hη : η ≤ 1/80)
    (hκ : 0 ≤ κ) (hload : EraseDemand F x y Z p D κ) :
    Balance (kept F x y Z) x y (univ \ Z) p D (2*(κ+240*η)) := by
  intro S hS
  obtain ⟨T,hT,hl⟩ := H.extend_cut S hS
  let R := kept F x y Z
  have hR : R ⊆ F := filter_subset _ _
  have hts : T \ Z = S := by
    rw [← hT]
    ext v
    simp
  have hv (v : V) (h : v ∈ univ \ Z) : bit T v = bit S v := by
    rw [← hT]
    simp only [bit,mem_inter,h,and_true]
  have hf : flow R x y T = flow R x y S := by
    apply sum_congr rfl
    intro i hi
    rw [hv _ (mem_filter.mp hi).2.1,hv _ (mem_filter.mp hi).2.2]
  have hc : cut R x y T = cut R x y S := by
    apply sum_congr rfl
    intro i hi
    rw [hv _ (mem_filter.mp hi).2.1,hv _ (mem_filter.mp hi).2.2]
  have hsum : flow (F \ R) x y T + flow R x y T = flow F x y T := sum_sdiff hR
  have hcut : cut (F \ R) x y T + cut R x y T = cut F x y T := sum_sdiff hR
  have hdel : |flow (F \ R) x y T| ≤ cut (F \ R) x y T := abs_sum_le_sum_abs _ _
  have hpos : 0 ≤ cut F x y T := sum_nonneg (fun _ _ => abs_nonneg _)
  change cut (F \ R) x y T ≤ _ at hl
  have htwo : cut F x y T ≤ 2 * cut R x y S := by
    linarith only [hl,hcut,hc,mul_le_mul_of_nonneg_right hη hpos]
  have hbound := hload T
  rw [hts] at hbound
  change |flow F x y T - D * ∑ v ∈ S, p v| ≤
    κ * cut F x y T + 5 * cut (F \ R) x y T at hbound
  have heq : flow R x y S - D * ∑ v ∈ S, p v =
      (flow F x y T - D * ∑ v ∈ S, p v) - flow (F \ R) x y T := by
    linarith only [hsum,hf]
  change |flow R x y S - D * ∑ v ∈ S, p v| ≤ 2*(κ+240*η) * cut R x y S
  rw [heq]
  apply (abs_sub _ _).trans
  apply (add_le_add hbound hdel).trans
  have hnn := H.nonneg
  linarith only [hl,mul_le_mul_of_nonneg_left htwo
    (show 0 ≤ κ+240*η by positivity)]

#print axioms smoothed_load
#print axioms smooth_demand
#print axioms EraseControl.balance
end
end Erdos585.Common
