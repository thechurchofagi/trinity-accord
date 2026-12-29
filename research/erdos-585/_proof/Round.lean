/- Apache-2.0. Simultaneous rounding of edge weights by dyadic signing. -/
import Available

namespace Erdos585.Common
open Energy Finset
variable {I V B : Type*}

/-- A family of linear tests with a relative error allowance per test. -/
private def Signable (F : Finset I) (T : (I → ℝ) → ℝ → Prop) : Prop :=
  ∀ U ⊆ F, ∃ σ : I → ℝ, (∀ i ∈ U, |σ i| = 1) ∧ (∀ i, i ∉ U → σ i = 0) ∧
    ∀ g e, T g e → |∑ i ∈ F, σ i * g i| ≤ e * ∑ i ∈ F, |g i|

private lemma halve (n M : ℕ) (s : ℝ) (hn : n ≤ 2*M)
    (hodd : n%2 = 1 → |s| = 1) (heven : n%2 ≠ 1 → s = 0) :
    ∃ k : ℕ, k ≤ M ∧ 2*(k:ℝ) = (n:ℝ) + s := by
  by_cases h : n%2 = 1
  · rcases _root_.le_total 0 s with hp | hm
    · have hs : s = 1 := (abs_of_nonneg hp).symm.trans (hodd h)
      refine ⟨n/2+1, by omega, ?_⟩
      rw [hs]
      exact_mod_cast (show 2*(n/2+1) = n+1 by omega)
    · have hs : -s = 1 := (abs_of_nonpos hm).symm.trans (hodd h)
      refine ⟨n/2, by omega, ?_⟩
      have hh : 2*(↑(n/2:ℕ):ℝ) + 1 = n := by
        exact_mod_cast (show 2*(n/2) + 1 = n by omega)
      linarith only [hh, hs]
  · refine ⟨n/2, by omega, ?_⟩
    rw [heven h, add_zero]
    exact_mod_cast (show 2*(n/2) = n by omega)

/-- Clearing denominators makes the error recurrence E(m+1) ≤ 2 E(m) + 1. -/
private lemma dyadic_round (F : Finset I) (T : (I → ℝ) → ℝ → Prop)
    (h : Signable F T) (m : ℕ) (a : I → ℕ) (ha : ∀ i ∈ F, a i ≤ 2^m) :
    ∃ R ⊆ F, ∀ g e, T g e →
      |(2:ℝ)^m * (∑ i ∈ R, g i) - ∑ i ∈ F, (a i:ℝ) * g i| ≤
      ((2:ℝ)^m-1) * (e * ∑ i ∈ F, |g i|) := by
  classical
  induction m generalizing a with
  | zero =>
    refine ⟨F.filter (fun i => a i = 1), filter_subset _ _, ?_⟩
    intro g e _
    have he : (∑ i ∈ F.filter (fun i => a i = 1), g i) =
        ∑ i ∈ F, (a i:ℝ) * g i := by
      rw [sum_filter]
      apply sum_congr rfl
      intro i hi
      have hn : a i ≤ 1 := ha i hi
      rcases (show a i = 0 ∨ a i = 1 by omega) with h₀ | h₁ <;> simp [*]
    rw [he, pow_zero, one_mul, sub_self, abs_zero, sub_self, zero_mul]
  | succ m ih =>
    let U := F.filter fun i => a i % 2 = 1
    obtain ⟨σ, hs, hz, hσ⟩ := h U (filter_subset _ _)
    have hall (i : I) : ∃ k : ℕ, k ≤ 2^m ∧ (i ∈ F → 2*(k:ℝ) = (a i:ℝ) + σ i) := by
      by_cases hi : i ∈ F
      · have hn := ha i hi
        rw [pow_succ'] at hn
        obtain ⟨k, hk, he⟩ := halve (a i) (2^m) (σ i) hn
          (fun ho => hs i (mem_filter.mpr ⟨hi, ho⟩))
          (fun ho => hz i (fun hu => ho (mem_filter.mp hu).2))
        exact ⟨k, hk, fun _ => he⟩
      · exact ⟨0, Nat.zero_le _, fun h => (hi h).elim⟩
    choose c hc he using hall
    obtain ⟨R, hR, hr⟩ := ih c (fun i _ => hc i)
    refine ⟨R, hR, ?_⟩
    intro g e hg
    have hw : 2 * ∑ i ∈ F, (c i:ℝ) * g i =
        (∑ i ∈ F, (a i:ℝ) * g i) + ∑ i ∈ F, σ i * g i := by
      rw [mul_sum, ← sum_add_distrib]
      apply sum_congr rfl
      intro i hi
      rw [← mul_assoc, he i hi, add_mul]
    have hid :
        (2:ℝ)^(m+1) * (∑ i ∈ R, g i) - ∑ i ∈ F, (a i:ℝ)*g i =
        2 * ((2:ℝ)^m * (∑ i ∈ R, g i) - ∑ i ∈ F, (c i:ℝ)*g i) +
          ∑ i ∈ F, σ i * g i := by
      rw [pow_succ']
      linarith only [hw]
    rw [hid]
    apply (abs_add_le _ _).trans
    rw [abs_mul, abs_of_pos (show (0:ℝ) < 2 by norm_num), pow_succ']
    linarith only [hr g e hg, hσ g e hg]

private lemma real_round (F : Finset I) (T : (I → ℝ) → ℝ → Prop)
    (h : Signable F T) (hn : ∀ g e, T g e → 0 ≤ e) (w : I → ℝ)
    (hw : ∀ i ∈ F, 0 ≤ w i ∧ w i ≤ 1) {ζ : ℝ} (hζ : 0 < ζ) :
    ∃ R ⊆ F, ∀ g e, T g e →
      |(∑ i ∈ R, g i) - ∑ i ∈ F, w i * g i| ≤ (e+ζ) * ∑ i ∈ F, |g i| := by
  obtain ⟨m, hm⟩ := pow_unbounded_of_one_lt (1/ζ) (show (1:ℝ) < 2 by norm_num)
  have hp : 0 < (2:ℝ)^m := by positivity
  let a (i : I) := ⌊(2:ℝ)^m * w i⌋₊
  have ha (i : I) (hi : i ∈ F) : a i ≤ 2^m := by
    apply Nat.floor_le_of_le
    rw [Nat.cast_pow, Nat.cast_two]
    exact mul_le_of_le_one_right hp.le (hw i hi).2
  obtain ⟨R, hR, hr⟩ := dyadic_round F T h m a ha
  refine ⟨R, hR, ?_⟩
  intro g e hg
  have hf : |(∑ i ∈ F, (a i:ℝ) * g i) - (2:ℝ)^m * (∑ i ∈ F, w i * g i)| ≤
      ∑ i ∈ F, |g i| := by
    rw [mul_sum, ← sum_sub_distrib]
    apply (abs_sum_le_sum_abs _ _).trans
    apply sum_le_sum
    intro i hi
    rw [← mul_assoc, ← sub_mul, abs_mul]
    apply mul_le_of_le_one_left (abs_nonneg _)
    have h₁ : (a i:ℝ) ≤ (2:ℝ)^m * w i := Nat.floor_le (mul_nonneg hp.le (hw i hi).1)
    have h₂ : (2:ℝ)^m * w i < (a i:ℝ) + 1 := Nat.lt_floor_add_one _
    rw [abs_le]
    constructor <;> linarith only [h₁, h₂]
  apply le_of_mul_le_mul_left _ hp
  rw [← abs_of_pos hp, ← abs_mul, abs_of_pos hp, mul_sub]
  apply (abs_sub_le _ (∑ i ∈ F, (a i:ℝ) * g i) _).trans
  have hs : 0 ≤ ∑ i ∈ F, |g i| := sum_nonneg fun _ _ => abs_nonneg _
  have ht := mul_le_mul_of_nonneg_right ((div_lt_iff₀ hζ).mp hm).le hs
  linarith only [hf, hr g e hg, ht, mul_nonneg (hn g e hg) hs]

/-- For arbitrary edge weights in the unit interval, one set simultaneously
rounds every energy and every signed cut. The extra ζ accounts for truncation
to a common dyadic denominator. -/
theorem round_weights [DecidableEq V] [DecidableEq B]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V} {b : V → V → B} {ε δ ζ : ℝ}
    (h : Available F x y b ε δ) (he : 0 ≤ ε) (hd : 0 ≤ δ)
    (w : Sym2 V → ℝ) (hw : ∀ i ∈ F, 0 ≤ w i ∧ w i ≤ 1) (hζ : 0 < ζ) :
    ∃ R ⊆ F,
      (∀ f, |en R x y f - ∑ i ∈ F, w i * (grad x y f i)^2| ≤ (ε+ζ) * en F x y f) ∧
      (∀ S, |flow R x y S - ∑ i ∈ F, w i * grad x y (bit S) i| ≤ (δ+ζ) * cut F x y S) := by
  let T (g : Sym2 V → ℝ) (e : ℝ) :=
    (∃ f : V → ℝ, g = (fun i => (grad x y f i)^2) ∧ e = ε) ∨
    (∃ S : Finset V, g = grad x y (bit S) ∧ e = δ)
  have ht : Signable F T := by
    intro U hU
    obtain ⟨σ, hσ, hz, _, h₁, h₂⟩ := h U hU
    refine ⟨σ, hσ, hz, ?_⟩
    intro g e hg
    rcases hg with ⟨f, rfl, rfl⟩ | ⟨S, rfl, rfl⟩
    · simp only [abs_of_nonneg (sq_nonneg (_:ℝ))]
      exact h₁ f
    · exact h₂ S
  have hn : ∀ g e, T g e → 0 ≤ e := by
    intro g e hg
    rcases hg with ⟨_, _, rfl⟩ | ⟨_, _, rfl⟩
    · exact he
    · exact hd
  obtain ⟨R, hR, hr⟩ := real_round F T ht hn w hw hζ
  refine ⟨R, hR, ?_, ?_⟩
  · intro f
    have hf := hr _ _ (.inl ⟨f, rfl, rfl⟩)
    simp only [abs_of_nonneg (sq_nonneg (_:ℝ))] at hf
    exact hf
  · intro S
    exact hr _ _ (.inr ⟨S, rfl, rfl⟩)

#print axioms round_weights
end Erdos585.Common
