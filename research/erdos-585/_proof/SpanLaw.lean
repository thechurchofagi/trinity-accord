/- Apache-2.0. Bridge marginals and control on middle positions. -/
import SpanCore
import LawBridge
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I J C : Type} [Fintype I] [DecidableEq I] 
    [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}

structure Law (P : Matrix I I ℝ) (a b : J → I) (N : ℕ)
    (μ : J → (Fin (N+1) → I) → ℝ) : Prop where
  nn : ∀ x ω, 0 ≤ μ x ω
  norm : ∀ x, ∑ ω, μ x ω = 1
  path : ∀ x ω, 0 < μ x ω → ω 0 = a x ∧ ω (Fin.last N) = b x ∧
    ∀ t : Fin N, 0 < P (ω t.castSucc) (ω t.succ)
  two : ∀ x, ∀ s t : Fin (N+1), s ≤ t → ∀ i j,
    (∑ ω, if ω s = i ∧ ω t = j then μ x ω else 0) =
    (P^s.val) (a x) i * (P^(t.val-s.val)) i j * (P^(N-t.val)) j (b x) / (P^N) (a x) (b x)

variable {μ : J → (Fin (N+1) → I) → ℝ}
    (f : Frame P c a b F N k r h e B L) (w : Law P a b N μ)

include f in
theorem Frame.laws :
    ∃ μ : J → (Fin (N+1) → I) → ℝ, Law P a b N μ := by
  choose m hm using fun x => bridge_law P f.nn (a x) (b x) N (f.mix k le_rfl (a x) (b x) _ _).1
  exact ⟨m,fun x => (hm x).1,fun x => (hm x).2.1,fun x => (hm x).2.2.1,fun x => (hm x).2.2.2⟩

include w in
lemma Law.one (x : J) (t : Fin (N+1)) (i : I) :
    (∑ ω, if ω t = i then μ x ω else 0) =
    (P^t.val) (a x) i * (P^(N-t.val)) i (b x) / (P^N) (a x) (b x) := by
  simpa using w.two x t t le_rfl i i

include f w in
lemma Law.live (x : J) (ω : Fin (N+1) → I) (hω : 0 < μ x ω) (t : Fin (N+1)) :
    0 < (P^t.val) (a x) (ω t) ∧ 0 < (P^(N-t.val)) (ω t) (b x) := by
  have hp : 0 < ∑ z, if z t = ω t then μ x z else 0 := by
    apply sum_pos'
    · intro z _
      split
      · exact w.nn _ _
      · exact le_rfl
    exact ⟨ω,mem_univ _,by simpa⟩
  rw [w.one] at hp
  have hq := (f.mix k le_rfl (a x) (b x) (a x) (b x)).1
  have ht := (div_pos_iff_of_pos_right hq).mp hp
  exact ⟨pos_of_mul_pos_left ht ((f.toChain.pow _).nn _ _),
    pos_of_mul_pos_right ht ((f.toChain.pow _).nn _ _)⟩

include f w in
lemma Law.upper (x : J) (t : Fin (N+1)) (i : I) :
    (∑ ω, if ω t = i then μ x ω else 0) ≤
      16*((P^t.val) (a x) i + (P^(N-t.val)) i (b x)) := by
  rw [w.one]
  have hm := f.times
  have hl := (f.toChain.pow t.val).nn (a x) i
  have hr := (f.toChain.pow (N-t.val)).nn i (b x)
  apply (div_le_iff₀ (f.mix k le_rfl i i _ _).1).mpr
  have hn := (f.toChain.pow N).nn (a x) (b x)
  by_cases ht : k ≤ t.val
  · nlinarith only [mul_le_mul_of_nonneg_right (f.mix _ ht (a x) i (a x) (b x)).2 hr,
      mul_nonneg hl hn]
  · nlinarith only [mul_le_mul_of_nonneg_left (f.mix (N-t.val) (by omega) i (b x) (a x) (b x)).2 hl,
      mul_nonneg hr hn]

def Middle (r : ℕ) (t : Fin (N+1)) := r ≤ t.val ∧ r ≤ N-t.val
instance (r : ℕ) (t : Fin (N+1)) : Decidable (Middle r t) := by unfold Middle; infer_instance

include f w in
theorem Law.banned (x : J) (t : Fin (N+1)) (ht : Middle h t) :
    (∑ ω, if ω t ∈ F then μ x ω else 0) ≤ 32*L := by
  have z := f.right.late f.toChain.rev ht.2 (b x)
  simp only [← Matrix.transpose_pow,Matrix.transpose_apply] at z
  have he : (∑ ω, if ω t ∈ F then μ x ω else 0) =
      ∑ i ∈ F, ∑ ω, if ω t = i then μ x ω else 0 := by
    rw [sum_comm (s:=F)]
    simp [eq_comm]
  rw [he]
  refine (sum_le_sum fun i _ => Law.upper f w x t i).trans ?_
  rw [← mul_sum,sum_add_distrib]
  linarith only [f.left.late f.toChain ht.1 (a x),z]

include f w in
theorem Law.load [Fintype J] (t : Fin (N+1)) (ht : Middle r t) (i : I) :
    (∑ x, ∑ ω, if ω t = i then μ x ω else 0) ≤ 32*e := by
  have z := f.right.all f.toChain.rev f.eps ht.2 i
  simp only [← Matrix.transpose_pow,Matrix.transpose_apply] at z
  refine (sum_le_sum fun x _ => Law.upper f w x t i).trans ?_
  rw [← mul_sum,sum_add_distrib]
  linarith only [f.left.all f.toChain f.eps ht.1 i,z]
#print axioms Law.load
#print axioms Law.banned

end
end Erdos585.Weave
