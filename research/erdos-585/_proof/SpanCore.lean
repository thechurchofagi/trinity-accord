/- Apache-2.0. Two time scales for alternating connections. -/
import TurnStage
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I J C : Type} [Fintype I] [DecidableEq I] 
    [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}

structure Chain (P : Matrix I I ℝ) : Prop where
  nn : ∀ i j, 0 ≤ P i j
  row : ∀ i, ∑ j, P i j = 1
  col : ∀ j, ∑ i, P i j = 1

structure Diffuse (P : Matrix I I ℝ) (a : J → I) (F : Finset I)
    (r h : ℕ) (e L : ℝ) : Prop where
  small : ∀ i j, (P^r) i j ≤ e
  unique : ∀ x y i, 0 < (P^r) (a x) i → 0 < (P^r) (a y) i → x = y
  shield : ∀ i, ∑ j ∈ F, (P^h) i j ≤ L

structure Frame (P : Matrix I I ℝ) (c : I → C) (a b : J → I) (F : Finset I)
    (N k r h : ℕ) (e B L : ℝ) extends Chain P where
  pos : 0 < L
  eps : 0 ≤ e
  bill : B*e ≤ L
  fiber : ∀ z, (↑((univ.filter fun i => c i = z).card):ℝ) ≤ B
  times : 3*k ≤ N
  le : r ≤ h
  mix : ∀ t : ℕ, k ≤ t → ∀ i j u v, 0 < (P^N) u v ∧ (P^t) i j ≤ 16*(P^N) u v
  left : Diffuse P a F r h e L
  right : Diffuse P.transpose b F r h e L
  short : ∀ t : ℕ, 0 < t → t ≤ h → ∀ i j, 0 < (P^t) i j → c i ≠ c j
  ends : ∀ x y s t, s < r → t < r → ∀ i j, 0 < (P^s) (a x) i →
    0 < (P^t) j (b y) → c i ≠ c j
  protectedNear : ∀ x t, t < r → ∀ i j, (0 < (P^t) (a x) i ∨ 0 < (P^t) i (b x)) →
    c i = c j → j ∈ F
  early : ∀ x y, x ≠ y → ∀ s t, s < h → t < h → ∀ i j,
    (0 < (P^s) (a x) i ∨ 0 < (P^s) i (b x)) →
    (0 < (P^t) (a y) j ∨ 0 < (P^t) j (b y)) → c i ≠ c j

lemma Chain.pow (p : Chain P) (n : ℕ) : Chain (P^n) := by
  induction n with
  | zero =>
    rw [pow_zero]
    exact ⟨fun i j => by rw [Matrix.one_apply]; split <;> norm_num,
      fun i => by simp [Matrix.one_apply], fun j => by simp [Matrix.one_apply]⟩
  | succ n ih =>
    rw [pow_succ]
    refine ⟨fun i j => ?_,fun i => ?_,fun j => ?_⟩
    · rw [Matrix.mul_apply]
      exact sum_nonneg fun z _ => mul_nonneg (ih.nn i z) (p.nn z j)
    · simp only [Matrix.mul_apply]
      rw [sum_comm]
      simp only [← mul_sum,p.row,mul_one,ih.row]
    · simp only [Matrix.mul_apply]
      rw [sum_comm]
      simp only [← sum_mul,ih.col,one_mul,p.col]

omit [DecidableEq I] in
lemma Chain.rev (p : Chain P) : Chain P.transpose :=
  ⟨fun i j => p.nn j i,p.col,p.row⟩

lemma Diffuse.tiny (d : Diffuse P a F r h e L) (p : Chain P) {t : ℕ}
    (ht : r ≤ t) (i j : I) : (P^t) i j ≤ e := by
  rw [← Nat.sub_add_cancel ht,pow_add,Matrix.mul_apply]
  refine (sum_le_sum fun z _ => mul_le_mul_of_nonneg_left (d.small z j)
    ((p.pow _).nn i z)).trans_eq ?_
  rw [← sum_mul,(p.pow _).row,one_mul]

lemma Diffuse.late (d : Diffuse P a F r h e L) (p : Chain P) {t : ℕ}
    (ht : h ≤ t) (i : I) : ∑ j ∈ F, (P^t) i j ≤ L := by
  rw [← Nat.sub_add_cancel ht,pow_add]
  simp only [Matrix.mul_apply]
  rw [sum_comm]
  simp_rw [← mul_sum]
  refine (sum_le_sum fun z _ => mul_le_mul_of_nonneg_left (d.shield z)
    ((p.pow _).nn i z)).trans_eq ?_
  rw [← sum_mul,(p.pow _).row,one_mul]

lemma Diffuse.all [Fintype J] (d : Diffuse P a F r h e L) (p : Chain P) (he : 0 ≤ e)
    {t : ℕ} (ht : r ≤ t) (i : I) : ∑ x, (P^t) (a x) i ≤ e := by
  have hp (z : I) : ∑ x, (P^r) (a x) z ≤ e := by
    by_cases hz : ∃ x, 0 < (P^r) (a x) z
    · obtain ⟨x,hx⟩ := hz
      rw [sum_eq_single x]
      · exact d.small _ _
      · exact fun y _ hne => le_antisymm (le_of_not_gt fun hy =>
          hne (d.unique _ _ _ hy hx)) ((p.pow _).nn _ _)
      · simp
    push Not at hz
    exact (sum_nonpos fun x _ => hz x).trans he
  rw [← Nat.add_sub_of_le ht,pow_add]
  simp only [Matrix.mul_apply]
  rw [sum_comm]
  simp_rw [← sum_mul]
  refine (sum_le_sum fun z _ => mul_le_mul_of_nonneg_right (hp z)
    ((p.pow _).nn z i)).trans_eq ?_
  rw [← mul_sum,(p.pow _).col,mul_one]

#print axioms Diffuse.all
#print axioms Diffuse.late

end
end Erdos585.Weave
