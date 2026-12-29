/- Apache-2.0. One branching number works at every terminal scale. -/
import GrowHall
namespace Erdos585.Link
open Switching

variable {θ d T : ℝ}

set_option maxRecDepth 5000 in
private lemma grow_round (hd : 2 ≤ d) :
    ∃ n : ℕ, 1 ≤ n ∧ (n:ℝ)^100 < d ∧ d ≤ ((n:ℝ)+1)^100 := by
  classical
  have hex : ∃ m : ℕ, d ≤ ((m:ℝ)+1)^100 := by
    obtain ⟨m,hm⟩ := exists_nat_gt d
    exact ⟨m,(show d ≤ (m:ℝ)+1 by linarith only [hm]).trans
      (le_self_pow₀ (by linarith only [hd,hm]) (by decide))⟩
  let n := Nat.find hex
  have hn : d ≤ ((n:ℝ)+1)^100 := Nat.find_spec hex
  have hp : 1 ≤ n := by
    by_contra! h
    rw [show n = 0 by omega,Nat.cast_zero,zero_add,one_pow] at hn
    linarith only [hd,hn]
  have hl := lt_of_not_ge (Nat.find_min hex (show n-1 < n by omega))
  rw [Nat.cast_pred hp,sub_add_cancel] at hl
  exact ⟨n,hp,hl,hn⟩

private lemma grow_branch_leaves {b : ℕ} (hd : 2 ≤ d) (h : d ≤ (b:ℝ)^100)
    (hT : 2 ≤ T) : T^80 ≤ ((b^pairRadius d T:ℕ):ℝ) := by
  rw [Nat.cast_pow]
  have hd' : 0 < d := by linarith only [hd]
  apply le_of_pow_le_pow_left₀ (by decide : (100:ℕ) ≠ 0) (by positivity)
  rw [← pow_mul,← pow_mul (b:ℝ),Nat.mul_comm (pairRadius d T),pow_mul (b:ℝ)]
  exact ((pow_le_pow_right₀ (by linarith only [hT] : 1 ≤ T)
    (by decide : 80*100 ≤ 10000)).trans (pair_radius_lower hd hT)).trans
      (pow_le_pow_left₀ hd'.le h _)

set_option maxRecDepth 5000 in
theorem grow_branch (hθ : 0 < θ) :
    ∃ D : ℝ, 2^400 ≤ D ∧ ∀ d : ℝ, D ≤ d → ∃ b : ℕ, 1 ≤ b ∧
      (8*(b:ℝ)/θ)^100 < d^3 ∧ ∀ T : ℝ, 2 ≤ T →
        let u := pairRadius d T
        T^80 ≤ ((b^u:ℕ):ℝ) := by
  refine ⟨max (2^400) ((16/θ)^100),le_max_left ..,?_⟩
  intro d hd
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  have h : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : (400:ℕ) ≠ 0)).trans hd₁
  have h' : 1 ≤ d := by linarith only [h]
  obtain ⟨n,hn,hl,hu⟩ := grow_round h
  have hn' : (1:ℝ) ≤ n := by exact_mod_cast hn
  refine ⟨n+1,by omega,?_,fun T ht => grow_branch_leaves h (by simpa only [Nat.cast_add,
    Nat.cast_one] using hu) ht⟩
  have hl' : 8*((n+1:ℕ):ℝ)/θ ≤ 16/θ*(n:ℝ) := by
    rw [div_mul_eq_mul_div]
    apply div_le_div_of_nonneg_right _ hθ.le
    push_cast
    linarith only [hn']
  calc
    _ ≤ (16/θ*(n:ℝ))^100 := pow_le_pow_left₀ (by positivity) hl' _
    _ = (16/θ)^100*(n:ℝ)^100 := mul_pow _ _ _
    _ < d*d := mul_lt_mul_of_le_of_lt_of_nonneg_of_pos hd₂ hl (by positivity)
      (by linarith only [h])
    _ ≤ d^3 := by rw [← sq]; exact pow_le_pow_right₀ h' (by decide)

theorem grow_branch_cost {k N : ℕ} (hk : ((2*(k+1)+1:ℕ):ℝ) ≤ T^4)
    (hn : T^80 ≤ (N:ℝ)) : 8*((k:ℝ)+2)/N ≤ 1/T^18 := by
  push_cast at hk
  have h₀ : 3 ≤ T^4 := by linarith only [hk,Nat.cast_nonneg (α:=ℝ) k]
  have ht : 1 ≤ T^2 := by
    by_contra! h
    have h' := pow_lt_pow_left₀ h (sq_nonneg _) (by decide : (2:ℕ) ≠ 0)
    rw [← pow_mul,one_pow,show (2:ℕ)*2 = 4 by decide] at h'
    linarith only [h',h₀]
  have h8 : 8 ≤ T^8 := by
    rw [show (8:ℕ) = 4*2 from rfl,pow_mul]
    exact (by norm_num : (8:ℝ) ≤ 3^2).trans (pow_le_pow_left₀ (by norm_num) h₀ _)
  have hpos : T ≠ 0 := by rintro rfl; norm_num at h₀
  have hn' : 0 < (N:ℝ) := lt_of_lt_of_le (by positivity) hn
  rw [div_le_div_iff₀ hn' (by positivity),one_mul]
  calc
    _ ≤ (T^8*T^4)*T^18 := mul_le_mul_of_nonneg_right
      (mul_le_mul h8 (by linarith only [hk,Nat.cast_nonneg (α:=ℝ) k])
        (by positivity) (by positivity)) (by positivity)
    _ = (T^2)^15 := by rw [← pow_add,← pow_add,← pow_mul]
    _ ≤ (T^2)^40 := pow_le_pow_right₀ ht (by decide)
    _ = T^80 := (pow_mul T 2 40).symm
    _ ≤ _ := hn

#print axioms grow_branch
#print axioms grow_branch_cost
end Erdos585.Link
