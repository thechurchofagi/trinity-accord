/- Apache-2.0. Explicit uniform mixing on the connecting region.
   The time for two half walks plus their common vertex fits within T^4. -/
import GrowPoolKernel
namespace Erdos585.Link
open Finset SimpleGraph Common Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T : ℝ}

lemma pool_time (hc : 0 < C) (ht : 4 ≤ T) (hct : 320*C+4 ≤ T) :
    ((2*pairSteps C T+1:ℕ):ℝ) ≤ T^4 := by
  have ht' : 1 ≤ T := by linarith only [ht]
  have ht₀ : 0 < T := zero_lt_one.trans_le ht'
  have ht₁ : (pairSteps C T:ℝ) < 160*C*T^3+1 := Nat.ceil_lt_add_one (by positivity)
  push_cast
  linarith only [ht₁,mul_le_mul_of_nonneg_right hct (pow_nonneg ht₀.le 3),
    one_le_pow₀ ht' (n:=3)]

theorem pool_mixing {p : V → Prop} [DecidablePred p]
    (hb : ∀ x y, H.Adj x y → (p x ↔ ¬p y))
    (hd : 0 < d) (hg : ∀ x, d/8 ≤ (H.degree x:ℝ) ∧ (H.degree x:ℝ) ≤ d)
    (hp : Gap H p (C*T^2)) (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hc : 0 < C) (ht : 4 ≤ T) (hct : 320*C+4 ≤ T) (hlt : 1/C ≤ T) :
    ∃ (Q : Matrix V V ℝ) (k : ℕ), (∀ i j, 0 ≤ Q i j) ∧
      (∀ i, ∑ j, Q i j = 1) ∧ (∀ j, ∑ i, Q i j = 1) ∧
      (∀ i j, 0 < Q i j → i = j ∨ H.Adj i j) ∧ (((2*(k+1)+1:ℕ):ℝ) ≤ T^4) ∧
      ∀ i j, 1/(4*(Fintype.card V:ℝ)) ≤ (Q^(k+1)) i j ∧
        (Q^(k+1)) i j ≤ 4/(Fintype.card V:ℝ) := by
  obtain ⟨hpos,hsc,hex,_⟩ := pair_steps_size hc ht (by linarith only [hct,hc]) hlt
  have hstep : pairSteps C T - 1 + 1 = pairSteps C T := Nat.sub_add_cancel hpos
  have hq := poolStep_nonneg hd (fun i => (hg i).2)
  have hr := poolStep_rows H d
  have hs (j : V) : ∑ i, (1:ℝ)*poolStep H d i j = 1 := by
    simp only [one_mul,poolStep_symm H d _ j]
    exact hr j
  refine ⟨lazyQ (poolStep H d),pairSteps C T-1,lazyQ_nonneg hq,lazyQ_rows hr,?_,?_,?_,?_⟩
  · intro j
    simpa only [one_mul] using lazyQ_stationary (μ:=fun _=>1) hs j
  · intro i j hij
    by_contra! h
    simp only [lazyQ_apply,poolStep,Matrix.of_apply,ite_eq_right h.1,ite_eq_right h.2,
      zero_add,mul_zero,lt_self_iff_false] at hij
  · rw [hstep]
    exact pool_time hc ht hct
  · intro x y
    let _ : Nonempty V := ⟨x⟩
    rw [hstep]
    have ht' := (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (Nat.cast_nonneg _) hn 2)
      (by norm_num : (0:ℝ) ≤ 32)).trans hex
    apply lazy_mix (μ:=fun _=>1) hq hr (fun _ => by norm_num) hs hsc _ ht' le_rfl
    intro f
    simpa only [one_mul] using poolStep_poincare hb hd (fun i => (hg i).1) hp f

theorem induced_mixing {J : Finset V} {p : ↥J → Prop} [DecidablePred p]
    (hb : ∀ i j : ↥J, H.Adj i.val j.val → (p i ↔ ¬p j))
    (hd : 0 < d)
    (hg : ∀ i : ↥J, d/8 ≤ ((H.induce (↑J : Set V)).degree i:ℝ) ∧
      ((H.induce (↑J : Set V)).degree i:ℝ) ≤ d)
    (hp : Gap (H.induce (↑J : Set V)) p (C*T^2)) (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hc : 0 < C) (ht : 4 ≤ T) (hct : 320*C+4 ≤ T) (hlt : 1/C ≤ T) :
    ∃ (Q : Matrix ↥J ↥J ℝ) (k : ℕ), (∀ i j, 0 ≤ Q i j) ∧
      (∀ i, ∑ j, Q i j = 1) ∧ (∀ j, ∑ i, Q i j = 1) ∧
      (∀ i j, 0 < Q i j → i = j ∨ H.Adj i.val j.val) ∧ (((2*(k+1)+1:ℕ):ℝ) ≤ T^4) ∧
      ∀ i j, 1/(4*(Fintype.card ↥J:ℝ)) ≤ (Q^(k+1)) i j ∧
        (Q^(k+1)) i j ≤ 4/(Fintype.card ↥J:ℝ) :=
  pool_mixing (H:=H.induce (↑J : Set V)) hb hd hg hp
    ((Nat.cast_le.mpr (Fintype.card_le_of_injective (fun i : ↥J => i.val)
      Subtype.val_injective)).trans hn) hc ht hct hlt

#print axioms pool_time
#print axioms pool_mixing
#print axioms induced_mixing
end
end Erdos585.Link
