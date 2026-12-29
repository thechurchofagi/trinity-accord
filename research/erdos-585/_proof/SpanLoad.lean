/- Apache-2.0. The simultaneous load bound after conditioning. -/
import SpanDeck
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I J C : Type} [Fintype I] [DecidableEq I] 
    [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}

variable {μ : J → (Fin (N+1) → I) → ℝ}
    (f : Frame P c a b F N k r h e B L) (w : Law P a b N μ)

variable [Fintype J]
include f w in
lemma Law.one_color (t : Fin (N+1)) (ht : Middle r t) (z : C) :
    (∑ x, ∑ ω, if c (ω t) = z then μ x ω else 0) ≤ 32*L := by
  let S := univ.filter fun i => c i = z
  have he (x : J) : (∑ ω, if c (ω t) = z then μ x ω else 0) =
      ∑ i ∈ S, ∑ ω, if ω t = i then μ x ω else 0 := by
    rw [sum_comm (s:=S)]
    simp [S,eq_comm]
  simp_rw [he]
  rw [sum_comm]
  refine (sum_le_sum fun i _ => Law.load f w t ht i).trans ?_
  rw [sum_const,nsmul_eq_mul]
  linarith only [mul_le_mul_of_nonneg_right (show (#S:ℝ) ≤ B from f.fiber z) f.eps,f.bill]

include f w in
lemma Law.total (z : C) :
    (∑ x, ∑ ω, if z ∈ colors c r ω then μ x ω else 0) ≤ 32*((N:ℝ)+1)*L := by
  let M := univ.filter (Middle (N:=N) r)
  let Y (t : Fin (N+1)) x ω := if c (ω t) = z then μ x ω else 0
  have hy (x : J) ω (t : Fin (N+1)) (_ : t ∈ M) : 0 ≤ Y t x ω := by
    unfold Y
    split
    · exact w.nn _ _
    · exact le_rfl
  have h : (∑ x, ∑ ω, if z ∈ colors c r ω then μ x ω else 0) ≤
      ∑ x, ∑ ω, ∑ t ∈ M, Y t x ω := by
    refine sum_le_sum fun x _ => sum_le_sum fun ω _ => ?_
    split
    next h =>
      obtain ⟨t,ht,he⟩ := (mem_colors ..).mp h
      exact (ite_eq_left he).symm.le.trans (single_le_sum (hy x ω) (mem_filter.mpr ⟨mem_univ _,ht⟩))
    exact sum_nonneg (hy x ω)
  refine h.trans ?_
  simp_rw [sum_comm (t:=M)]
  refine (sum_le_sum fun t ht => Law.one_color f w t (mem_filter.mp ht).2 z).trans ?_
  rw [sum_const,nsmul_eq_mul]
  have hn : (#M:ℝ) ≤ (N:ℝ)+1 := by simpa using (Nat.cast_le (α:=ℝ)).mpr (card_le_univ M)
  linarith only [mul_le_mul_of_nonneg_right hn f.pos.le]

include f w in
lemma Law.condition (z : C) (hs : 64*((N:ℝ)+1)^2*L ≤ 1/2) :
    (∑ x, Link.hit (deck c F h (μ x))
      (fun ω => μ x ω / (∑ v ∈ deck c F h (μ x), μ x v)) (colors c r) z)
      ≤ 64*((N:ℝ)+1)*L := by
  refine le_trans (b:=2*(∑ x, ∑ ω, if z ∈ colors c r ω then μ x ω else 0)) ?_
    (by linarith only [Law.total f w z])
  rw [mul_sum]
  apply sum_le_sum
  intro x _
  rw [Link.hit,mul_sum]
  have hn := Law.retain f w x hs
  have hn' : 0 < ∑ v ∈ deck c F h (μ x), μ x v := by linarith
  refine (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun ω _ _ => ?_)).trans ?_
  · split
    · exact div_nonneg (w.nn _ _) hn'.le
    · exact le_rfl
  apply sum_le_sum
  intro ω _
  split
  · rw [div_le_iff₀ hn']
    linarith only [mul_le_mul_of_nonneg_left hn (w.nn x ω)]
  · simp

#print axioms Law.condition

end
end Erdos585.Weave
