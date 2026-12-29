/- Apache-2.0. The degree measure is stationary for the ordinary
   walk. Consequently a sparse set contains few pairs of terminals. -/
import Lemma72

namespace Erdos585.Wiring
open Bands Finset SimpleGraph
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]

lemma degree_stationary (hd : ∀ v, 0 < H.degree v) (n : ℕ) (v : V) :
    (∑ i, (H.degree i:ℝ)*(W H ^ n) i v) = (H.degree v:ℝ) := by
  have hstep (w : V) : (∑ i, (H.degree i:ℝ)*W H i w) = (H.degree w:ℝ) := by
    have h : univ.filter (fun i => H.Adj i w) = H.neighborFinset w := by
      ext i
      simp [H.adj_comm w]
    calc
      _ = ∑ i, if H.Adj i w then (1:ℝ) else 0 := by
        apply sum_congr rfl
        intro i _
        have hi : 0 < (H.degree i:ℝ) := Nat.cast_pos.mpr (hd i)
        simp only [W,Matrix.of_apply,mul_ite,mul_zero,mul_one_div_cancel hi.ne']
      _ = _ := by rw [← sum_filter,h,sum_const,nsmul_eq_mul,mul_one,card_neighborFinset_eq_degree]
  induction n generalizing v with
  | zero => simp [Matrix.one_apply]
  | succ n ih =>
    simp only [pow_succ,Matrix.mul_apply,mul_sum,← mul_assoc]
    rw [sum_comm]
    simp_rw [← sum_mul,ih]
    exact hstep v

theorem scarce_ends {S : Finset V} {d K : ℝ} {n s : ℕ}
    (hd : 0 < d) (hk : 1 ≤ K) (hdeg : ∀ v, d/2 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 2*d)
    (hS : ∀ i, Link.load ((W H ^ n) i) S ≤ 1/K^7) (hs : #S = 2*(s+1)) :
    (s:ℝ)*K^7 ≤ 2*(Fintype.card V:ℝ) := by
  have hp (v : V) : 0 < H.degree v :=
    Nat.cast_pos (α:=ℝ) |>.mp ((div_pos hd (by norm_num : (0:ℝ) < 2)).trans_le (hdeg v).1)
  have hk' : 0 < K := zero_lt_one.trans_le hk
  have h : (s:ℝ)*d ≤ 2*(Fintype.card V:ℝ)*d/K^7 := by
    calc
      _ ≤ ∑ _v ∈ S, d/2 := by
        rw [sum_const,nsmul_eq_mul,hs]
        push_cast
        linarith only [hd]
      _ ≤ ∑ v ∈ S, (H.degree v:ℝ) := sum_le_sum fun v _ => (hdeg v).1
      _ = ∑ i, (H.degree i:ℝ)*Link.load ((W H ^ n) i) S := by
        simp only [Link.load,mul_sum]
        rw [sum_comm (s:=univ)]
        simp_rw [degree_stationary hp]
      _ ≤ ∑ _i : V, 2*d*(1/K^7) := by
        apply sum_le_sum
        intro i _
        exact (mul_le_mul_of_nonneg_left (hS i) (Nat.cast_nonneg _)).trans
          (mul_le_mul_of_nonneg_right (hdeg i).2 (by positivity))
      _ = _ := by rw [sum_const,nsmul_eq_mul,card_univ]; ring
  apply le_of_mul_le_mul_right _ hd
  rw [mul_right_comm]
  exact (le_div_iff₀ (by positivity : 0 < K^7)).mp h

#print axioms degree_stationary
#print axioms scarce_ends
end Erdos585.Wiring
