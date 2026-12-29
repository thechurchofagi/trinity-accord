/- Apache-2.0. Repeated colors on a single bridge. -/
import SpanLaw
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I J C : Type} [Fintype I] [DecidableEq I]
    [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}
    {μ : J → (Fin (N+1) → I) → ℝ}
    (f : Frame P c a b F N k r h e B L) (w : Law P a b N μ)

/- Two adjacent factors can always be bounded by the mixing and
    diffusion estimates, leaving just one endpoint factor to sum. -/
include f w in
private lemma same_mass (x : J) (s t : Fin (N+1)) (hst : s < t) (i j : I) (hij : c i = c j) :
    (∑ ω, if ω s = i ∧ ω t = j then μ x ω else 0) ≤
      16*e*((P^s.val) (a x) i + (P^(N-t.val)) j (b x)) := by
  rw [w.two x s t hst.le i j]
  have he := f.eps
  have hq := (f.mix k le_rfl i j (a x) (b x)).1
  have hu := (f.toChain.pow s.val).nn (a x) i
  have hv := (f.toChain.pow (t.val-s.val)).nn i j
  have hz := (f.toChain.pow (N-t.val)).nn j (b x)
  apply (div_le_iff₀ hq).mpr
  by_cases hp : 0 < (P^s.val) (a x) i * (P^(t.val-s.val)) i j * (P^(N-t.val)) j (b x)
  · have huv := pos_of_mul_pos_left hp hz
    have hgap : h < t.val-s.val := lt_of_not_ge fun hs =>
      f.short _ (by omega) hs i j (pos_of_mul_pos_right huv hu) hij
    have htiny := f.left.tiny f.toChain (f.le.trans hgap.le) i j
    have hpair : (P^s.val) (a x) i * (P^(t.val-s.val)) i j ≤ 16*(P^N) (a x) (b x)*e ∨
        (P^(t.val-s.val)) i j * (P^(N-t.val)) j (b x) ≤ 16*(P^N) (a x) (b x)*e := by
      by_cases hs : k ≤ s.val
      · exact Or.inl (mul_le_mul (f.mix _ hs _ _ _ _).2 htiny hv (by positivity))
      by_cases ht : k ≤ N-t.val
      · right
        rw [mul_comm]
        exact mul_le_mul (f.mix _ ht _ _ _ _).2 htiny hv (by positivity)
      have htime := f.times
      have hm := (f.mix (t.val-s.val) (by omega) i j (a x) (b x)).2
      by_cases hr : r ≤ s.val
      · left
        rw [mul_comm]
        exact mul_le_mul hm (f.left.tiny f.toChain hr _ _) hu (by positivity)
      have hr' : r ≤ N-t.val := le_of_not_gt fun hlast =>
        f.ends x x _ _ (lt_of_not_ge hr) hlast i j (pos_of_mul_pos_left huv hv)
          (pos_of_mul_pos_right hp (mul_nonneg hu hv)) hij
      exact Or.inr (mul_le_mul hm (f.left.tiny f.toChain hr' _ _) hz (by positivity))
    rcases hpair with h₁ | h₂
    · linarith only [mul_le_mul_of_nonneg_right h₁ hz,mul_nonneg (mul_nonneg he hu) hq.le]
    · linarith only [mul_le_mul_of_nonneg_left h₂ hu,mul_nonneg (mul_nonneg he hz) hq.le]
  · exact (le_of_not_gt hp).trans (by positivity)

include f in
private lemma same_fiber (A : I → ℝ) (hA : ∀ i, 0 ≤ A i) (h₁ : ∑ i, A i = 1) :
    (∑ i, ∑ _j ∈ univ.filter (fun j => c j = c i), A i) ≤ B := by
  calc
    _ ≤ ∑ i, B*A i := by
      apply sum_le_sum
      intro i _
      rw [sum_const,nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (f.fiber (c i)) (hA i)
    _ = B := by rw [← mul_sum,h₁,mul_one]

include f w in
theorem Law.same (x : J) (s t : Fin (N+1)) (hst : s < t) :
    (∑ ω, if c (ω s) = c (ω t) then μ x ω else 0) ≤ 32*L := by
  have heq (ω : Fin (N+1) → I) :
      (if c (ω s) = c (ω t) then μ x ω else 0) =
        ∑ i, ∑ j ∈ univ.filter (fun j => c j = c i),
          if ω s = i ∧ ω t = j then μ x ω else 0 := by
    rw [sum_eq_single_of_mem (ω s) (mem_univ _)]
    · simp [eq_comm]
    · intro i _ hi
      simp [Ne.symm hi]
  simp_rw [heq]
  rw [sum_comm]
  have hbound (i : I) :
      (∑ ω, ∑ j ∈ univ.filter (fun j => c j = c i),
        if ω s = i ∧ ω t = j then μ x ω else 0) ≤
      ∑ j ∈ univ.filter (fun j => c j = c i),
        16*e*((P^s.val) (a x) i + (P^(N-t.val)) j (b x)) := by
    rw [sum_comm]
    exact sum_le_sum fun j hj => same_mass f w x s t hst i j (mem_filter.mp hj).2.symm
  refine (sum_le_sum fun i _ => hbound i).trans ?_
  simp only [← mul_sum,sum_add_distrib]
  have hrev : (∑ i, ∑ j ∈ univ.filter (fun j => c j = c i), (P^(N-t.val)) j (b x)) =
      ∑ j, ∑ _i ∈ univ.filter (fun i => c i = c j), (P^(N-t.val)) j (b x) := by
    simp_rw [sum_filter]
    rw [sum_comm]
    simp [eq_comm]
  rw [hrev]
  have h₁ := same_fiber f (fun i => (P^s.val) (a x) i)
    ((f.toChain.pow _).nn _) ((f.toChain.pow _).row _)
  have h₂ := same_fiber f (fun j => (P^(N-t.val)) j (b x))
    (fun j => (f.toChain.pow _).nn j _) ((f.toChain.pow _).col _)
  have he := f.eps
  refine (mul_le_mul_of_nonneg_left (add_le_add h₁ h₂) (by positivity : 0 ≤ 16*e)).trans ?_
  linarith only [f.bill]

#print axioms Law.same
end
end Erdos585.Weave
