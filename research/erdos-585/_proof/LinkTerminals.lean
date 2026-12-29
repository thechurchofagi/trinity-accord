/- Apache-2.0. Terminal sparsity implies the whole tree budget. -/
import LinkZone
namespace Erdos585.Link
open Finset SimpleGraph Bands Switching Common
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C b : ℝ} {g u n : ℕ} {S : Finset V}

theorem terminal_budget (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (ht : 2 ≤ T) (hu : u = pairRadius d T)
    (he : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    {X : Finset V} (hx : X ⊆ zone H S u) (v : V) :
    load ((W H ^ (100*u)) v) X ≤ 1/(2*T^10) := by
  have h₀ : 4 ≤ d := (show (4:ℝ) ≤ 2^2 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num) (by decide : 2 ≤ 400)).trans hd)
  have h₁ : 1 ≤ T := by linarith only [ht]
  have ht' : 0 < T := by linarith only [ht]
  have hd' : 0 < d := by linarith only [h₀]
  have hs (v) : ∑ y, W H v y = 1 := by
    have h : 0 < (H.degree v:ℝ) :=
      lt_of_lt_of_le (by positivity) (ham_degrees a hd v).1
    have heq : univ.filter (H.Adj v) = H.neighborFinset v := by ext; simp
    simp only [W,Matrix.of_apply,← sum_filter,heq,sum_const,nsmul_eq_mul,
      card_neighborFinset_eq_degree]
    field_simp
  have hk : T^10000 ≤ d^u := by
    rw [hu]
    exact pair_radius_lower (by linarith only [h₀]) ht
  have hh : (1+2*d)^u ≤ (d^u)^2 := by
    rw [← pow_mul,Nat.mul_comm u,pow_mul]
    exact pow_le_pow_left₀ (by positivity) (by nlinarith only [h₀,sq_nonneg (d-4)]) _
  have hm : 2*T^10 ≤ (d^u)^3 := by
    have h' : 2*T^10 ≤ T^11 := by
      rw [pow_succ' T 10]
      exact mul_le_mul_of_nonneg_right ht (by positivity)
    exact ((h'.trans (pow_le_pow_right₀ h₁ (by decide : 11 ≤ 10000))).trans hk).trans
      (le_self_pow₀ ((one_le_pow₀ h₁).trans hk) (by decide))
  have hz := zone_bound a hd hs he u v
  refine le_trans (sum_le_sum_of_subset_of_nonneg hx (fun i _ _ => walk_nonneg H _ v i))
    (hz.trans ?_)
  calc
    _ ≤ (d^u)^2 * (1/(d^u)^5) := mul_le_mul_of_nonneg_right hh (by positivity)
    _ = 1/(d^u)^3 := by field_simp
    _ ≤ _ := one_div_le_one_div_of_le (by positivity) hm

#print axioms terminal_budget
end
end Erdos585.Link
