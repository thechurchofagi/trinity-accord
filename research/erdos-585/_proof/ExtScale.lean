/- Apache-2.0. Initial and terminal ambient row budgets for iterated sampling. -/
import GrowPool
namespace Erdos585.Extra
open Finset SimpleGraph Bands Link
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T ε δ : ℝ} {n g : ℕ} {B J : Finset V}

theorem thin_steps {δ : ℝ} (hδ : 0 < δ) (hs : δ ≤ 1/4) :
    ∃ n : ℕ, δ/16 ≤ 1/(2:ℝ)^n ∧ 1/(2:ℝ)^n ≤ δ/8 := by
  have hh : 1 ≤ 16/δ := (le_div_iff₀ hδ).mpr (by linarith only [hs])
  obtain ⟨n,hn,hn'⟩ := exists_nat_pow_near hh (by norm_num : (1:ℝ) < 2)
  rw [le_div_iff₀ hδ] at hn
  rw [div_lt_iff₀ hδ,pow_succ] at hn'
  refine ⟨n,?_,?_⟩
  · rw [div_le_div_iff₀ (by norm_num) (by positivity)]
    linarith only [hn]
  · rw [div_le_div_iff₀ (by positivity) (by norm_num)]
    linarith only [hn']

theorem start_rows (a : Common.HamInput H d C T g) (hd : 2^400 ≤ d)
    (he : 0 < ε) (he' : ε ≤ 1/8) (htau : d^(-(1:ℝ)/40) ≤ ε/4)
    (hb : ∀ v, load (W H v) B ≤ ε/4) (v : V) :
    (1-ε)*d ≤ (#(H.neighborFinset v ∩ (univ \ B)):ℝ) ∧
    (#(H.neighborFinset v ∩ (univ \ B)):ℝ) ≤ (1+ε)*d := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  obtain ⟨hl,hu⟩ := pool_degrees a hd v
  have hp : 0 < (H.degree v:ℝ) := lt_of_lt_of_le (by positivity) hl
  have hs := hb v
  rw [pool_load,div_le_iff₀ hp] at hs
  obtain ⟨w,hw,hrow⟩ := a.2.2.2
  have hc (y : V) (hy : y ∈ H.neighborFinset v) : |w s(v,y) - 1| ≤ ε/4 :=
    (hw _ (mem_edgeFinset.mpr (H.mem_edgeSet.mpr ((H.mem_neighborFinset _ _).mp hy)))).trans htau
  have hh := (abs_sum_le_sum_abs _ _).trans (sum_le_sum hc)
  rw [sum_sub_distrib,hrow,sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul,
    card_neighborFinset_eq_degree] at hh
  obtain ⟨h₁,h₂⟩ := abs_le.mp hh
  have hsum : (#(H.neighborFinset v ∩ B):ℝ) +
      (#(H.neighborFinset v ∩ (univ \ B)):ℝ) = H.degree v := by
    have h := card_filter_add_card_filter_not (s:=H.neighborFinset v) (· ∈ B)
    rw [filter_mem_eq_inter,card_neighborFinset_eq_degree] at h
    rw [show H.neighborFinset v ∩ (univ \ B) =
      (H.neighborFinset v).filter (· ∉ B) by ext; simp]
    exact_mod_cast h
  have h₃ := mul_le_mul_of_nonneg_left hu he.le
  have h₄ := mul_le_mul_of_nonneg_right he' hd'.le
  have h₅ := Nat.cast_nonneg (α:=ℝ) (#(H.neighborFinset v ∩ B))
  constructor <;> linarith only [h₁,h₂,h₃,h₄,h₅,hs,hsum,mul_nonneg he.le hd'.le]

theorem end_rows (a : Common.HamInput H d C T g) (hd : 2^400 ≤ d)
    (hδ : 0 < δ) (hl : δ/16 ≤ 1/(2:ℝ)^n) (hu : 1/(2:ℝ)^n ≤ δ/8)
    (hr : ∀ v, (1-(1:ℝ)/8)*(d/2^n) ≤ (#(H.neighborFinset v ∩ J):ℝ) ∧
      (#(H.neighborFinset v ∩ J):ℝ) ≤ (1+1/8)*(d/2^n)) : Link.PoolRows H d δ J := by
  intro v
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have h := (pool_degrees a hd v).1
  have hp : 0 < (H.degree v:ℝ) := lt_of_lt_of_le (by positivity) h
  rw [pool_load,div_le_iff₀ hp]
  have hl' := mul_le_mul_of_nonneg_left hl hd'.le
  have hu' := mul_le_mul_of_nonneg_left hu hd'.le
  rw [← mul_div_assoc d 1,mul_one] at hl' hu'
  refine ⟨?_,?_,?_⟩ <;>
    linarith only [(hr v).1,(hr v).2,hl',hu',mul_nonneg hδ.le hd'.le,
      mul_le_mul_of_nonneg_left h hδ.le]

theorem tau_scale (he : 0 < ε) (hd : (4/ε)^40 ≤ d) : d^(-(1:ℝ)/40) ≤ ε/4 := by
  have h : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hf : 4/ε ≤ d^((1:ℝ)/40) := by
    refine le_trans ?_ (Real.rpow_le_rpow (by positivity) hd (by norm_num : (0:ℝ) ≤ 1/40))
    rw [← Real.rpow_natCast_mul (by positivity)]
    norm_num
  rw [neg_div,Real.rpow_neg h.le,← one_div]
  refine (one_div_le_one_div_of_le (by positivity) hf).trans_eq ?_
  rw [one_div,inv_div]

#print axioms thin_steps
#print axioms start_rows
#print axioms end_rows
#print axioms tau_scale
end
end Erdos585.Extra
