/- Apache-2.0. Control all forced endpoint tests on the same permutation.
   Cover sets and test weights must be chosen independently of that permutation. -/
import ForceTailBall
import ArcLocal

namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I V K : Type} [Fintype I] [DecidableEq I] [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V}
    {u N M D E s : ℕ} {n : Equiv.Perm I → I → ℕ} {bad : Equiv.Perm I → Finset I}
    {law : Equiv.Perm I → ℝ} {p q : ℝ}

theorem RecordBound.simultaneous_far (h : RecordBound law bad (FarRecords H l u n) s p)
    (hl : ∀ σ, 0 ≤ law σ) (hs : ∑ σ, law σ = 1) (hp : 0 ≤ p) (hq : 0 < q)
    (hn : ∀ σ, ∀ x ∈ bad σ, n σ x ≤ N)
    (hm : ∀ v, #(Energy.ball H v (2*u)) ≤ M)
    (tests : Finset K) (W : K → I → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (hsmall : (tests.card:ℝ)*(p/q)^s < 1) :
    ∃ σ, 0 < law σ ∧ ∀ k ∈ tests, ∑ i ∈ bad σ, W k i ≤
      s*((N:ℝ)^2*M*B k) + q*(∑ i, W k i) :=
  h.simultaneous hl hs hp hq tests W (fun k => (N:ℝ)^2*M*B k)
    (fun k hk i => (hw k hk i).1) (fun k hk => mul_nonneg (by positivity) (hb k hk))
    (fun k hk => farRecords_blocked hn hm (hb k hk) (fun i => (hw k hk i).2)) hsmall

/-- A test on endpoints pulls back to the sum of test values on the potential
    endpoints of a bad start. D bounds the size of these sets, E their overlap. -/
theorem RecordBound.forced (h : RecordBound law bad (FarRecords H l u n) s p)
    (hl : ∀ σ, 0 ≤ law σ) (hs : ∑ σ, law σ = 1) (hp : 0 ≤ p) (hq : 0 < q)
    (hn : ∀ σ, ∀ x ∈ bad σ, n σ x ≤ N)
    (hm : ∀ v, #(Energy.ball H v (2*u)) ≤ M)
    (Y : I → Finset V) (hd : ∀ i, (Y i).card ≤ D)
    (he : ∀ v, (univ.filter (fun i => v ∈ Y i)).card ≤ E)
    (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (hsmall : (tests.card:ℝ)*(p/q)^s < 1) :
    ∃ σ, 0 < law σ ∧ ∀ Z ⊆ (bad σ).biUnion Y, ∀ k ∈ tests, ∑ v ∈ Z, W k v ≤
      s*(N:ℝ)^2*M*D*B k + q*E*(∑ v, W k v) := by
  let F (k : K) (i : I) := ∑ v ∈ Y i, W k v
  have hf (k : K) (hk : k ∈ tests) (i : I) : 0 ≤ F k i ∧ F k i ≤ D*B k := by
    refine ⟨sum_nonneg (fun v _ => (hw k hk v).1),
      (sum_le_card_nsmul _ _ _ (fun v _ => (hw k hk v).2)).trans ?_⟩
    rw [nsmul_eq_mul]
    exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (hd i)) (hb k hk)
  obtain ⟨σ,hσ,ht⟩ := h.simultaneous_far hl hs hp hq hn hm tests F (fun k => D*B k)
    (fun k hk => mul_nonneg (by positivity) (hb k hk)) hf hsmall
  refine ⟨σ,hσ,?_⟩
  intro Z hz k hk
  have hnn (v : V) := (hw k hk v).1
  have hsub := sum_le_sum_of_subset_of_nonneg hz (fun v _ _ => hnn v)
  refine hsub.trans ((union_cost _ _ hnn).trans ((ht k hk).trans (add_le_add (by ring_nf; exact le_rfl) ?_)))
  rw [mul_assoc q]
  apply mul_le_mul_of_nonneg_left _ hq.le
  have hrel (i : I) : F k i = ∑ v, if v ∈ Y i then W k v else 0 := by
    rw [sum_ite_mem,univ_inter]
  simp_rw [hrel]
  rw [sum_comm,mul_sum]
  apply sum_le_sum
  intro v _
  rw [← sum_filter,sum_const,nsmul_eq_mul]
  exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (he v)) (hnn v)

omit [DecidableEq I] in
theorem ball_load (b : I ↪ V) {R : ℕ} (hd : ∀ v, #(Energy.ball H v R) ≤ D) (v : V) :
    (univ.filter (fun i => v ∈ Energy.ball H (b i) R)).card ≤ D := by
  refine le_trans ?_ (hd v)
  apply card_le_card_of_injOn b _ b.injective.injOn
  intro i hi
  obtain ⟨p,hp⟩ := arc_ball_walk (mem_filter.mp hi).2
  exact arc_ball_in p.reverse (by rw [Walk.length_reverse]; exact hp)

#print axioms RecordBound.simultaneous_far
#print axioms RecordBound.forced
#print axioms ball_load
end
end Erdos585.Switching
