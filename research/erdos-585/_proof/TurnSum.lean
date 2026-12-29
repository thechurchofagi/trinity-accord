/- Apache-2.0. Double counting switches the order of the ball and
   the symmetric relation. No global bound on the ball size is needed. -/
import WireFinish
namespace Erdos585.Separate
open Finset Switching
variable {V : Type} [Fintype V] [DecidableEq V] {X : Finset V}
    {H : SimpleGraph V} [DecidableRel H.Adj]

private lemma sum_incidence (R : V → Finset V) (hs : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (A : Finset V) (f : V → ℝ) :
    (∑ x ∈ A, ∑ z ∈ R x, f z) = ∑ z, (#(A ∩ R z):ℝ)*f z := by
  calc
    _ = ∑ x ∈ A, ∑ z, if x ∈ R z then f z else 0 := by
      apply sum_congr rfl
      intro x _
      have h : univ.filter (fun z => x ∈ R z) = R x := by
        ext z
        exact mem_filter.trans (by rw [hs x z]; simp)
      rw [← sum_filter,h]
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl
      intro z _
      rw [← sum_filter,filter_mem_eq_inter,sum_const,nsmul_eq_mul]

private lemma ball_flip (v x : V) (n : ℕ) :
    x ∈ Energy.ball H v n ↔ v ∈ Energy.ball H x n := by
  have rev (a b : V) (h : a ∈ Energy.ball H b n) : b ∈ Energy.ball H a n := by
    obtain ⟨w,hw⟩ := arc_ball_walk h
    exact arc_ball_in w.reverse (by rwa [SimpleGraph.Walk.length_reverse])
  exact ⟨rev x v,rev v x⟩

theorem total_charge (R : V → Finset V) (hs : ∀ i j, i ∈ R j ↔ j ∈ R i)
    {r k a : ℝ} (hR : ∀ i, (#(R i):ℝ) ≤ r) (B : Finset V) (hB : (#B:ℝ) ≤ k)
    {t : ℕ} (hx : ∀ v, (#(X ∩ Energy.ball H v (2*t)):ℝ) ≤ a) (ha : 0 ≤ a)
    (hr : 0 ≤ r) :
    (∑ x ∈ X, ∑ z ∈ Energy.ball H x (2*t), (#(R z ∩ B):ℝ)) ≤ a*r*k := by
  have hb : (∑ z, (#(R z ∩ B):ℝ)) ≤ r*k := by
    calc
      _ = ∑ x ∈ B, ∑ _z ∈ R x, (1:ℝ) := by
        rw [sum_incidence R hs]
        simp only [mul_one,inter_comm B]
      _ ≤ ∑ _x ∈ B, r := by
        apply sum_le_sum
        intro x _
        simpa using hR x
      _ ≤ _ := by
        rw [sum_const,nsmul_eq_mul,mul_comm]
        exact mul_le_mul_of_nonneg_left hB hr
  rw [sum_incidence (fun x => Energy.ball H x (2*t)) (fun i j => ball_flip j i _)]
  calc
    _ ≤ ∑ z, a*(#(R z ∩ B):ℝ) := sum_le_sum fun z _ =>
      mul_le_mul_of_nonneg_right (hx z) (Nat.cast_nonneg _)
    _ ≤ _ := by
      rw [← mul_sum,mul_assoc]
      exact mul_le_mul_of_nonneg_left hb ha

#print axioms total_charge
end Erdos585.Separate
