/- Apache-2.0. A per-scale counting bound for the three matrix tests. -/
import ThreeTests
open Finset
namespace Erdos585.Rademacher
noncomputable section

private lemma rate (p : ℕ) (a b : ℝ) (ha : 0 ≤ a) (hb : 0 < b)
    (h : 8 * (p:ℝ) * a ≤ b^2) :
    ((2*(p:ℝ))*a)^p / b^(2*p) ≤ (1/4:ℝ)^p := by
  rw [div_le_iff₀ (pow_pos hb _),pow_mul,← mul_pow]
  exact pow_le_pow_left₀ (by positivity) (by linarith only [h]) _

private lemma halves (n : ℕ) : (∑ t∈range n, (1/2:ℝ)^t) ≤ 2 := by
  have h := sum_range_sub (fun i => (1/2:ℝ)^i) n
  simp only [pow_succ,pow_zero, sum_sub_distrib,← Finset.sum_mul] at h
  linarith only [h,show (0:ℝ) ≤ (1/2:ℝ)^n by positivity]

private lemma bucket {R : Type*} [Fintype R] (p : R → ℕ)
    (h : ∀ t, 4 * (univ.filter (fun r => p r = t)).card ≤ 2^t) :
    (∑ r, (1/4:ℝ)^(p r)) ≤ 1/2 := by
  let n := univ.sup p + 1
  have hm : ∀ r∈univ, p r ∈ range n :=
    fun _ hr => mem_range.mpr (Nat.lt_succ_of_le (le_sup hr))
  rw [← sum_fiberwise_of_maps_to hm]
  calc
    _ ≤ ∑ t∈range n, (1/4:ℝ) * (1/2:ℝ)^t := by
      apply sum_le_sum
      intro t _
      rw [sum_eq_card_nsmul (b := (1/4:ℝ)^t)
        (fun i hi => by rw [(mem_filter.mp hi).2]), nsmul_eq_mul]
      have hh : 4 * ((univ.filter (fun r => p r=t)).card:ℝ) ≤ (2:ℝ)^t := by
        exact_mod_cast h t
      rw [show (1/2:ℝ)=(2:ℝ)*(1/4) by norm_num,mul_pow]
      linarith only [mul_le_mul_of_nonneg_right hh (show (0:ℝ) ≤ (1/4:ℝ)^t by positivity)]
    _ ≤ _ := by rw [← Finset.mul_sum]; linarith only [halves n]

theorem scale_budget {J R : Type*} [Fintype J] [Fintype R]
    (m : ℕ) (c : R → J → ℝ) (k : Fin 3 → ℕ) (p : R → ℕ)
    (ρ ε : Fin 3 → ℝ) (b : R → ℝ) (he : ∀ i, 0 < ε i) (hb : ∀ r, 0 < b r)
    (hr : ∀ i, 0 ≤ ρ i)
    (hdim : ∀ i, 8 * m ≤ 2^(2^(k i)))
    (hm : ∀ i, 8 * (↑(2^(k i) : ℕ):ℝ) * ρ i ≤ (ε i)^2)
    (hcount : ∀ t, 4 * (univ.filter (fun r => p r = t)).card ≤ 2^t)
    (hs : ∀ r, 8 * (p r:ℝ) * (∑ j, (c r j)^2) ≤ (b r)^2) :
    BudgetMany m c k p ρ ε b := by
  have h₁ : (∑ i, (m : ℝ) * ((2*(↑(2^(k i) : ℕ) : ℝ))*ρ i)^(2^(k i) : ℕ) /
      ((ε i)^(2*2^(k i) : ℕ))) ≤ ∑ _i : Fin 3, (1/8:ℝ) := by
    apply sum_le_sum
    intro i _
    rw [mul_div_assoc]
    apply (mul_le_mul_of_nonneg_left (rate _ _ _ (hr i) (he i) (hm i)) (Nat.cast_nonneg m)).trans
    have h : 8 * (m:ℝ) ≤ (2:ℝ)^(2^(k i) : ℕ) := by exact_mod_cast hdim i
    have hh := mul_le_mul_of_nonneg_right h (show (0:ℝ) ≤ (1/4:ℝ)^(2^(k i):ℕ) by positivity)
    rw [← mul_pow] at hh
    have ht : ((2:ℝ)*(1/4))^(2^(k i):ℕ) ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
    linarith only [hh,ht]
  have h₂ : (∑ r, ((2*(p r):ℝ) * ∑ j, (c r j)^2)^(p r) / ((b r)^(2*p r))) ≤ 1/2 :=
    (sum_le_sum fun r _ => rate _ _ _ (sum_nonneg fun _ _ => sq_nonneg _) (hb r)
      (hs r)).trans (bucket p hcount)
  rw [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul] at h₁
  unfold BudgetMany
  linarith only [h₁,h₂]

#print axioms scale_budget
end
end Erdos585.Rademacher
