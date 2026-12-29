/- Apache-2.0. Discard repeated colours and protected colours late in a bridge. -/
import SpanSame
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I J C : Type} [Fintype I] [DecidableEq I] 
    [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}

variable {μ : J → (Fin (N+1) → I) → ℝ}
    (f : Frame P c a b F N k r h e B L) (w : Law P a b N μ)

def Good (c : I → C) (F : Finset I) (h : ℕ) (ω : Fin (N+1) → I) :=
  (∀ s t, s < t → c (ω s) ≠ c (ω t)) ∧ ∀ t, Middle h t → ω t ∉ F

def colors (c : I → C) (r : ℕ) (ω : Fin (N+1) → I) :=
  (univ.filter (Middle (N:=N) r)).image (c ∘ ω)

omit [Fintype I] [DecidableEq I] in
lemma mem_colors (ω : Fin (N+1) → I) (z : C) :
    z ∈ colors c r ω ↔ ∃ t, Middle r t ∧ c (ω t) = z := by
  simp [colors]

def Bad (c : I → C) (F : Finset I) (h : ℕ) (s t : Fin (N+1)) (ω : Fin (N+1) → I) :=
  (s < t ∧ c (ω s) = c (ω t)) ∨ (Middle h t ∧ ω t ∈ F)

open scoped Classical
include f w in
lemma Law.loss (x : J) (s t : Fin (N+1)) :
    (∑ ω, if Bad c F h s t ω then μ x ω else 0) ≤ 64*L := by
  have h1 : (∑ ω, if s < t ∧ c (ω s) = c (ω t) then μ x ω else 0) ≤ 32*L := by
    by_cases hs : s < t
    · simp only [hs,true_and]; exact Law.same f w x s t hs
    · simp only [hs,false_and,ite_false,sum_const_zero]; exact mul_nonneg (by norm_num) f.pos.le
  have h2 : (∑ ω, if Middle h t ∧ ω t ∈ F then μ x ω else 0) ≤ 32*L := by
    by_cases ht : Middle h t
    · simp only [ht,true_and]; exact Law.banned f w x t ht
    · simp only [ht,false_and,ite_false,sum_const_zero]; exact mul_nonneg (by norm_num) f.pos.le
  rw [show 64*L = 32*L+32*L by ring]
  refine le_trans ?_ (add_le_add h1 h2)
  rw [← sum_add_distrib]
  apply sum_le_sum
  intro ω _
  unfold Bad
  split_ifs <;> first | linarith only [w.nn x ω] | tauto

def deck (c : I → C) (F : Finset I) (h : ℕ) (p : (Fin (N+1) → I) → ℝ) :=
  univ.filter fun ω => 0 < p ω ∧ Good c F h ω

include f w in
theorem Law.retain (x : J) (hs : 64*((N:ℝ)+1)^2*L ≤ 1/2) :
    1/2 ≤ ∑ ω ∈ deck c F h (μ x), μ x ω := by
  let M (s t : Fin (N+1)) ω := if Bad c F h s t ω then μ x ω else 0
  have nn (s t : Fin (N+1)) ω : 0 ≤ M s t ω := by
    unfold M
    split
    · exact w.nn _ _
    · exact le_rfl
  have ub : (∑ ω, ∑ s, ∑ t, M s t ω) ≤ 1/2 := by
    rw [sum_comm]
    refine le_trans (b:=(∑ _s : Fin (N+1), ∑ _t : Fin (N+1), 64*L)) ?_ ?_
    · apply sum_le_sum
      intro s _
      rw [sum_comm]
      exact sum_le_sum fun t _ => Law.loss f w x s t
    simp only [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,Nat.cast_add,Nat.cast_one]
    linarith only [hs]
  suffices ∑ ω, μ x ω ≤ (∑ ω ∈ deck c F h (μ x), μ x ω) +
      ∑ ω, ∑ s, ∑ t, M s t ω by linarith only [this,ub,w.norm x]
  rw [deck,sum_filter,← sum_add_distrib]
  apply sum_le_sum
  intro ω _
  have hn := sum_nonneg (s:=univ) fun s _ => sum_nonneg (s:=univ) fun t _ => nn s t ω
  split
  · exact le_add_of_nonneg_right hn
  next ha =>
    rw [zero_add]
    by_cases hx : 0 < μ x ω
    · have hh : ∃ s t, Bad c F h s t ω := by
        by_contra he
        push Not at he
        exact ha ⟨hx,fun s t hl heq => he s t (.inl ⟨hl,heq⟩),fun t ht hf => he t t (.inr ⟨ht,hf⟩)⟩
      obtain ⟨s,t,hb⟩ := hh
      calc
        μ x ω = M s t ω := (ite_eq_left hb).symm
        _ ≤ ∑ z, M s z ω := single_le_sum (fun z _ => nn s z ω) (mem_univ t)
        _ ≤ _ := single_le_sum (f:=fun z => ∑ y, M z y ω)
          (fun z _ => sum_nonneg fun y _ => nn z y ω) (mem_univ s)
    exact (le_of_not_gt hx).trans hn

#print axioms Law.retain

end
end Erdos585.Weave
