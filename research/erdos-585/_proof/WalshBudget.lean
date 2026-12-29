/- Apache-2.0. Simultaneous moment budgets for three families of bounded
   local tests indexed by their Walsh degrees. -/
import RepairJoint

namespace Erdos585.Common
open Erdos585.Rademacher Finset
noncomputable section

def spreadCost (a b : ℕ) (ρ : ℝ) := (a:ℝ)*b*(((2:ℝ)^b*32)^2*ρ)
def allowance (b : ℕ) := (1:ℝ)/8192/((b:ℝ)+1)

private lemma moment_rate (p : ℕ) (a b : ℝ) (ha : 0 ≤ a) (hb : 0 < b)
    (h : 8 * (p:ℝ) * a ≤ b^2) :
    ((2*(p:ℝ))*a)^p / b^(2*p) ≤ (1/4:ℝ)^p := by
  rw [div_le_iff₀ (pow_pos hb _),pow_mul,← mul_pow]
  exact pow_le_pow_left₀ (by positivity) (by linarith only [h]) _

theorem walsh_budget {J : Type*} [Fintype J] (m s a b : ℕ)
    (hm : 8*m ≤ 2^(2^(s+4))) (hb : 3*b ≤ 2^s)
    (hc : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ allowance b ^ 2) :
    BudgetMany m (fun (_ : Empty) (_:J) => (0:ℝ)) (fun _ : Fin 3 × Fin b => s+4)
      (fun _ => 0) (fun _ => spreadCost a b (4/((2:ℝ)^s)^13))
      (fun _ => allowance b) (fun _ => 1) := by
  let p : ℕ := 2^(s+4)
  let c := spreadCost a b (4/((2:ℝ)^s)^13)
  have hr := moment_rate p c (allowance b) (by unfold c spreadCost; positivity)
    (by unfold allowance; positivity) hc
  have hsp : s ≤ p := le_trans (Nat.le_add_right s 4) (Nat.lt_two_pow_self).le
  have h₁ : (3:ℝ)*b ≤ (2:ℝ)^p := by
    exact_mod_cast (hb.trans (pow_le_pow_right₀ (by decide : 1 ≤ (2:ℕ)) hsp))
  have h₂ : 8*(m:ℝ) ≤ (2:ℝ)^p := by exact_mod_cast hm
  unfold BudgetMany
  simp only [Fintype.sum_empty,add_zero]
  rw [sum_const,card_univ,Fintype.card_prod,Fintype.card_fin,
    Fintype.card_fin,nsmul_eq_mul,Nat.cast_mul,Nat.cast_ofNat,mul_div_assoc,← mul_assoc]
  have hbound : (3:ℝ) * b * m ≤ (2:ℝ)^p * ((2:ℝ)^p / 8) :=
    mul_le_mul h₁ (by linarith only [h₂]) (by positivity) (by positivity)
  apply lt_of_le_of_lt (mul_le_mul hbound hr (by unfold c spreadCost allowance; positivity)
    (by positivity))
  rw [show (2:ℝ)^p * ((2:ℝ)^p / 8) * (1/4:ℝ)^p =
      ((2:ℝ)^p * (2:ℝ)^p * (1/4:ℝ)^p)/8 by ring, ← mul_pow, ← mul_pow]
  norm_num

theorem walsh_cost (a b : ℕ) :
    ∃ ℓ:ℕ, ∀ s:ℕ, ℓ ≤ 2^s → 3*b ≤ 2^s ∧
      8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ allowance b ^ 2 := by
  let K := 8*16*(a:ℝ)*b*((2:ℝ)^b*32)^2*4
  have he : 0 < allowance b := by unfold allowance; positivity
  refine ⟨max (3*b) ⌈K / (allowance b)^2⌉₊, ?_⟩
  intro s hs
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hs
  refine ⟨h₁,?_⟩
  have hh : K / (allowance b)^2 ≤ (2:ℝ)^s := (Nat.le_ceil _).trans (by exact_mod_cast h₂)
  have hp : 1 ≤ (2:ℝ)^s := one_le_pow₀ (by norm_num)
  have h₃ : K ≤ ((2:ℝ)^s)^12*(allowance b)^2 :=
    (div_le_iff₀ (by positivity)).mp (hh.trans (by
      simpa using (pow_le_pow_right₀ hp (by decide : 1 ≤ 12))))
  have hid : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) =
      K / ((2:ℝ)^s)^12 := by
    unfold spreadCost K
    push_cast
    rw [pow_add]
    field_simp
    ring
  rw [hid, div_le_iff₀ (by positivity),mul_comm]
  exact h₃

#print axioms walsh_budget
#print axioms walsh_cost
end
end Erdos585.Common
