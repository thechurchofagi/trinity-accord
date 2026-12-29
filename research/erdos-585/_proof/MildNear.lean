/- Apache-2.0. Near regularization in the bounded-degree regime. -/
import MildEdges
import MildThin
namespace Erdos585.Dense
open SimpleGraph Finset
variable {V : Type} [DecidableEq V] {G : SimpleGraph V} {s b q : ℕ}

omit [DecidableEq V] in
theorem Nearly.lift {W : Type} {J : SimpleGraph W}
    (hne : Nearly J q) (hj : J ⊑ G) : Nearly G q := by
  obtain ⟨U,hf,he,hn,K,hk,r,hsub,hd⟩ := hne
  exact ⟨U,hf,he,hn,K,hk,r,hsub.trans hj,hd⟩

/-- It suffices to control a fifth power of the logarithm of the
    row cap and a second power of the prescribed degree. -/
theorem mild_near_small (hl : Low G s (2^b)) (hq : 0 < q)
    (hs : 2^44*(b+1)^5*q^2 ≤ s) : Nearly G q := by
  have hb : 0 < b+1 := by omega
  have hlb : 1 ≤ (b+1)^5*q^2 := Nat.mul_pos (Nat.pow_pos hb) (Nat.pow_pos hq)
  have hs' : 2 ≤ s := by
    have hw := (Nat.mul_le_mul_left (2^44) hlb)
    rw [mul_one,← mul_assoc] at hw
    omega
  obtain ⟨W,_,_,_,J,_,r,hj,hr,hd,he⟩ := Mild.balanced hl hs'
  apply Nearly.lift _ hj
  apply near_of_edges_avg r hr hq hd
  · let z := 16*(b+1)
    have hpow : 2^4*z^5 ≤ s := by
      unfold z
      rw [Nat.mul_pow,← mul_assoc]
      exact (Nat.mul_le_mul_right _ (by norm_num : 2^4*16^5 ≤ (2:ℕ)^44)).trans
        ((Nat.le_mul_of_pos_right _ (Nat.pow_pos hq)).trans hs)
    apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n:=5) (show 0 < z by unfold z;positivity))
    calc
      z^5 * ((2*s)^4 * Fintype.card W ^5) =
          (2^4*z^5) * (s^4 * Fintype.card W ^5) := by ring
      _ ≤ s * (s^4 * Fintype.card W ^5) := Nat.mul_le_mul_right _ hpow
      _ = (s * Fintype.card W)^5 := by rw [mul_pow,← mul_assoc,← pow_succ']
      _ ≤ (z * J.edgeFinset.card)^5 := Nat.pow_le_pow_left he _
      _ ≤ z^5 * (J.edgeFinset.card*2)^5 := by
        rw [mul_pow z]
        exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (by omega) _)
  · have hlt : 16*(b+1)*(2*16^2*(1024*q))^2 < s := by
      calc
        _ = 2^42 * (b+1)*q^2 := by ring
        _ < 2^44 * (b+1)*q^2 := Nat.mul_lt_mul_of_pos_right
          (Nat.mul_lt_mul_of_pos_right (by norm_num) hb) (Nat.pow_pos hq)
        _ ≤ 2^44 * (b+1)^5*q^2 := Nat.mul_le_mul_right _
          (Nat.mul_le_mul_left _ (Nat.le_self_pow (by decide) _))
        _ ≤ s := hs
    apply Nat.lt_of_mul_lt_mul_left
    rw [← mul_assoc (16*(b+1))]
    exact (Nat.mul_lt_mul_of_pos_right hlt (Fintype.card_pos (α:=W))).trans_le
      (he.trans (Nat.mul_le_mul_left _ (by omega)))

theorem mild_near (hl : Low G s (2^b)) (hq : 0 < q)
    (hs : 2^100*(b+1)^12*q^10 ≤ s) : Nearly G q :=
  mild_near_small hl hq ((Nat.mul_le_mul (Nat.mul_le_mul
    (Nat.pow_le_pow_right (by decide : 0 < 2) (by decide : 44 ≤ 100))
    (Nat.pow_le_pow_right (by omega : 0 < b+1) (by decide : 5 ≤ 12)))
    (Nat.pow_le_pow_right hq (by decide : 2 ≤ 10))).trans hs)

#print axioms mild_near_small
#print axioms mild_near
end Erdos585.Dense
