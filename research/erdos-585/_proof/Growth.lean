/- Apache-2.0. What remains to prove the asymptotic statement.
   All unproved mathematical inputs are explicit theorem arguments. -/
import Endpoints
namespace Erdos585.Dense
open Finset SimpleGraph Common Router Filter Asymptotics
noncomputable section

theorem threshold (low : LowExtraction) (high : HighExtraction) (ham : NoStandoff) :
    ∃ h : ℕ, ∀ᶠ n : ℕ in atTop, maxEdges n < 4*n*width h n := by
  unfold LowExtraction at low
  unfold HighExtraction at high
  unfold NoStandoff at ham
  obtain ⟨H,_,hh⟩ := reduction
  obtain ⟨h,hH,hl,hu,ha⟩ := ((eventually_ge_atTop H).and (low.and (high.and ham))).exists
  obtain ⟨A₀,L₀,hno⟩ := ha
  obtain ⟨A,L,hA,hL,hA₀,hL₀,hc⟩ := hh h hH A₀ L₀
  refine ⟨h,?_⟩
  filter_upwards [eventually_gt_atTop 0,hl A L hA hL,hu A L hA hL] with n hn hlow hhigh
  obtain ⟨G,hG,he⟩ := attainable n
  by_contra! ht
  obtain ⟨hk,hf⟩ := hc hn G (ht.trans_eq he.symm) hG
  rcases hf with ⟨hh₁,h₁⟩ | ⟨hh₂,h₂⟩ | h₃
  · exact h₁ (hlow G hk hG hh₁)
  · exact h₂ (hhigh G hk hh₂)
  · exact hno n G (h₃.weaken hA₀ hL₀ hL)

private lemma clog_le (n : ℕ) (hn : 1 < n) :
    (Nat.clog 2 n:ℝ) ≤ 2*Real.log n + 1 := by
  have ht : (2:ℝ) ^ (Nat.clog 2 n).pred ≤ (n:ℝ) := by
    exact_mod_cast (Nat.pow_pred_clog_lt_self 2 hn).le
  have ht' := Real.log_le_log (by positivity) ht
  rw [Real.log_pow] at ht'
  have h2 : 1/2 ≤ Real.log 2 := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<(2:ℝ)⁻¹)
    rw [Real.log_inv] at h
    norm_num at h
    linarith
  have hc : (Nat.clog 2 n:ℝ) ≤ ((Nat.clog 2 n).pred:ℝ)+1 := by
    exact_mod_cast (show Nat.clog 2 n ≤ (Nat.clog 2 n).pred+1 by rw [Nat.pred_eq_sub_one]; omega)
  linarith only [ht',hc,mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg (Nat.clog 2 n).pred)]

lemma groups_le : ∀ᶠ n : ℕ in atTop, (groups n:ℝ) ≤ 8*Real.log (Real.log n) := by
  have t : Tendsto (fun n:ℕ => Real.log (n:ℝ)) atTop atTop :=
    Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  have u : Tendsto (fun n:ℕ => Real.log (Real.log n)) atTop atTop :=
    Real.tendsto_log_atTop.comp t
  filter_upwards [eventually_gt_atTop 2,t.eventually (eventually_ge_atTop 1),
    u.eventually (eventually_ge_atTop 1)] with n hn hl hu
  change 1 ≤ Real.log n at hl
  change 1 ≤ Real.log (Real.log n) at hu
  have hc : 1 < Nat.clog 2 n := (Nat.lt_clog_iff_pow_lt (by decide : 1 < 2)).mpr
    (by simpa using hn)
  have he : (Nat.clog 2 n:ℝ) ≤ 3*Real.log n := by
    linarith only [clog_le n (by omega),hl]
  have hlog := Real.log_le_log (by positivity) he
  rw [Real.log_mul (by norm_num) (by linarith : Real.log n ≠ 0)] at hlog
  unfold groups
  push_cast
  linarith only [clog_le _ hc,hu,hlog,Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<3)]

theorem upper_of_inputs (low : LowExtraction) (high : HighExtraction) (ham : NoStandoff) :
    (fun n:ℕ => (maxEdges n:ℝ)) =O[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  obtain ⟨h,ht⟩ := threshold low high ham
  apply IsBigO.of_bound (384*(h:ℝ)^2)
  filter_upwards [ht,groups_le] with n hn hg
  rw [Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ maxEdges n)]
  have H : (maxEdges n:ℝ) ≤ 4*(n:ℝ)*(12*(h:ℝ)^2*groups n) := by
    unfold width at hn
    exact_mod_cast hn.le
  refine H.trans (le_trans ?_ (mul_le_mul_of_nonneg_left (Real.le_norm_self _) (by positivity)))
  linarith only [mul_le_mul_of_nonneg_left hg (by positivity : (0:ℝ) ≤ (n:ℝ)*(h:ℝ)^2)]

theorem theta_of_inputs (low : LowExtraction) (high : HighExtraction) (ham : NoStandoff)
    (lower : (fun n:ℕ => (n:ℝ) * Real.log (Real.log n)) =O[atTop] (fun n => (maxEdges n : ℝ))) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  ⟨upper_of_inputs low high ham,lower⟩

#print axioms threshold
#print axioms groups_le
#print axioms upper_of_inputs
#print axioms theta_of_inputs
end
end Erdos585.Dense
