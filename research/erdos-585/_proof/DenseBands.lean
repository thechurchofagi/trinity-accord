/- Apache-2.0. A discrete choice of the degree bands in Wang and Yu, §3.
   Increase the exponent by its quotient by 3h. Each group of 3h steps
   doubles a certified lower bound for the exponent. -/
import DenseStart
import Mathlib.Data.Nat.Log

open Finset SimpleGraph
namespace Erdos585.Dense

/-- The number of groups of bands, using base-two ceiling logarithms. -/
def groups (n : ℕ) := Nat.clog 2 (Nat.clog 2 n) + 1

def exponent (h b : ℕ) : ℕ → ℕ
  | 0 => 9 * h * b
  | i + 1 => exponent h b i + exponent h b i / (3 * h)

variable {h b n p s : ℕ}

lemma exponent_mono (h b : ℕ) : Monotone (exponent h b) := by
  apply monotone_nat_of_le_succ
  intro i
  rw [exponent]
  exact Nat.le_add_right _ _

lemma double_exponent (hh : 0 < h) (b t : ℕ) :
    9 * h * b * 2 ^ t ≤ exponent h b (3 * h * t) := by
  induction t with
  | zero => simp [exponent]
  | succ t ih =>
    let a := 3 * b * 2 ^ t
    have ha : 9 * h * b * 2 ^ t = 3 * h * a := by
      unfold a
      rw [show 9 = 3 * 3 by rfl]
      ac_rfl
    rw [ha] at ih
    have step (k : ℕ) :
        3 * h * a + k * a ≤ exponent h b (3 * h * t + k) := by
      induction k with
      | zero => simpa using ih
      | succ k hk =>
        have hd : a ≤ exponent h b (3 * h * t + k) / (3 * h) := by
          apply (Nat.le_div_iff_mul_le (by omega : 0 < 3 * h)).mpr
          rw [Nat.mul_comm a]
          exact (Nat.le_add_right _ _).trans hk
        rw [Nat.succ_mul k a, ← Nat.add_assoc, Nat.add_succ, exponent]
        exact Nat.add_le_add hk hd
    rw [Nat.mul_succ, Nat.pow_succ, ← Nat.mul_assoc, ha, Nat.mul_two]
    exact step (3 * h)

lemma exponent_lower (h b i : ℕ) : 9 * h * b ≤ exponent h b i :=
  (exponent_mono h b) (Nat.zero_le i)

theorem band_cover (hh : 0 < h) (hb : 0 < b) (n : ℕ) :
    ∀ d : ℕ, 2 ^ (9 * h * b) < d → d ≤ n →
      ∃ i : Fin (3 * h * groups n),
        2 ^ exponent h b i.val ≤ d ∧ d ≤ 2 ^ exponent h b (i.val + 1) := by
  have hn : n ≤ 2 ^ exponent h b (3 * h * groups n) := by
    have ht : Nat.clog 2 n ≤ 2 ^ groups n :=
      (Nat.le_pow_clog (by decide : 1 < 2) _).trans
        (Nat.pow_le_pow_right (by decide) (Nat.le_succ _))
    have hm : 0 < 9 * h * b := Nat.mul_pos (by omega) hb
    exact (Nat.le_pow_clog (by decide : 1 < 2) n).trans
      (Nat.pow_le_pow_right (by decide) (ht.trans
        ((Nat.le_mul_of_pos_left _ hm).trans (double_exponent hh b _))))
  intro d hd hdn
  have hx : ∃ i, d ≤ 2 ^ exponent h b i := ⟨_,hdn.trans hn⟩
  have hmin := Nat.find_spec hx
  have hmax := Nat.find_min' hx (m := 3 * h * groups n) (hdn.trans hn)
  have hne : Nat.find hx ≠ 0 := by
    intro h
    rw [h,exponent] at hmin
    omega
  obtain ⟨i,hi⟩ := Nat.exists_eq_succ_of_ne_zero hne
  have hp := Nat.find_min hx (m := i) (by omega)
  rw [hi] at hmin
  exact ⟨⟨i,by omega⟩,(lt_of_not_ge hp).le,hmin⟩

/-- Power comparison for a single band.  The term 2^b absorbs all losses
    in the pigeonhole step and the truncation from s to h neighbours. -/
lemma band_power (hh : 0 < h) (hc : 4 * p * s ≤ h * 2 ^ b) (i : ℕ) :
    (4 * p * s) ^ (2*h+1) * (2 ^ exponent h b (i+1)) ^ (2*h) ≤
      (h * 2 ^ exponent h b i) ^ (2*h+1) := by
  let z := exponent h b i
  have hz : 9 * h * b ≤ z := exponent_lower _ _ _
  have hq : 3 * h * (z / (3*h)) ≤ z := by
    rw [Nat.mul_comm]
    exact Nat.div_mul_le_self _ _
  have he : b * (2*h+1) + (z + z / (3*h)) * (2*h) ≤ z * (2*h+1) := by
    have hb : b ≤ h * b := Nat.le_mul_of_pos_left _ hh
    rw [Nat.mul_assoc 9] at hz
    rw [Nat.mul_assoc 3] at hq
    rw [Nat.mul_comm b, Nat.mul_comm (z + _), Nat.mul_comm z (2*h+1),
      Nat.add_mul, Nat.add_mul, Nat.mul_add (2*h), Nat.one_mul, Nat.one_mul,
      Nat.mul_assoc 2 h b, Nat.mul_assoc 2 h (z / _)]
    omega
  rw [exponent]
  refine (Nat.mul_le_mul_right _ (Nat.pow_le_pow_left hc _)).trans ?_
  rw [Nat.mul_pow, Nat.mul_pow h (2 ^ exponent h b i), Nat.mul_assoc,
    ← Nat.pow_mul, ← Nat.pow_mul, ← Nat.pow_mul, ← Nat.pow_add]
  exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by decide) he)

def width (h n : ℕ) := 12 * h ^ 2 * groups n

def level (h n : ℕ) := (1 + 144 * h ^ 3) * groups n ^ 6

def cutoff (h n : ℕ) := 2 ^ (9 * h * level h n)

lemma groups_pos (n : ℕ) : 0 < groups n := Nat.succ_pos _

lemma width_eq (h n : ℕ) : width h n = 4 * (3 * h * groups n) * h := by
  rw [width, Nat.pow_two, show 12 = 4 * 3 by rfl]
  ac_rfl

lemma budget_le_level (h n : ℕ) :
    4 * (3 * h * groups n) * width h n ≤ level h n := by
  calc
    _ = 144 * h ^ 3 * groups n ^ 2 := by
      rw [width, Nat.pow_succ h 2, Nat.pow_two (groups n), show 144 = 4 * 3 * 12 by rfl]
      ac_rfl
    _ ≤ _ := Nat.mul_le_mul (Nat.le_add_left _ _)
      (Nat.pow_le_pow_right (groups_pos n) (by decide : 2 ≤ 6))

lemma level_lower (h n : ℕ) : groups n ^ 6 ≤ level h n :=
  Nat.le_mul_of_pos_left _ (by omega : 0 < 1 + 144 * h ^ 3)

lemma width_le_cutoff (hh : 0 < h) (n : ℕ) : width h n ≤ cutoff h n := by
  have hp : 0 < 4 * (3 * h * groups n) :=
    Nat.mul_pos (by decide) (Nat.mul_pos (by omega) (groups_pos n))
  exact (Nat.le_mul_of_pos_left _ hp).trans ((budget_le_level h n).trans
    ((Nat.le_mul_of_pos_left _ (by omega : 0 < 9 * h)).trans Nat.lt_two_pow_self.le))

variable {V : Type*} [DecidableEq V]

/-- If u = |Y|h / |X|, the two bounds read 2^(t^6) ≤ u and
    maximum degree ≤ u^(1+1/(2h)). All comparisons are integral. -/
def Spread (G : SimpleGraph V) (h t : ℕ) : Prop :=
  ∃ (X Y : Finset V) (N : V → Finset V),
    Disjoint X Y ∧ X.Nonempty ∧ Y.Nonempty ∧
    (∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x) ∧
    2 ^ (t ^ 6) * X.card ≤ Y.card * h ∧
    ∀ x ∈ X, load Y N x ^ (2*h) * X.card ^ (2*h+1) ≤ (Y.card * h) ^ (2*h+1)

private lemma spread_of_high {G : SimpleGraph V} (hh : 0 < h)
    (H : High G (width h n) h
      (fun i : Fin (3 * h * groups n) => 2 ^ exponent h (level h n) i.val)
      (fun i => 2 ^ exponent h (level h n) (i.val + 1))) :
    Spread G h (groups n) := by
  obtain ⟨i,X,Y,N,hd,hx,hy,hN,hmax,havg⟩ := H
  let b := level h n
  let p := 3 * h * groups n
  let s := width h n
  let A := 4 * p * s
  let L := 2 ^ exponent h b i.val
  let U := 2 ^ exponent h b (i.val + 1)
  change h * L * X.card ≤ A * (Y.card * h) at havg
  have hc : A ≤ h * 2 ^ b :=
    (budget_le_level h n).trans (Nat.lt_two_pow_self.le.trans (Nat.le_mul_of_pos_left _ hh))
  have hp : 0 < p := Nat.mul_pos (by omega) (groups_pos n)
  have hs : 0 < s := by
    unfold s
    rw [width_eq]
    exact Nat.mul_pos (Nat.mul_pos (by decide) hp) hh
  have ha : 0 < A := Nat.mul_pos (Nat.mul_pos (by decide) hp) hs
  refine ⟨X,Y,N,hd,hx,hy,hN,?_,?_⟩
  · have he : b + groups n ^ 6 ≤ exponent h b i.val := by
      have hb : groups n ^ 6 ≤ b := level_lower _ _
      have hb' : b ≤ h * b := Nat.le_mul_of_pos_left _ hh
      have hz := exponent_lower h b i.val
      rw [Nat.mul_assoc 9] at hz
      omega
    apply Nat.le_of_mul_le_mul_left _ ha
    rw [← Nat.mul_assoc]
    refine (Nat.mul_le_mul_right _ ?_).trans havg
    refine (Nat.mul_le_mul_right _ hc).trans ?_
    rw [Nat.mul_assoc, ← Nat.pow_add]
    exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by decide) he)
  · intro x hx'
    have hb : A ^ (2*h+1) * U ^ (2*h) ≤ (h * L) ^ (2*h+1) :=
      band_power hh (p := p) (s := s) hc i.val
    have ht : load Y N x ≤ U := hmax x hx'
    apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n := 2*h+1) ha)
    rw [← Nat.mul_assoc]
    refine (Nat.mul_le_mul_right _ ((Nat.mul_le_mul_left _
      (Nat.pow_le_pow_left ht (2*h))).trans hb)).trans ?_
    rw [← Nat.mul_pow, ← Nat.mul_pow]
    exact Nat.pow_le_pow_left havg _

/-- Unconditional degree reduction for all nonempty finite simple graphs.
    The edge threshold is 48nh² (1 + ⌈log₂ ⌈log₂ n⌉⌉), using Nat.clog. -/
theorem dense_bands [Fintype V] (G : SimpleGraph V) {h : ℕ}
    (hn : 0 < Fintype.card V) (hh : 0 < h)
    (he : 4 * Fintype.card V * width h (Fintype.card V) ≤ G.edgeSet.ncard) :
    Low G (width h (Fintype.card V)) (cutoff h (Fintype.card V)) ∨
      Spread G h (groups (Fintype.card V)) := by
  let n := Fintype.card V
  have hp : 0 < 3 * h * groups n := Nat.mul_pos (by omega) (groups_pos n)
  have hs : 0 < width h n := by
    rw [width_eq]
    exact Nat.mul_pos (Nat.mul_pos (by decide) hp) hh
  have hb : 0 < level h n :=
    (Nat.pow_pos (groups_pos n)).trans_le (level_lower _ _)
  have H := dense_labels G
    (fun i : Fin (3 * h * groups n) => 2 ^ exponent h (level h n) i.val)
    (fun i => 2 ^ exponent h (level h n) (i.val + 1))
    hn hs he hh hp (width_eq h n).ge (band_cover hh hb n)
  exact H.imp_right (spread_of_high hh)

#print axioms double_exponent
#print axioms band_cover
#print axioms band_power
#print axioms width_le_cutoff
#print axioms dense_bands
end Erdos585.Dense
