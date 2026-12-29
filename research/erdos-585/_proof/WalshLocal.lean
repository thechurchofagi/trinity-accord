/- Apache-2.0. Discrete Walsh inversion and vanishing outside a dependence set. -/
import RepairJoint

namespace Erdos585.Common
open Erdos585.Rademacher Finset Matrix
noncomputable section
variable {J I : Type*}

def charSign (s : Finset J) (w : J → Bool) : ℝ := ∏ j ∈ s, sgn w j

theorem char_abs (s : Finset J) (w : J → Bool) : |charSign s w| = 1 := by
  rw [charSign, Finset.abs_prod]
  exact prod_eq_one fun j _ => by unfold sgn; split <;> simp

variable [DecidableEq J]

theorem char_flip (s : Finset J) (w : J → Bool) (j : J) :
    charSign s (flipAt j w) = if j ∈ s then -charSign s w else charSign s w := by
  have he (i : J) (hi : i ≠ j) : sgn (flipAt j w) i = sgn w i := by
    change sgn (toggle j w) i = _
    simp [sgn,toggle,hi]
  unfold charSign
  by_cases hj : j ∈ s
  · rw [ite_eq_left hj, ← mul_prod_erase _ _ hj, ← mul_prod_erase s (sgn w) hj, sgn_flip, neg_mul]
    have h : ∏ i ∈ s.erase j, sgn (flipAt j w) i = ∏ i ∈ s.erase j, sgn w i :=
      prod_congr rfl fun _ hi => he _ (mem_erase.mp hi).1
    rw [h]
  · rw [ite_eq_right hj]
    exact prod_congr rfl fun _ hi => he _ (ne_of_mem_of_not_mem hi hj)

variable [Fintype J]

def walsh (C : (J → Bool) → Matrix I I ℝ) (s : Finset J) : Matrix I I ℝ :=
  (Fintype.card (J → Bool):ℝ)⁻¹ • ∑ w, charSign s w • C w

theorem walsh_zero (C : (J → Bool) → Matrix I I ℝ) (s : Finset J) (i z : I) {j : J}
    (hj : j ∈ s) (h : ∀ w, C (flipAt j w) i z = C w i z) : walsh C s i z = 0 := by
  simp only [walsh, Matrix.smul_apply, Matrix.sum_apply, smul_eq_mul]
  have hx := Equiv.sum_comp (flipAt j) (fun w => charSign s w * C w i z)
  simp only [char_flip,ite_eq_left hj,h,neg_mul,Finset.sum_neg_distrib] at hx
  rw [show ∑ w, charSign s w * C w i z = 0 by linarith only [hx],mul_zero]

theorem char_dot (w u : J → Bool) :
    (∑ s : Finset J, charSign s w * charSign s u) =
      if w = u then (Fintype.card (J → Bool):ℝ) else 0 := by
  simp only [charSign, ← Finset.prod_mul_distrib]
  rw [← Finset.powerset_univ, ← Finset.prod_one_add]
  by_cases hu : w = u
  · subst u
    simp only [ite_true, ← sq, sgn_sq, Finset.prod_const, card_univ, Fintype.card_fun,
      Fintype.card_bool, Nat.cast_pow, Nat.cast_ofNat, one_add_one_eq_two]
  · rw [ite_eq_right hu]
    obtain ⟨j,hj⟩ := Function.ne_iff.mp hu
    apply prod_eq_zero (mem_univ j)
    cases hw : w j <;> cases hv : u j <;> simp [sgn,hw,hv] at hj ⊢

theorem walsh_expand (C : (J → Bool) → Matrix I I ℝ) (w : J → Bool) :
    (∑ s : Finset J, charSign s w • walsh C s) = C w := by
  ext i z
  simp only [walsh, Matrix.smul_apply, Matrix.sum_apply, smul_eq_mul, mul_sum]
  rw [sum_comm]
  have he (u : J → Bool) :
      (∑ s : Finset J, charSign s w * ((Fintype.card (J → Bool):ℝ)⁻¹ *
        (charSign s u * C u i z))) =
      (if w = u then C u i z else 0) := by
    calc
      _ = (∑ s : Finset J, charSign s w * charSign s u) *
          (Fintype.card (J → Bool):ℝ)⁻¹ * C u i z := by
        rw [sum_mul, sum_mul]
        exact sum_congr rfl fun _ _ => by ring
      _ = _ := by
        rw [char_dot]
        split
        · rw [mul_inv_cancel₀ (by positivity),one_mul]
        · rw [zero_mul,zero_mul]
  simp only [he, sum_ite_eq, mem_univ, ite_true]

#print axioms char_abs
#print axioms char_flip
#print axioms walsh_zero
#print axioms char_dot
#print axioms walsh_expand
end
end Erdos585.Common
