/- Apache-2.0. The quantitative matching bound in Wang and Yu, §3,
   with all estimates carried out in the natural numbers. -/
import GreedyMatch
import Mathlib.Data.Nat.Choose.Sum

open Finset
namespace Erdos585.Dense

/-- Binomial expansion, bounding the term at distance j+1 from the end
    by k^k / 2^j. Multiplication by 2^k avoids division. -/
private lemma successor_bound (k : ℕ) : (k+1)^k ≤ 3 * k^k := by
  have term (i : ℕ) (hi : i ∈ range k) :
      2^k * (k^i * k.choose i) ≤ 2^(i+1) * k^k := by
    have hik := mem_range.mp hi
    let j := k - (i+1)
    have hsum : i + (1+j) = k := by unfold j; omega
    have hfac : 2^j ≤ (1+j).factorial := by
      simpa using (Nat.factorial_mul_pow_le_factorial (m := 1) (n := j))
    have hchoose : 2^j * k.choose i ≤ k^(1+j) := by
      rw [← Nat.choose_symm hik.le,show k - i = 1+j by omega]
      refine (Nat.mul_le_mul_right _ hfac).trans ?_
      rw [← Nat.descFactorial_eq_factorial_mul_choose]
      exact Nat.descFactorial_le_pow _ _
    calc
      _ = 2^(i+1) * (k^i * (2^j * k.choose i)) := by
        rw [show 2^k = 2^(i+1) * 2^j by rw [← Nat.pow_add]; congr 1; omega]
        ac_rfl
      _ ≤ 2^(i+1) * (k^i * k^(1+j)) :=
        Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ hchoose)
      _ = _ := by rw [← Nat.pow_add,hsum]
  have geom (n : ℕ) : ∑ i ∈ range n, 2^(i+1) ≤ 2 * 2^n := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [sum_range_succ,Nat.pow_succ 2 n]
      omega
  have htail : 2^k * (∑ i ∈ range k, k^i * k.choose i) ≤ 2 * 2^k * k^k := by
    rw [mul_sum]
    refine (sum_le_sum term).trans ?_
    rw [← sum_mul]
    exact Nat.mul_le_mul_right _ (geom k)
  rw [add_pow,sum_range_succ]
  simp only [one_pow,mul_one,Nat.cast_id,Nat.choose_self]
  apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (by decide : 0 < 2) (n := k))
  rw [Nat.mul_add,Nat.mul_left_comm (2^k) 3]
  rw [Nat.mul_assoc] at htail
  omega

/-- Integral form of the standard binomial estimate. -/
lemma choose_power_bound (a k : ℕ) : k^k * a.choose k ≤ (3*a)^k := by
  have hf (n : ℕ) : n^n ≤ 3^n * n.factorial := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Nat.pow_succ, Nat.pow_succ, Nat.factorial_succ]
      have hm := (successor_bound n).trans (Nat.mul_le_mul_left 3 ih)
      exact (Nat.mul_le_mul_right _ hm).trans_eq (by ac_rfl)
  refine (Nat.mul_le_mul_right _ (hf k)).trans ?_
  rw [Nat.mul_assoc,← Nat.descFactorial_eq_factorial_mul_choose,Nat.mul_pow]
  exact Nat.mul_le_mul_left _ (Nat.descFactorial_le_pow _ _)

section Numeric

variable {a b D h l K : ℕ}

/-- Use the upper bound for D and the lower bound for the average load
    together, clearing the vertex count before taking square roots. -/
private lemma ratio_bound {R : ℕ} (ha : 0 < a) (hm : b*h ≤ a*D)
    (hp : D^(2*h)*a^(2*h+1) ≤ (b*h)^(2*h+1))
    (havg : R^2 * a ≤ b*h) :
    R * (D*a)^h ≤ D * (b*h)^h := by
  apply Nat.le_of_mul_le_mul_left _ ha
  calc
    _ ≤ (b*h)^(h+1) := by
      apply (Nat.pow_le_pow_iff_left (by decide : 2 ≠ 0)).mp
      calc
        _ = R^2 * a * (D^(2*h) * a^(2*h+1)) := by
          rw [Nat.mul_pow a, Nat.mul_pow R, ← Nat.pow_mul', Nat.mul_pow D a,
            Nat.pow_two a, Nat.pow_succ a (2*h)]
          simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
        _ ≤ b*h * (b*h)^(2*h+1) := Nat.mul_le_mul havg hp
        _ = _ := by
          rw [← Nat.pow_succ', ← Nat.pow_mul]
          congr 1
          omega
    _ ≤ _ := by
      rw [Nat.pow_succ', ← Nat.mul_assoc]
      exact Nat.mul_le_mul_right _ hm

private lemma per_label (hh : 0 < h) (hb : 0 < b) (hd : 0 < D)
    (hsize : b ≤ l * (2*h*D))
    (hr : (2*K+2)*(6*h)^h * (D*a)^h ≤ D * (b*h)^h) :
    (2*l) * (K+1) * (3*a)^h ≤ b * (h*l)^h := by
  let C := 2*h*D
  change b ≤ l*C at hsize
  have hc : 0 < C := Nat.mul_pos (by omega) hd
  have hpow : l*C*b^h ≤ b*(l*C)^h := by
    obtain ⟨j,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hh.ne'
    rw [Nat.pow_succ,Nat.pow_succ]
    refine (Nat.mul_le_mul_left _ (Nat.mul_le_mul_right b
      (Nat.pow_le_pow_left hsize j))).trans_eq ?_
    simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
  apply Nat.le_of_mul_le_mul_right _ (Nat.mul_pos hc (Nat.pow_pos (n := h) hb))
  calc
    _ = (2*K+2) * (3*a)^h * (l*C*b^h) := by
      rw [show 2*K+2 = 2*(K+1) by omega]
      simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
    _ ≤ (2*K+2) * (3*a)^h * (b*(l*C)^h) := Nat.mul_le_mul_left _ hpow
    _ = (2*K+2)*(6*h)^h * (D*a)^h * (b*l^h) := by
      unfold C
      simp only [Nat.mul_pow,show 6 = 3 * 2 by rfl]
      simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
    _ ≤ D * (b*h)^h * (b*l^h) := Nat.mul_le_mul_right _ hr
    _ ≤ C * (b*h)^h * (b*l^h) := Nat.mul_le_mul_right _
      (Nat.mul_le_mul_right _ (Nat.le_mul_of_pos_left _ (by omega : 0 < 2*h)))
    _ = _ := by
      rw [Nat.mul_pow b,Nat.mul_pow h]
      simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]

private lemma matching_budget (hh : 0 < h) (hl : 0 < l)
    (hc : (2*l) * (K+1) * (3*a)^h ≤ b * (h*l)^h) :
    ((2*l)^l * a.choose (h*l)) * (K+1)^l ≤ b^l := by
  apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n := h*l) (Nat.mul_pos hh hl))
  calc
    _ = (2*l)^l * (K+1)^l * ((h*l)^(h*l) * a.choose (h*l)) := by
      simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
    _ ≤ (2*l)^l * (K+1)^l * ((3*a)^(h*l)) := Nat.mul_le_mul_left _ (choose_power_bound _ _)
    _ = ((2*l) * (K+1) * (3*a)^h)^l := by
      rw [Nat.pow_mul, Nat.mul_pow ((2*l) * (K+1)), Nat.mul_pow (2*l)]
    _ ≤ (b * (h*l)^h)^l := Nat.pow_le_pow_left hc _
    _ = _ := by rw [Nat.mul_pow b,Nat.pow_mul]

end Numeric

variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V} {h D K : ℕ}

/-- More than K^l distinct l-sets of labels give perfect matchings on
    the same nonempty support. The chosen length is the ceiling of
    |Y|/(2hD), so even the last insertion has at least |Y|/2 choices. -/
theorem many_match (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h) (hh : 0 < h)
    (hx : X.Nonempty) (hy : Y.Nonempty) (hD : 0 < D)
    (hm : ∀ x ∈ X, load Y N x ≤ D)
    (hp : D^(2*h) * X.card^(2*h+1) ≤ (Y.card*h)^(2*h+1))
    (havg : ((2*K+2)*(6*h)^h)^2 * X.card ≤ Y.card*h) :
    ∃ (l : ℕ) (S : Finset V) (M : Finset (Finset V)), 0 < l ∧ l ≤ Y.card ∧
      S ⊆ X ∧ S.card = h*l ∧
      (∀ m ∈ M, m ⊆ Y ∧ m.card = l ∧ m.biUnion N = S ∧ ∀ x ∈ S, load m N x = 1) ∧
      K^l < M.card := by
  let C := 2*h*D
  let l := (Y.card - 1) / C + 1
  have hy' := card_pos.mpr hy
  have hc : 0 < C := Nat.mul_pos (by omega) hD
  have hl : 0 < l := Nat.succ_pos _
  have hlen : l ≤ Y.card := by
    have := Nat.div_le_self (Y.card - 1) C
    unfold l
    omega
  have hsize : Y.card ≤ l * C := by
    have := Nat.lt_mul_of_div_lt (show (Y.card - 1) / C < l from Nat.lt_add_one _) hc
    omega
  have hb : 2 * (l-1) * h * D ≤ Y.card := by
    calc
      _ = ((Y.card-1)/C) * C := by
        unfold l
        rw [Nat.add_sub_cancel]
        unfold C
        ac_rfl
      _ ≤ Y.card-1 := Nat.div_mul_le_self _ _
      _ ≤ _ := Nat.sub_le _ _
  obtain ⟨S,M,hS,hlenS,hmatch,hcount⟩ := greedy_match hu hm hl hh hy hb
  refine ⟨l,S,M,hl,hlen,hS,hlenS,hmatch,?_⟩
  have hdeg : Y.card * h ≤ X.card * D := by
    rw [← load_total hu]
    exact sum_le_card_nsmul _ _ _ hm
  have hr := ratio_bound (card_pos.mpr hx) hdeg hp havg
  have hcost := matching_budget hh hl (per_label hh hy' hD hsize hr)
  have hpos := Nat.pos_of_mul_pos_right ((Nat.pow_pos hy').trans_le hcount)
  exact (Nat.pow_lt_pow_left (Nat.lt_add_one K) hl.ne').trans_le
    (Nat.le_of_mul_le_mul_left (hcost.trans hcount) hpos)

#print axioms choose_power_bound
#print axioms many_match
end Erdos585.Dense
