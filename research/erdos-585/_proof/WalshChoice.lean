/- Apache-2.0. One word simultaneously approximates the expectations
of three arbitrary local quadratic forms on a delocalized subspace. -/
import WalshLevel
import WalshBudget

namespace Erdos585.Common
open Erdos585.Rademacher Erdos585.Bands Finset Matrix
noncomputable section
variable {I J : Type*} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]
    {a b s : ℕ} {P : Matrix I I ℝ} {Q : J → Finset I} {ρ : ℝ}

theorem LocalMatrix.moment {C : (J → Bool) → Matrix I I ℝ}
    (H : LocalMatrix C Q b 32) (hq : ∀ j, (Q j).card ≤ a)
    (hρ : 0 ≤ ρ) (hp : ∀ i, ∑ t, (P i t)^2 ≤ ρ)
    (hh : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) (n p : ℕ) :
    (∑ w, Matrix.trace ((press P (level C (n+1)) w)^(2*p))) ≤
      (Fintype.card (J → Bool) : ℝ) * Fintype.card I * ((2*p:ℝ)*spreadCost a b ρ)^p := by
  have hl := press_local P (level C (n+1)) ρ ((2:ℝ)^b*32) hρ hp hh Q a b hq H.overlap
    (H.level_fixed (n+1)) (H.level_col (n+1))
  apply flip_moment _ (press_symm P _ (H.level_symm _)) ((↑(n+1:ℕ)):ℝ) _
    (by push_cast; linarith) (by unfold spreadCost; positivity) _ _ p
  · intro w
    have he (j : J) : delta (press P (level C (n+1))) w j =
        Pᵀ * delta (level C (n+1)) w j * P := by
      simp only [delta,press, Matrix.mul_smul,Matrix.smul_mul,Matrix.mul_sub,Matrix.sub_mul]
    simp_rw [he]
    rw [← Matrix.sum_mul,← Matrix.mul_sum,H.level_delta,Matrix.mul_smul,Matrix.smul_mul]
    rfl
  · intro w v
    obtain ⟨S,U,W,m,k,t,ht,hρ',hu,ha,hn,hw,hw',hv⟩ := hl
    apply (local_change _ _ S m k t ht (hu w) ha hn W hw hw' (hv w) v).trans
    exact mul_le_mul_of_nonneg_right hρ' (sum_nonneg fun _ _ => mul_self_nonneg _)

omit [DecidableEq I] in
private lemma dc (C : (J → Bool) → Matrix I I ℝ) (v : I → ℝ) :
    v ⬝ᵥ (walsh C ∅ *ᵥ v) = (∑ w, v ⬝ᵥ (C w *ᵥ v))/(Fintype.card (J → Bool):ℝ) := by
  simp [walsh, charSign, Matrix.smul_mulVec, Matrix.sum_mulVec, dotProduct_smul,
    dotProduct_sum,div_eq_mul_inv,mul_comm]

private lemma reconstruct {C : (J → Bool) → Matrix I I ℝ}
    (H : LocalMatrix C Q b 32) (w : J → Bool) (v : I → ℝ)
    (hv : P *ᵥ v = v)
    (h : ∀ n : Fin b, |v ⬝ᵥ (press P (level C (n.val+1)) w *ᵥ v)| ≤
      allowance b * (v ⬝ᵥ v)) :
    |v ⬝ᵥ (C w *ᵥ v) - (∑ u, v ⬝ᵥ (C u *ᵥ v))/(Fintype.card (J → Bool):ℝ)| ≤
      1/8192 * (v ⬝ᵥ v) := by
  rw [← dc,H.split w,add_mulVec,dotProduct_add,add_sub_cancel_left,
    Matrix.sum_mulVec,dotProduct_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply le_trans (b := ∑ _n ∈ range b, allowance b * (v ⬝ᵥ v))
  · apply sum_le_sum
    intro n hn
    have hx := h ⟨n,mem_range.mp hn⟩
    rw [press_eval,hv] at hx
    exact hx
  · rw [sum_const,nsmul_eq_mul,card_range,← mul_assoc]
    apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => mul_self_nonneg _)
    rw [allowance,← mul_div_assoc,div_le_iff₀ (by positivity)]
    linarith

theorem simultaneous (C : Fin 3 → (J → Bool) → Matrix I I ℝ)
    (hC : ∀ l, LocalMatrix (C l) Q b 32) (hq : ∀ j, (Q j).card ≤ a)
    (hp : ∀ i, ∑ t, (P i t)^2 ≤ 4/((2:ℝ)^s)^13)
    (hh : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (hm : 8*Fintype.card I ≤ 2^(2^(s+4))) (hb : 3*b ≤ 2^s)
    (hc : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost a b (4/((2:ℝ)^s)^13) ≤ allowance b ^ 2) :
    ∃ w, ∀ l, ∀ v : I → ℝ, P *ᵥ v = v →
      |v ⬝ᵥ (C l w *ᵥ v) - (∑ u, v ⬝ᵥ (C l u *ᵥ v))/(Fintype.card (J → Bool):ℝ)| ≤
        1/8192 * (v ⬝ᵥ v) := by
  let M := fun i : Fin 3 × Fin b => press P (level (C i.1) (i.2.val+1))
  have hd := walsh_budget (J:=J) _ _ _ _ hm hb hc
  obtain ⟨w,hw,_⟩ := joint_choice M _ _ _ _ _ _
    (fun _ => by unfold allowance; positivity) (fun _ => by norm_num)
    (fun i => press_symm P _ ((hC i.1).level_symm _))
    (fun i => (hC i.1).moment hq (by positivity) hp hh i.2.val _) hd
  exact ⟨w,fun l v hv => reconstruct (hC l) w v hv (fun n => hw (l,n) v)⟩

#print axioms LocalMatrix.moment
#print axioms simultaneous
end
end Erdos585.Common
