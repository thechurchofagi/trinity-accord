/- Apache-2.0. Local concentration at any prescribed positive accuracy. -/
import WalshChoice

namespace Erdos585.Common
open Erdos585.Rademacher Erdos585.Bands Finset Matrix
namespace Accurate
noncomputable section

def margin (b : ℕ) (ε : ℝ) := ε/((b:ℝ)+1)

private lemma moment_rate (p : ℕ) (a b : ℝ) (ha : 0 ≤ a) (hb : 0 < b)
    (h : 8 * (p:ℝ) * a ≤ b^2) :
    ((2*(p:ℝ))*a)^p / b^(2*p) ≤ (1/4:ℝ)^p := by
  rw [div_le_iff₀ (pow_pos hb _),pow_mul,← mul_pow]
  exact pow_le_pow_left₀ (by positivity) (by linarith only [h]) _

theorem budget {ε : ℝ} (heps : 0 < ε) {J : Type*} [Fintype J] (m s a b : ℕ)
    (hm : 8*m ≤ 2^(2^(s+4))) (hb : 3*b ≤ 2^s)
    (hc : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ margin b ε ^ 2) :
    BudgetMany m (fun (_ : Empty) (_:J) => (0:ℝ)) (fun _ : Fin 3 × Fin b => s+4)
      (fun _ => 0) (fun _ => spreadCost a b (4/((2:ℝ)^s)^13))
      (fun _ => margin b ε) (fun _ => 1) := by
  let p : ℕ := 2^(s+4)
  let c := spreadCost a b (4/((2:ℝ)^s)^13)
  have hr := moment_rate p c (margin b ε) (by unfold c spreadCost; positivity)
    (by unfold margin; positivity) hc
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
  apply lt_of_le_of_lt (mul_le_mul hbound hr (by unfold c spreadCost margin; positivity)
    (by positivity))
  rw [show (2:ℝ)^p * ((2:ℝ)^p / 8) * (1/4:ℝ)^p =
      ((2:ℝ)^p * (2:ℝ)^p * (1/4:ℝ)^p)/8 by ring, ← mul_pow, ← mul_pow]
  norm_num

theorem cost (a b : ℕ) {ε : ℝ} (heps : 0 < ε) :
    ∃ ℓ:ℕ, ∀ s:ℕ, ℓ ≤ 2^s → 3*b ≤ 2^s ∧
      8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ margin b ε ^ 2 := by
  let K := 8*16*(a:ℝ)*b*((2:ℝ)^b*32)^2*4
  have he : 0 < margin b ε := by unfold margin; positivity
  refine ⟨max (3*b) ⌈K / (margin b ε)^2⌉₊, ?_⟩
  intro s hs
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hs
  refine ⟨h₁,?_⟩
  have hh : K / (margin b ε)^2 ≤ (2:ℝ)^s := (Nat.le_ceil _).trans (by exact_mod_cast h₂)
  have hp : 1 ≤ (2:ℝ)^s := one_le_pow₀ (by norm_num)
  have h₃ : K ≤ ((2:ℝ)^s)^12*(margin b ε)^2 :=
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

variable {I J : Type*} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]
    {a b s : ℕ} {P : Matrix I I ℝ} {Q : J → Finset I} {ε : ℝ}

omit [DecidableEq I] in
private lemma dc (C : (J → Bool) → Matrix I I ℝ) (v : I → ℝ) :
    v ⬝ᵥ (walsh C ∅ *ᵥ v) = (∑ w, v ⬝ᵥ (C w *ᵥ v))/(Fintype.card (J → Bool):ℝ) := by
  simp [walsh, charSign, Matrix.smul_mulVec, Matrix.sum_mulVec, dotProduct_smul,
    dotProduct_sum,div_eq_mul_inv,mul_comm]

private lemma reconstruct (heps : 0 < ε) {C : (J → Bool) → Matrix I I ℝ}
    (H : LocalMatrix C Q b 32) (w : J → Bool) (v : I → ℝ)
    (hv : P *ᵥ v = v)
    (h : ∀ n : Fin b, |v ⬝ᵥ (press P (level C (n.val+1)) w *ᵥ v)| ≤
      margin b ε * (v ⬝ᵥ v)) :
    |v ⬝ᵥ (C w *ᵥ v) - (∑ u, v ⬝ᵥ (C u *ᵥ v))/(Fintype.card (J → Bool):ℝ)| ≤
      ε * (v ⬝ᵥ v) := by
  rw [← dc,H.split w,add_mulVec,dotProduct_add,add_sub_cancel_left,
    Matrix.sum_mulVec,dotProduct_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply le_trans (b := ∑ _n ∈ range b, margin b ε * (v ⬝ᵥ v))
  · apply sum_le_sum
    intro n hn
    have hx := h ⟨n,mem_range.mp hn⟩
    rw [press_eval,hv] at hx
    exact hx
  · rw [sum_const,nsmul_eq_mul,card_range,← mul_assoc]
    apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => mul_self_nonneg _)
    rw [margin,← mul_div_assoc,div_le_iff₀ (by positivity)]
    linarith

theorem simultaneous (heps : 0 < ε) (C : Fin 3 → (J → Bool) → Matrix I I ℝ)
    (hC : ∀ l, LocalMatrix (C l) Q b 32) (hq : ∀ j, (Q j).card ≤ a)
    (hp : ∀ i, ∑ t, (P i t)^2 ≤ 4/((2:ℝ)^s)^13)
    (hh : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (hm : 8*Fintype.card I ≤ 2^(2^(s+4))) (hb : 3*b ≤ 2^s)
    (hc : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ margin b ε ^ 2) :
    ∃ w, ∀ l, ∀ v : I → ℝ, P *ᵥ v = v →
      |v ⬝ᵥ (C l w *ᵥ v) - (∑ u, v ⬝ᵥ (C l u *ᵥ v))/(Fintype.card (J → Bool):ℝ)| ≤
        ε * (v ⬝ᵥ v) := by
  let M := fun i : Fin 3 × Fin b => press P (level (C i.1) (i.2.val+1))
  have hd := budget (J:=J) heps _ _ _ _ hm hb hc
  obtain ⟨w,hw,_⟩ := joint_choice M _ _ _ _ _ _
    (fun _ => by unfold margin; positivity) (fun _ => by norm_num)
    (fun i => press_symm P _ ((hC i.1).level_symm _))
    (fun i => (hC i.1).moment hq (by positivity) hp hh i.2.val _) hd
  exact ⟨w,fun l v hv => reconstruct heps (hC l) w v hv (fun n => hw (l,n) v)⟩

#print axioms cost
#print axioms simultaneous
end
end Accurate
end Erdos585.Common
