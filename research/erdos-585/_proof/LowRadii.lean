/- Apache-2.0. Radius and degree requirements on the three successive sizes. -/
import LowParameters
open Filter
namespace Erdos585.Dense.Scale
noncomputable section

theorem last_power {C : ℕ} {A : ℝ} (hC : 2 ≤ C) (ha : 0 < A) :
    ∃ K : ℕ, 0 < K ∧ ∀ z : ℕ, 2 ≤ z → ∃ g : ℕ,
      A * Real.log ((z:ℝ)^3) ≤ g ∧ C^(g+1) ≤ z^K := by
  have hcp : (0:ℝ) < C := by exact_mod_cast (by omega : 0 < C)
  have hco : 0 ≤ Real.log (C:ℝ) := Real.log_nonneg (by exact_mod_cast (by omega : 1 ≤ C))
  obtain ⟨K,hK⟩ := exists_nat_gt ((3*A+4)*Real.log C)
  have hpos : (0:ℝ) < K := lt_of_le_of_lt (by positivity) hK
  refine ⟨K,by exact_mod_cast hpos,?_⟩
  intro z hz
  have hzr : (2:ℝ) ≤ z := by exact_mod_cast hz
  have hp : 0 < (z:ℝ) := by linarith
  have hlog : 1/2 ≤ Real.log z := by
    apply le_trans _ (Real.log_le_log (by norm_num) hzr)
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<(2:ℝ)⁻¹)
    rw [Real.log_inv] at h
    norm_num at h
    linarith
  let g := ⌈A * Real.log ((z:ℝ)^3)⌉₊
  refine ⟨g,Nat.le_ceil _,?_⟩
  have hg : (g:ℝ) + 1 ≤ (3*A+4)*Real.log z := by
    have h := Nat.ceil_lt_add_one (show 0 ≤ A * Real.log ((z:ℝ)^3) from
      mul_nonneg ha.le (Real.log_nonneg (one_le_pow₀ (by linarith))))
    unfold g
    rw [Real.log_pow] at h ⊢
    push_cast at h ⊢
    linarith
  have ht : (C:ℝ)^(g+1) ≤ (z:ℝ)^K := by
    apply (Real.log_le_log_iff (by positivity) (by positivity)).mp
    rw [Real.log_pow,Real.log_pow,Nat.cast_add,Nat.cast_one]
    calc
      _ ≤ (3*A+4)*Real.log z * Real.log C := mul_le_mul_of_nonneg_right hg hco
      _ = (3*A+4)*Real.log C * Real.log z := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hK.le (by linarith)
  exact_mod_cast ht

theorem radii {t z q : ℕ} {A L : ℝ} (hz : 0 < z) (hzt : z ≤ t)
    (ha : 0 < A) (hA : 3*A ≤ (z:ℝ)) (hL : L ≤ (z:ℝ))
    (ht : t ≤ 2^z) (hq : q+1 ≤ t) :
    L ≤ (2:ℝ)^t ∧ A * Real.log ((2:ℝ)^t) ≤ (↑(t^2:ℕ):ℝ) ∧
    L ≤ (t:ℝ)^3 ∧ A * Real.log ((t:ℝ)^3) ≤ (↑(z^2:ℕ):ℝ) ∧
    L ≤ (z:ℝ)^3 ∧ (↑((q+1)^(t^2):ℕ):ℝ) ≤ Real.exp ((t:ℝ)^3) ∧
    (↑((q+1)^(z^2):ℕ):ℝ) ≤ Real.exp ((z:ℝ)^3) := by
  have hzr : (1:ℝ) ≤ z := by exact_mod_cast hz
  have htr : (z:ℝ) ≤ t := by exact_mod_cast hzt
  have hte : (t:ℝ) ≤ 2^z := by exact_mod_cast ht
  have hq' : (q:ℝ)+1 ≤ t := by exact_mod_cast hq
  have h2 : Real.log 2 ≤ 1 := by linarith only [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<2)]
  have h₂ : (2:ℝ) ≤ Real.exp 1 := by linarith only [Real.add_one_le_exp 1]
  have size (x : ℕ) (h : (q:ℝ)+1 ≤ 2^x) :
      (↑((q+1)^(x^2):ℕ):ℝ) ≤ Real.exp ((x:ℝ)^3) := by
    push_cast
    have h' := h.trans (pow_le_pow_left₀ (by norm_num) h₂ _)
    rw [← Real.exp_natCast_mul,mul_one] at h'
    apply le_trans (pow_le_pow_left₀ (by positivity) h' _)
    rw [← Real.exp_natCast_mul,Nat.cast_pow]
    exact le_of_eq (congrArg Real.exp (by ring))
  have htt : (t:ℝ) ≤ 2^t := by exact_mod_cast (Nat.lt_two_pow_self (n:=t)).le
  refine ⟨hL.trans (htr.trans htt),?_,(hL.trans htr).trans
      (le_self_pow₀ (by linarith) (by decide)),?_,
      hL.trans (le_self_pow₀ hzr (by decide)),size t (hq'.trans htt),size z (hq'.trans hte)⟩
  · rw [Real.log_pow,Nat.cast_pow]
    have h := mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg t)
    rw [mul_one] at h
    exact (mul_le_mul_of_nonneg_left h ha.le).trans (by
      rw [sq]; exact mul_le_mul_of_nonneg_right (by linarith) (by positivity))
  · have h := Real.log_le_log (by linarith) hte
    rw [Real.log_pow] at h
    have hw := mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg z)
    have hh : Real.log t ≤ (z:ℝ) := by linarith
    rw [Real.log_pow,Nat.cast_pow]
    norm_num
    linarith only [mul_le_mul_of_nonneg_left hh ha.le,
      mul_le_mul_of_nonneg_right hA (Nat.cast_nonneg z)]
#print axioms last_power
#print axioms radii
end
end Erdos585.Dense.Scale
