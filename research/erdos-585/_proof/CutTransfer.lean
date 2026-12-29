/- Apache-2.0. Uniform cut transfer from a smoothed divergence and a low-mode form. -/
import SmoothCut
open Finset
namespace Erdos585.Rademacher
open Energy
noncomputable section
variable {V I : Type*}

def load (E : Finset I) (x y : I → V) (z f : V → ℝ) :=
  ∑ i ∈ E, (z (x i) * f (x i) + z (y i) * f (y i))

lemma load_sub (E : Finset I) (x y : I → V) (z f g : V → ℝ) :
    load E x y z (fun v => f v - g v) = load E x y z f - load E x y z g := by
  unfold load
  rw [← sum_sub_distrib]
  exact sum_congr rfl fun _ _ => by ring

lemma load_bound (E : Finset I) (x y : I → V) (z f g : V → ℝ)
    (A B : ℝ) (hz : ∀ v, |z v| ≤ A) (hf : ∀ v, |f v| ≤ B * (g v)^2) :
    |load E x y z f| ≤ A * B * vol E x y g := by
  have h (v : V) : |z v * f v| ≤ A * B * (g v)^2 := by
    rw [abs_mul,mul_assoc]
    exact mul_le_mul (hz v) (hf v) (abs_nonneg _) ((abs_nonneg _).trans (hz v))
  unfold load vol
  rw [mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro i _
  rw [mul_add]
  exact (abs_add_le _ _).trans (add_le_add (h _) (h _))

lemma centered_load (E : Finset I) (x y : I → V) (r f : V → ℝ)
    (C η : ℝ) (hη : 0 ≤ η) (hp : Poincare E x y C)
    (hr : ∀ v, |r v| ≤ η) (hzero : ∀ c, load E x y r (fun _ => c) = 0)
    (hf : ∀ v, f v=0 ∨ f v=1) :
    |load E x y r f| ≤ η * 4 * (C * en E x y f) := by
  obtain ⟨a,ha⟩ := hp f
  let c := if a ≤ 1/2 then (0:ℝ) else 1
  have hc (v : V) : |f v - c| ≤ 4 * (f v - a)^2 := by
    unfold c
    split <;> rename_i h
    · rcases hf v with hv|hv <;> rw [hv] <;> norm_num
      · positivity
      · nlinarith [sq_nonneg (a-1/2)]
    · rcases hf v with hv|hv <;> rw [hv] <;> norm_num
      · nlinarith [sq_nonneg (a-1/2)]
      · positivity
  have hh := load_bound E x y r (fun v => f v - c) (fun v => f v - a) η 4 hr hc
  rw [load_sub E x y r f (fun _ => c), hzero, sub_zero] at hh
  exact hh.trans (mul_le_mul_of_nonneg_left ha (by positivity))

def weighted (E : Finset I) (x y : I → V) (u g : V → ℝ) :=
  ∑ i∈E, ((u (x i))^2+(u (y i))^2) * (grad x y g i)^2

/-- The same potential u and residual r work for every indicator.
The residual estimate works on both sides of every cut without a size convention. -/
theorem all_cuts [DecidableEq V] (E F : Finset I) (x y : I → V) (σ : I → ℝ)
    (z u r : V → ℝ) (C β η : ℝ)
    (hb : 0 ≤ β) (hη : 0 ≤ η) (hs : η ≤ β) (hc : η*C ≤ β)
    (hp : Poincare E x y C)
    (hz : ∀ v, |z v| ≤ β) (hr : ∀ v, |r v| ≤ η)
    (hdiv : ∀ f, (∑ i∈F, σ i * grad x y f i) = load E x y z f)
    (hpois : ∀ f, load E x y z f - load E x y r f =
        ∑ i∈E, grad x y f i * grad x y u i)
    (hlow : ∀ f : V → ℝ, ∃ g : V → ℝ,
        vol E x y (fun v => g v - f v) ≤ 2 * en E x y f ∧
        en E x y g ≤ en E x y f ∧ weighted E x y u g ≤ β^2 * en E x y g)
    (S : Finset V) :
    |∑ i∈F, σ i * grad x y (bit S) i| ≤ 100 * β * cut E x y S := by
  let f := bit S
  have hf (v : V) : f v = 0 ∨ f v = 1 := by by_cases h : v ∈ S <;> simp [f,bit,h]
  have he := en_pos E x y f
  obtain ⟨g,hv,hg,hw⟩ := hlow f
  let a := fun v => ramp (g v)
  have hzero (c : ℝ) : load E x y r (fun _ => c) = 0 := by
    have h := hpois (fun _ => c)
    rw [← hdiv] at h
    simpa [grad] using h
  have hh := centered_load E x y r f C η hη hp hr hzero hf
  have hres : |load E x y r f| ≤ 4 * β * en E x y f := by
    linarith only [hh, mul_le_mul_of_nonneg_right hc he]
  have herr (s : V → ℝ) (h : ∀ v, |s v| ≤ β) :
      |load E x y s a - load E x y s f| ≤ 32 * β * en E x y f := by
    have ht := load_bound E x y s (fun v => a v - f v) (fun v => g v - f v) β 16 h
      (fun v => ramp_error (g v) (f v) (hf v))
    rw [load_sub] at ht
    linarith only [ht,mul_le_mul_of_nonneg_left hv hb]
  have hflux : |load E x y z a - load E x y r a| ≤ 32 * β * en E x y f := by
    rw [hpois]
    apply le_of_sq_le_sq _ (by positivity)
    rw [sq_abs]
    apply (ramp_flux E x y f g u hf).trans
    have hu := hw.trans (mul_le_mul_of_nonneg_left hg (sq_nonneg β))
    have hv' : vol E x y (fun v => g v - f v) + en E x y g ≤ 3 * en E x y f := by
      linarith only [hg,hv]
    have hn : 0 ≤ weighted E x y u g :=
      sum_nonneg fun _ _ => mul_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _)
    have ht := mul_le_mul_of_nonneg_left hv' hn
    have ht' := mul_le_mul_of_nonneg_right hu (show 0 ≤ 3 * en E x y f by positivity)
    unfold weighted at ht ht'
    linarith only [ht,ht',sq_nonneg (β * en E x y f)]
  rw [hdiv,← cut_bit]
  change |load E x y z f| ≤ 100 * β * en E x y f
  have h₁ := abs_le.mp (herr z hz)
  have h₂ := abs_le.mp (herr r (fun v => (hr v).trans hs))
  have h₃ := abs_le.mp hres
  have h₄ := abs_le.mp hflux
  rw [abs_le]
  constructor <;> linarith only [h₁.1,h₁.2,h₂.1,h₂.2,h₃.1,h₃.2,h₄.1,h₄.2]

#print axioms centered_load
#print axioms all_cuts
end
end Erdos585.Rademacher
