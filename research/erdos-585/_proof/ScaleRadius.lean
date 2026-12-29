/- Apache-2.0. Choose a dyadic scale large enough for the counting budget
   while keeping the required radius logarithmic in the size parameter. -/
import SignPattern
import Mathlib.Analysis.SpecialFunctions.Log.Basic

namespace Erdos585.Bands

private lemma log_two_lower : (1 : ℝ) / 2 ≤ Real.log 2 := by
  have h := Real.log_le_sub_one_of_pos (by norm_num : 0 < (2 : ℝ)⁻¹)
  rw [Real.log_inv] at h
  linarith only [h]

private lemma size_budget (T : ℝ) (s : ℕ) (hT : 256 ≤ T) (hs : T ≤ (2 : ℝ)^s)
    (m : ℕ) (hm : (m : ℝ) ≤ Real.exp T) :
    8 * (m*m) ≤ 2^(2^(s+4)) := by
  have h : (8 : ℝ) * (Real.exp T * Real.exp T) ≤ (2 : ℝ)^(2^(s+4) : ℕ) := by
    rw [← Real.log_le_log_iff (by positivity) (by positivity),Real.log_mul (by norm_num)
      (by positivity),Real.log_mul (by positivity) (by positivity),Real.log_exp,Real.log_pow]
    push_cast
    rw [pow_add]
    have h₈ := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 8)
    have h₂ := mul_le_mul_of_nonneg_left log_two_lower (show 0 ≤ (2 : ℝ)^s by positivity)
    linarith only [hT,hs,h₈,h₂]
  have h' := (mul_le_mul_of_nonneg_left (mul_self_le_mul_self (Nat.cast_nonneg _) hm)
    (show (0 : ℝ) ≤ 8 by norm_num)).trans h
  exact_mod_cast h'

/-- The first dyadic power above T simultaneously dominates the fixed
    thresholds, the cubic scale requirement and every size up to exp T. -/
theorem scale_radius (t ℓ : ℕ) (c : ℝ) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ T → ∃ s : ℕ,
      8 ≤ s ∧ ℓ ≤ 2^s ∧ c*T^2 ≤ ((2 : ℝ)^s)^3 ∧
      (↑(2*((32*t+64)*s)+2 : ℕ) : ℝ) ≤ A * Real.log T ∧
      ∀ m : ℕ, (m : ℝ) ≤ Real.exp T → 8*(m*m) ≤ 2^(2^(s+4)) := by
  refine ⟨8*(32*(t : ℝ)+64)+4,max 256 (max (ℓ : ℝ) c),by positivity,
    le_trans (by norm_num : (1 : ℝ) ≤ 256) (le_max_left _ _),?_⟩
  intro T h
  obtain ⟨hT,hℓ,hc⟩ := (show 256 ≤ T ∧ (ℓ : ℝ) ≤ T ∧ c ≤ T by
    simpa only [max_le_iff] using h)
  obtain ⟨n,hn,hn'⟩ := exists_nat_pow_near (show 1 ≤ T by linarith only [hT])
    (by norm_num : (1 : ℝ) < 2)
  refine ⟨n+1,?_,?_,?_,?_,size_budget T (n+1) hT hn'.le⟩
  · by_contra! hbad
    have hpow := pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2)
      (show n+1 ≤ 8 by omega)
    exact (hn'.not_ge (hpow.trans (by norm_num; exact hT)))
  · exact_mod_cast hℓ.trans hn'.le
  · calc
      _ ≤ T*T^2 := mul_le_mul_of_nonneg_right hc (sq_nonneg _)
      _ = T^3 := by ring
      _ ≤ _ := pow_le_pow_left₀ (by linarith only [hT]) hn'.le 3
  · have hlog := Real.log_le_log (by positivity) hn
    rw [Real.log_pow] at hlog
    have hlog' := log_two_lower.trans (Real.log_le_log (by norm_num)
      (show 2 ≤ T by linarith only [hT]))
    have hs : (n : ℝ) + 1 ≤ 4 * Real.log T := by
      linarith only [hlog,hlog',mul_le_mul_of_nonneg_left log_two_lower
        (Nat.cast_nonneg (α := ℝ) n)]
    push_cast
    have hh := mul_le_mul_of_nonneg_left hs (show 0 ≤ 32*(t : ℝ)+64 by positivity)
    linarith only [hh,hlog']

#print axioms scale_radius
end Erdos585.Bands
