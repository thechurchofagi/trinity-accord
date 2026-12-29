/- Apache-2.0. Matrix bridges with fixed endpoints and exact two-time masses. -/
import TurnStage

namespace Erdos585.Weave
open Finset
noncomputable section

variable {I : Type} [Fintype I] [DecidableEq I] (P : Matrix I I ℝ)

private def bridgeMass (a b : I) {N : ℕ} (ω : Fin (N+1) → I) : ℝ :=
  if ω 0 = a ∧ ω (Fin.last N) = b then
    ∏ t : Fin N, P (ω t.castSucc) (ω t.succ)
  else 0

/-- Remove the first transition and retain an arbitrary event on the tail. -/
private lemma bridge_step (a b : I) (N : ℕ) (q : (Fin (N+1) → I) → Prop)
    [DecidablePred q] :
    (∑ ω : Fin (N+2) → I, if q (fun t => ω t.succ) then bridgeMass P a b ω else 0) =
      ∑ x, P a x * ∑ ω, if q ω then bridgeMass P x b ω else 0 := by
  rw [← Equiv.sum_comp (Fin.consEquiv (fun _ : Fin (N+2) => I)),Fintype.sum_prod_type,
    sum_eq_single_of_mem a (mem_univ _)]
  · simp_rw [mul_sum]
    rw [sum_comm]
    apply sum_congr rfl
    intro ω _
    rw [sum_eq_single_of_mem (ω 0) (mem_univ _)]
    · simp only [Fin.consEquiv_apply,bridgeMass,Fin.cons_zero,← Fin.succ_last,
        Fin.prod_univ_succ,Fin.castSucc_zero,Fin.castSucc_succ,Fin.cons_succ,
        true_and,mul_ite,mul_zero]
    · intro x _ hx
      simp [bridgeMass,Ne.symm hx]
  · intro x _ hx
    simp [bridgeMass,hx]

private lemma bridge_total (a b : I) (N : ℕ) :
    (∑ ω : Fin (N+1) → I, bridgeMass P a b ω) = (P^N) a b := by
  induction N generalizing a with
  | zero =>
    rw [sum_eq_single_of_mem (fun _ => a) (mem_univ _)]
    · simp [bridgeMass,Matrix.one_apply]
    · intro ω _ hω
      have hx : ω 0 ≠ a := fun he => hω (funext fun t =>
        (congrArg ω (show t = 0 by omega)).trans he)
      simp [bridgeMass,hx]
  | succ N ih =>
    rw [pow_succ',Matrix.mul_apply]
    simpa only [ite_true,ih] using bridge_step P a b N (fun _ => True)

/-- Fixing the initial value supplies precisely the identity matrix factor. -/
private lemma bridge_first (a b i : I) (N : ℕ) (q : (Fin (N+1) → I) → Prop)
    [DecidablePred q] :
    (∑ ω, if ω 0 = i ∧ q ω then bridgeMass P a b ω else 0) =
      (P^0) a i * ∑ ω, if q ω then bridgeMass P i b ω else 0 := by
  rw [mul_sum]
  apply sum_congr rfl
  intro ω _
  by_cases hw : ω 0 = i
  · by_cases hi : a = i
    · subst a
      simp [hw]
    · simp [bridgeMass,hw,Ne.symm hi,hi]
  · simp [bridgeMass,hw]

private lemma time_induction (p : ∀ N : ℕ, Fin (N+1) → Prop)
    (base : ∀ N, p N 0)
    (step : ∀ (N : ℕ) (s : Fin (N+1)), p N s → p (N+1) s.succ) :
    ∀ N s, p N s := by
  intro N
  induction N with
  | zero =>
    intro s
    rw [show s = 0 by omega]
    exact base 0
  | succ N ih => exact Fin.cases (base _) (fun s => step N s (ih s))

private lemma bridge_one (b i : I) (N : ℕ) (s : Fin (N+1)) (a : I) :
    (∑ ω : Fin (N+1) → I, if ω s = i then bridgeMass P a b ω else 0) =
      (P^s.val) a i * (P^(N-s.val)) i b := by
  induction N, s using time_induction generalizing a with
  | base N =>
    simpa only [and_true,ite_true,bridge_total,Fin.val_zero,Nat.sub_zero] using
      bridge_first P a b i N (fun _ => True)
  | step N s ih =>
    rw [bridge_step P a b N (fun ω => ω s = i)]
    simp only [ih,Fin.val_succ,Nat.succ_sub_succ_eq_sub,pow_succ',Matrix.mul_apply,
      sum_mul,mul_assoc]

private lemma bridge_two (b i j : I) (N : ℕ) (s : Fin (N+1)) (a : I)
    (t : Fin (N+1)) (hst : s ≤ t) :
    (∑ ω : Fin (N+1) → I, if ω s = i ∧ ω t = j then bridgeMass P a b ω else 0) =
      (P^s.val) a i * (P^(t.val-s.val)) i j * (P^(N-t.val)) j b := by
  induction N, s using time_induction generalizing a with
  | base N =>
    rw [bridge_first P a b i N (fun ω => ω t = j),bridge_one]
    simp only [Fin.val_zero,Nat.sub_zero,mul_assoc]
  | step N s ih =>
    cases t using Fin.cases with
    | zero => exact absurd hst (not_le.mpr (Fin.succ_pos _))
    | succ t =>
      rw [bridge_step P a b N (fun ω => ω s = i ∧ ω t = j)]
      simp only [fun x => ih x t (Fin.succ_le_succ_iff.mp hst),Fin.val_succ,
        Nat.succ_sub_succ_eq_sub,pow_succ',Matrix.mul_apply,sum_mul,mul_assoc]

/-- Normalize the product of the transition weights over all tracks from
    a to b. The joint mass at any two ordered times factors into three
    matrix powers, including when the observation times coincide. -/
theorem bridge_law (hn : ∀ i j, 0 ≤ P i j) (a b : I) (N : ℕ) (h : 0 < (P^N) a b) :
    ∃ μ : (Fin (N+1) → I) → ℝ,
      (∀ ω, 0 ≤ μ ω) ∧ (∑ ω, μ ω) = 1 ∧
      (∀ ω, 0 < μ ω → ω 0 = a ∧ ω (Fin.last N) = b ∧
        ∀ t : Fin N, 0 < P (ω t.castSucc) (ω t.succ)) ∧
      ∀ s t : Fin (N+1), s ≤ t → ∀ i j,
        (∑ ω, if ω s = i ∧ ω t = j then μ ω else 0) =
          (P^s.val) a i * (P^(t.val-s.val)) i j * (P^(N-t.val)) j b / (P^N) a b := by
  refine ⟨fun ω => bridgeMass P a b ω / (P^N) a b,?_,?_,?_,?_⟩
  · intro ω
    apply div_nonneg _ h.le
    unfold bridgeMass
    split
    · exact prod_nonneg fun _ _ => hn _ _
    · exact le_rfl
  · rw [← sum_div,bridge_total,div_self h.ne']
  · intro ω hω
    have hm := (div_pos_iff_of_pos_right h).mp hω
    unfold bridgeMass at hm
    split at hm
    · next hab =>
      exact ⟨hab.1,hab.2,fun t => lt_of_le_of_ne (hn _ _)
        (Ne.symm (prod_ne_zero_iff.mp hm.ne' t (mem_univ _)))⟩
    · exact absurd hm (lt_irrefl _)
  · intro s t hst i j
    rw [← bridge_two P b i j N s a t hst,sum_div]
    simp only [ite_div,zero_div]

#print axioms bridge_law
end
end Erdos585.Weave
