/- Apache-2.0. Round a weighted almost-regular sample while retaining the gap. -/
import Round
import EdgeSign
import State

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
universe u w

/-- At the target degree D/16, the slack between exponents 1/20 and 1/24
absorbs both the sampling error and two units of signing error. -/
private lemma rounding_rate {D : ℝ} (hd : (2:ℝ)^2000 ≤ D) :
    2 * err (D/3) * D + D^(-(1:ℝ)/16) * (D/16) ≤
      ((D/16)^(-(1:ℝ)/24)/2)*(D/16) := by
  have hb : (2:ℝ)^840 ≤ D/16 := by
    rw [le_div_iff₀ (by norm_num : (0:ℝ) < 16)]
    apply le_trans _ hd
    rw [show (16:ℝ) = 2^4 by norm_num, ← pow_add]
    exact pow_le_pow_right₀ (by norm_num) (by decide)
  have hx : 1 ≤ D/16 := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hb
  have hp : 0 < D/16 := zero_lt_one.trans_le hx
  have hD : 0 < D := by linarith only [hp]
  have hs : (D/16)^(-(1:ℝ)/120) ≤ 1/128 := by
    rw [neg_div, Real.rpow_neg hp.le, ← one_div]
    apply one_div_le_one_div_of_le (by norm_num)
    apply le_trans _ (Real.rpow_le_rpow (by norm_num) hb (by norm_num : (0:ℝ) ≤ 1/120))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    norm_num
  have h₁ : err (D/3) ≤ (D/16)^(-(1:ℝ)/20) :=
    Real.rpow_le_rpow_of_nonpos hp (by linarith only [hD]) (by norm_num)
  have h₂ : D^(-(1:ℝ)/16) ≤ (D/16)^(-(1:ℝ)/20) :=
    (Real.rpow_le_rpow_of_nonpos hp (by linarith only [hD] : D/16 ≤ D)
      (by norm_num : -(1:ℝ)/16 ≤ 0)).trans
      (Real.rpow_le_rpow_of_exponent_le hx (by norm_num))
  have hp' : 0 ≤ (D/16)^(-(1:ℝ)/24) := (Real.rpow_pos_of_pos hp _).le
  have h₃ := mul_le_mul_of_nonneg_right hs hp'
  rw [← Real.rpow_add hp, show -(1:ℝ)/120 + -1/24 = -1/20 by norm_num] at h₃
  linarith only [mul_le_mul_of_nonneg_right h₁ hD.le,
    mul_le_mul_of_nonneg_right h₂ hD.le, mul_le_mul_of_nonneg_right h₃ hD.le,
    mul_nonneg hp' hD.le]

section
variable {V : Type u} [DecidableEq V] {F : Finset (Sym2 V)}
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right]

/-- The weighted singleton energy is the row sum of the incident weights. -/
lemma weighted_degree_eq (F : Finset (Sym2 V)) (x y : Sym2 V → V) (w : Sym2 V → ℝ)
    (hne : ∀ i ∈ F, x i ≠ y i) (v : V) :
    (∑ i ∈ F, w i * (grad x y (bit {v}) i)^2) =
      ∑ i ∈ F.filter (fun i => x i = v ∨ y i = v), w i := by
  rw [sum_filter]
  apply sum_congr rfl
  intro i hi
  by_cases hx : x i = v
  · have hy : y i ≠ v := fun h => hne i hi (hx.trans h.symm)
    simp [grad, bit, hx, hy]
  · by_cases hy : y i = v <;> norm_num [grad, bit, hx, hy]

private lemma weighted_flow (hs : Sides F x y (side right)) (w : Sym2 V → ℝ) (v : V) :
    (∑ i ∈ F, w i * grad x y (bit {v}) i) =
      side right v * ∑ i ∈ F, w i * (grad x y (bit {v}) i)^2 := by
  rw [mul_sum]
  apply sum_congr rfl
  intro i hi
  have he := hs i hi
  by_cases hx : x i = v <;> by_cases hy : y i = v <;>
    simp [grad, bit, hx, hy] at he ⊢ <;> simp [he.1, he.2]

omit [DecidableEq V] in
private lemma gap_from_lower {R : Finset (Sym2 V)} {c T : ℝ} (hc : 0 ≤ c)
    (hp : Poincare F x y (c*T^2)) (hr : R ⊆ F)
    (he : ∀ f, (1/32:ℝ) * en F x y f ≤ en R x y f) :
    Poincare R x y ((32*c)*T^2) := by
  intro f
  obtain ⟨a, ha⟩ := hp f
  refine ⟨a, ?_⟩
  have hv : vol R x y (fun v => f v - a) ≤ vol F x y (fun v => f v - a) :=
    sum_le_sum_of_subset_of_nonneg hr (fun _ _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _))
  apply (hv.trans ha).trans
  linarith only [mul_le_mul_of_nonneg_left (he f) (show 0 ≤ c*T^2 by positivity)]

private theorem rounded_sample {B : Type w} [DecidableEq B] {b : V → V → B} {D c T : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hc : 0 ≤ c)
    (h : Available F x y b (1/100) (err (D/3))) (hs : Sides F x y (side right))
    (hv : ∀ v, vol F x y (bit {v}) ≤ D) (hp : Poincare F x y (c*T^2))
    (w : Sym2 V → ℝ) (hw : ∀ i ∈ F, 1/16 ≤ w i ∧ w i ≤ 9/16)
    (hdeg : ∀ v, |(∑ i ∈ F, w i * (grad x y (bit {v}) i)^2) - D/16| ≤
      D^(-(1:ℝ)/16) * (D/16)) :
    ∃ R ⊆ F, Poincare R x y ((32*c)*T^2) ∧
      (∀ v, |vol R x y (bit {v}) - D/16| ≤ ((D/16)^(-(1:ℝ)/24)/2) * (D/16)) ∧
      ∀ f, (1/32:ℝ) * en F x y f ≤ en R x y f := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hd' : 0 < err (D/3) := by unfold err; positivity
  let ζ := min (1/100:ℝ) (err (D/3))
  have hz : 0 < ζ := lt_min (by norm_num) hd'
  obtain ⟨R, hR, hE, hF⟩ := round_weights h (by norm_num) hd'.le w
    (fun i hi => ⟨le_trans (by norm_num) (hw i hi).1, le_trans (hw i hi).2 (by norm_num)⟩) hz
  have hlo (f : V → ℝ) : (1/32:ℝ) * en F x y f ≤ en R x y f := by
    have h₁ : (1/16:ℝ) * en F x y f ≤ ∑ i ∈ F, w i * (grad x y f i)^2 := by
      rw [en, mul_sum]
      exact sum_le_sum fun i hi => mul_le_mul_of_nonneg_right (hw i hi).1 (sq_nonneg _)
    have h₂ : ζ ≤ 1/100 := min_le_left _ _
    have hn := en_pos F x y f
    linarith only [h₁, (abs_le.mp (hE f)).1, mul_le_mul_of_nonneg_right h₂ hn, hn]
  refine ⟨R, hR, gap_from_lower hc hp hR hlo, ?_, hlo⟩
  intro v
  have hRside : Sides R x y (side right) := fun i hi => hs i (hR hi)
  have h₁ := hF {v}
  rw [(side_flow hRside v).1, weighted_flow hs w v, ← mul_sub, abs_mul,
    show |side right v| = 1 by unfold side; split <;> norm_num, one_mul,
    (side_flow hs v).2] at h₁
  have h₂ : (err (D/3) + ζ) * vol F x y (bit {v}) ≤ 2 * err (D/3) * D := by
    apply mul_le_mul _ (hv v) (sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _))
      (by positivity)
    have hζ : ζ ≤ err (D/3) := min_le_right _ _
    linarith only [hζ]
  exact (abs_sub_le _ _ _).trans ((add_le_add (h₁.trans h₂) (hdeg v)).trans (rounding_rate hd))
end

/-- A uniform degree threshold for rounding a fractional sample to an
almost-regular subgraph, with an energy lower bound on every real test.
D is the upper degree bound of the input, and D/16 is the target degree. -/
theorem round_core :
    ∃ M : ℝ, (2:ℝ)^2000 ≤ M ∧ ∀ D r : ℝ, 1 ≤ r → M*r ≤ D →
    ∀ c : ℝ, 0 ≤ c → ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
      (right : V → Prop) [DecidablePred right] (b : V → V → B) (F : Finset (Sym2 V)),
    (Fintype.card V:ℝ) ≤ Real.exp T → F ⊆ G.edgeFinset →
    (∀ i ∈ F, s(x i,y i) = i) → (∀ i ∈ F, ¬right (x i) ∧ right (y i)) →
    (∀ v, D/12 ≤ vol F x y (bit {v}) ∧ vol F x y (bit {v}) ≤ D) →
    (∀ j, (↑(Split.deg F (blockOf x y b) j):ℝ) ≤ r) →
    Cycles G right b g₀ → Poincare F x y (c*T^2) →
    ∀ w : Sym2 V → ℝ, (∀ i ∈ F, 1/16 ≤ w i ∧ w i ≤ 9/16) →
    (∀ v, |(∑ i ∈ F, w i * (grad x y (bit {v}) i)^2) - D/16| ≤
      D^(-(1:ℝ)/16) * (D/16)) →
    ∃ R ⊆ F, Poincare R x y ((32*c)*T^2) ∧
      (∀ v, |vol R x y (bit {v}) - D/16| ≤ ((D/16)^(-(1:ℝ)/24)/2) * (D/16)) ∧
      ∀ f, (1/32:ℝ) * en F x y f ≤ en R x y f := by
  obtain ⟨M, _, hm⟩ := available54.{u,w} (by norm_num : (0:ℝ) < 1/100)
  let L := max ((2:ℝ)^2000) (3*M)
  have hL : (2:ℝ)^2000 ≤ L := le_max_left _ _
  refine ⟨L, hL, ?_⟩
  intro D r hr hD c hc
  have hr' : 0 ≤ r := zero_le_one.trans hr
  have hd : (2:ℝ)^2000 ≤ D :=
    hL.trans ((le_mul_of_one_le_right ((show 0 ≤ (2:ℝ)^2000 by positivity).trans hL) hr).trans hD)
  have hs : M*r ≤ D/3 := by
    have hh : 3*M ≤ L := le_max_right _ _
    linarith only [hD, mul_le_mul_of_nonneg_right hh hr']
  obtain ⟨A, T₀, hA, hT₀, ht⟩ := hm (D/3) r hr hs c hc
  refine ⟨A, T₀, hA, hT₀, ?_⟩
  intro T hT g₀ hg V B _ _ _ G _ x y right _ b F hv hF hxy hside hdeg hb hcy hp w hw hwdeg
  have hpos : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hv' (v : V) : D/3/4 ≤ vol F x y (bit {v}) ∧ vol F x y (bit {v}) ≤ 4*(D/3) := by
    constructor <;> linarith only [(hdeg v).1, (hdeg v).2, hpos]
  have hav := ht T hT g₀ hg G x y right b F hv hF hxy hside hv' hb hcy hp
  have hor : Sides F x y (side right) := by
    intro i hi
    simp [side, (hside i hi).1, (hside i hi).2]
  exact rounded_sample hd hc hav hor (fun v => (hdeg v).2) hp w hw hwdeg

#print axioms weighted_degree_eq
#print axioms round_core
end Erdos585.Common
