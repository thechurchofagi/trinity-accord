/- Apache-2.0. Joint Walsh bounds for two edge spaces of different dimensions.
Based on WalshBudget, WalshChoice and JointChoice. -/
import OrderWeave
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix
noncomputable section
variable {I J : Type} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]
    {a b s : ℕ} {P : Matrix I I ℝ} {Q : J → Finset I} {ρ : ℝ}
def price (δ : ℝ) (b : ℕ) := δ / ((b:ℝ)+1)
private lemma moment_rate (p : ℕ) (a b : ℝ) (ha : 0 ≤ a) (hb : 0 < b)
    (h : 8 * (p:ℝ) * a ≤ b^2) :
    ((2*(p:ℝ))*a)^p / b^(2*p) ≤ (1/4:ℝ)^p := by
  rw [div_le_iff₀ (pow_pos hb _),pow_mul,← mul_pow]
  exact pow_le_pow_left₀ (by positivity) (by linarith only [h]) _

theorem cost (δ : ℝ) (hδ : 0 < δ) (a b : ℕ) :
    ∃ ℓ:ℕ, ∀ s:ℕ, ℓ ≤ 2^s → 3*b ≤ 2^s ∧
      8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ price δ b ^ 2 := by
  let K := 8*16*(a:ℝ)*b*((2:ℝ)^b*32)^2*4
  have he : 0 < price δ b := by unfold price; positivity
  refine ⟨max (3*b) ⌈K / (price δ b)^2⌉₊, ?_⟩
  intro s hs
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hs
  refine ⟨h₁,?_⟩
  have hh : K / (price δ b)^2 ≤ (2:ℝ)^s := (Nat.le_ceil _).trans (by exact_mod_cast h₂)
  have hp : 1 ≤ (2:ℝ)^s := one_le_pow₀ (by norm_num)
  have h₃ : K ≤ ((2:ℝ)^s)^12*(price δ b)^2 :=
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

omit [DecidableEq I] in
private lemma dc (C : (J → Bool) → Matrix I I ℝ) (v : I → ℝ) :
    v ⬝ᵥ (walsh C ∅ *ᵥ v) = (∑ w, v ⬝ᵥ (C w *ᵥ v))/(Fintype.card (J → Bool):ℝ) := by
  simp [walsh, charSign, Matrix.smul_mulVec, Matrix.sum_mulVec, dotProduct_smul,
    dotProduct_sum,div_eq_mul_inv,mul_comm]

private lemma reconstruct (δ : ℝ) (hδ : 0 < δ) {C : (J → Bool) → Matrix I I ℝ}
    (H : LocalMatrix C Q b 32) (w : J → Bool) (v : I → ℝ)
    (hv : P *ᵥ v = v)
    (h : ∀ n : Fin b, |v ⬝ᵥ (press P (level C (n.val+1)) w *ᵥ v)| ≤
      price δ b * (v ⬝ᵥ v)) :
    |v ⬝ᵥ (C w *ᵥ v) - (∑ u, v ⬝ᵥ (C u *ᵥ v))/(Fintype.card (J → Bool):ℝ)| ≤
      δ * (v ⬝ᵥ v) := by
  rw [← dc,H.split w,add_mulVec,dotProduct_add,add_sub_cancel_left,
    Matrix.sum_mulVec,dotProduct_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply le_trans (b := ∑ _n ∈ range b, price δ b * (v ⬝ᵥ v))
  · apply sum_le_sum
    intro n hn
    have hx := h ⟨n,mem_range.mp hn⟩
    rw [press_eval,hv] at hx
    exact hx
  · rw [sum_const,nsmul_eq_mul,card_range,← mul_assoc]
    apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => mul_self_nonneg _)
    rw [price,← mul_div_assoc,div_le_iff₀ (by positivity)]
    linarith


def Tests (P : Matrix I I ℝ) (C : Fin 3 → (J → Bool) → Matrix I I ℝ)
    (δ : ℝ) (w : J → Bool) :=
  ∀ l, ∀ v : I → ℝ, P *ᵥ v = v →
    |v ⬝ᵥ (C l w *ᵥ v) - (∑ u, v ⬝ᵥ (C l u *ᵥ v))/(Fintype.card (J → Bool):ℝ)| ≤
      δ * (v ⬝ᵥ v)

def Cheap (R : (J → Bool) → Prop) :=
  ∃ z : (J → Bool) → ℝ, (∀ w, 0 ≤ z w) ∧ (∑ w, z w) ≤ (Fintype.card (J → Bool):ℝ) / 8 ∧
    ∀ w, z w < 1 → R w

theorem joint {R S : (J → Bool) → Prop} (hR : Cheap R) (hS : Cheap S) :
    ∃ w, R w ∧ S w := by
  obtain ⟨z,hz,ha,h⟩ := hR
  obtain ⟨y,hy,hb,k⟩ := hS
  by_contra! hn
  have ht : (∑ _w : J → Bool, (1:ℝ)) ≤ ∑ w, (z w + y w) := by
    apply sum_le_sum
    intro w _
    by_contra! hh
    exact hn w (h w (by linarith only [hh,hy w])) (k w (by linarith only [hh,hz w]))
  rw [sum_const,card_univ,nsmul_eq_mul,sum_add_distrib] at ht
  linarith only [ha,hb,ht,show (0:ℝ) < Fintype.card (J → Bool) by positivity]

theorem cheap (δ : ℝ) (hδ : 0 < δ) (C : Fin 3 → (J → Bool) → Matrix I I ℝ)
    (hC : ∀ l, LocalMatrix (C l) Q b 32) (hq : ∀ j, (Q j).card ≤ a)
    (hp : ∀ i, ∑ t, (P i t)^2 ≤ 4/((2:ℝ)^s)^13)
    (hh : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (hm : 8*Fintype.card I ≤ 2^(2^(s+4))) (hb : 3*b ≤ 2^s)
    (hc : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ price δ b ^ 2) :

    Cheap (Tests P C δ) := by
  let M := fun i : Fin 3 × Fin b => press P (level (C i.1) (i.2.val+1))
  let p : ℕ := 2^(s+4)
  let c := spreadCost a b (4/((2:ℝ)^s)^13)
  let r := price δ b
  have hr : 0 < r := by unfold r price; positivity
  let z := fun (i : Fin 3 × Fin b) (w : J → Bool) => Matrix.trace ((M i w)^(2*p)) / r^(2*p)
  have hsym (i : Fin 3 × Fin b) w : (M i w)ᵀ = M i w :=
    press_symm P _ ((hC i.1).level_symm _) w
  have hz (i w) : 0 ≤ z i w :=
    div_nonneg (trace_even_nonneg (M i w) (hsym i w) p) (by positivity)
  refine ⟨fun w => ∑ i, z i w,fun w => sum_nonneg fun i _ => hz i w,?_,?_⟩
  · let N := (Fintype.card (J → Bool):ℝ)
    have hi (i : Fin 3 × Fin b) : ∑ w, z i w ≤ N * ((2*p:ℝ)*c)^p / r^(2*p) * Fintype.card I := by
      unfold z
      rw [← sum_div,div_mul_eq_mul_div]
      exact div_le_div_of_nonneg_right (((hC i.1).moment (P:=P) hq (by positivity) hp hh i.2.val p).trans_eq
        (mul_right_comm ..)) (by positivity)
    have hrate := moment_rate p c r (by unfold c spreadCost; positivity) hr hc
    have hsp : s ≤ p := le_trans (Nat.le_add_right s 4) (Nat.lt_two_pow_self).le
    have h₁ : (3:ℝ)*b ≤ (2:ℝ)^p := by
      exact_mod_cast (hb.trans (pow_le_pow_right₀ (by decide : 1 ≤ (2:ℕ)) hsp))
    have h₂ : 8*(Fintype.card I:ℝ) ≤ (2:ℝ)^p := by exact_mod_cast hm
    rw [sum_comm]
    refine (sum_le_sum fun i _ => hi i).trans ?_
    rw [sum_const,card_univ,Fintype.card_prod,Fintype.card_fin,Fintype.card_fin,nsmul_eq_mul,
      Nat.cast_mul,Nat.cast_ofNat]
    have hbound : (3:ℝ) * b * Fintype.card I ≤ (2:ℝ)^p * ((2:ℝ)^p / 8) :=
      mul_le_mul h₁ (by linarith only [h₂]) (by positivity) (by positivity)
    have ht := mul_le_mul hbound hrate (by unfold c spreadCost; positivity) (by positivity)
    rw [show (2:ℝ)^p * ((2:ℝ)^p / 8) * (1/4:ℝ)^p =
      ((2:ℝ)^p * (2:ℝ)^p * (1/4:ℝ)^p)/8 by ring, ← mul_pow, ← mul_pow] at ht
    norm_num at ht
    exact le_trans (le_of_eq (by ring)) (show N * _ ≤ (Fintype.card (J → Bool):ℝ)/8 from
       (mul_le_mul_of_nonneg_left ht (show 0 ≤ N by unfold N; positivity)).trans_eq (by unfold N;ring))
  · intro w hw l v hv
    apply reconstruct δ hδ (hC l) w v hv
    intro n
    have hh' := (single_le_sum (s:=univ) (fun i _ => hz i w) (mem_univ (l,n))).trans_lt hw
    exact of_trace (M (l,n) w) (hsym _ _) (s+4) hr.le ((div_lt_one (by positivity : 0 < r^(2*p))).mp hh').le v
#print axioms cheap
end
end Erdos585.Pick
