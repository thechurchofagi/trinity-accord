/- Apache-2.0. Iterated sampling with common ambient vertex set.
   All size and girth thresholds are chosen before the input graph. -/
import ExtStep
namespace Erdos585.Extra
open Common Finset SimpleGraph
noncomputable section

def tol (n : ℕ) := (1:ℝ)/8 / 4^n

lemma tol_pos (n : ℕ) : 0 < tol n := by unfold tol; positivity

lemma tol_le (n : ℕ) : tol n ≤ 1/8 :=
  div_le_self (by norm_num) (one_le_pow₀ (by norm_num))

lemma tol_step (n : ℕ) : 4*tol (n+1) = tol n := by
  unfold tol
  rw [pow_succ]
  field_simp

theorem thin (n : ℕ) (d C : ℝ) (hc : 1 ≤ C)
    (hd : 2^2000 ≤ d/2^n) (he : (1/tol n)^16 ≤ d/2^n) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V]
      (H : SimpleGraph V) [DecidableRel H.Adj],
      (Fintype.card V:ℝ) ≤ Real.exp T → Split.NoShort H g →
      (∀ i, (H.degree i:ℝ) ≤ (2*(d/2^n))^2) →
      ∀ U : Finset V, Good H U d (tol n) C T →
      ∃ J ⊆ U, Good H J (d/2^n) (1/8) (216^n*C) T := by
  induction n generalizing d C with
  | zero =>
    refine ⟨1,1,zero_lt_one,le_rfl,?_⟩
    intro T _ g _ V _ _ H _ _ _ _ U hU
    exact ⟨U,Subset.rfl,by simpa only [tol,pow_zero,div_one,one_mul] using hU⟩
  | succ n ih =>
    have eq : d/2/2^n = d/2^(n+1) := by rw [pow_succ];field_simp
    have hp : 0 < d := (div_pos_iff_of_pos_right (by positivity : (0:ℝ)<2^(n+1))).mp
      (lt_of_lt_of_le (by positivity) hd)
    have hd' : d/2^(n+1) ≤ d := div_le_self hp.le (one_le_pow₀ (by norm_num))
    have he' : (1/tol n)^16 ≤ d/2/2^n := by
      rw [eq]
      apply le_trans _ he
      apply pow_le_pow_left₀ (one_div_nonneg.mpr (tol_pos n).le)
      apply one_div_le_one_div_of_le (tol_pos _)
      linarith only [tol_step n,tol_pos (n+1)]
    obtain ⟨A,T₀,ha,h₀,h⟩ := ih (d/2) (216*C) (by linarith only [hc])
      (by rw [eq];exact hd) he'
    obtain ⟨B,T₁,hb,h₁,hb'⟩ := single_round d C
      (hd.trans (hd'.trans (by linarith only [hp]))) hc
    refine ⟨max A B,max T₀ T₁,ha.trans_le (le_max_left ..),h₀.trans (le_max_left ..),?_⟩
    intro T ht g hg V _ _ H _ hn hcy hcol U hU
    obtain ⟨ht₀,ht₁⟩ := max_le_iff.mp ht
    have hlog := Real.log_nonneg (h₀.trans ht₀)
    have htol := tol_pos (n+1)
    have hsmall : (2*d)^(-(1:ℝ)/16) ≤ tol (n+1) := by
      have hsc : (32/(32*tol (n+1)))^16 ≤ d := by
        rw [show (32:ℝ)/(32*tol (n+1)) = 1/tol (n+1) by field_simp]
        exact he.trans hd'
      apply (Link.pool_scale (by positivity) hsc).trans
      exact le_of_eq (by ring)
    obtain ⟨W,hw,hw'⟩ := hb' T ht₁ g
      ((mul_le_mul_of_nonneg_right (le_max_right ..) hlog).trans hg) H hn hcy
      (fun i => (hcol i).trans (pow_le_pow_left₀ (by positivity)
        (mul_le_mul_of_nonneg_left hd' (by norm_num)) _)) _ hsmall (tol_le _) U hU
    rw [tol_step] at hw'
    obtain ⟨J,hj,hj'⟩ := h T ht₀ g
      ((mul_le_mul_of_nonneg_right (le_max_left ..) hlog).trans hg) H hn hcy
      (by rw [eq];exact hcol) W hw'
    rw [eq,← mul_assoc,← pow_succ] at hj'
    exact ⟨J,hj.trans hw,hj'⟩

#print axioms thin
end
end Erdos585.Extra
