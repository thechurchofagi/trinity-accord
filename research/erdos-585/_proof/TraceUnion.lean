/- Apache-2.0. Single union bound over length and endpoint tags. -/
import TraceForce
namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I : Type} [DecidableEq I] {s : ℕ}
variable [Fintype I] {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V} {u h N M : ℕ}
    {law : Equiv.Perm I → ℝ} {δ : ℝ} {z : Fin s → I} {n : Fin s → ℕ}


theorem TraceLaw.return_bound (a : TraceLaw H l u h law δ)
    (A : Finset (Equiv.Perm I)) (B : I → Finset I) (hb : ∀ i, #(B i) ≤ M)
    (he : ∀ σ ∈ A, 0 < law σ → ∃ n : Fin s → ℕ, Local H l u (traces z n σ) ∧
      #(traces z n σ) = ∑ i, n i ∧
      ∀ i, h ≤ n i ∧ n i ≤ N ∧ (σ^[n i]) (z i) ∈ B (z i)) :
    ∑ σ ∈ A, law σ ≤ (((N+1)*M:ℕ) * δ^h : ℝ)^s := by
  classical
  let T : Finset (Fin s → ℕ × I) :=
    Fintype.piFinset fun i => Ico h (N+1) ×ˢ B (z i)
  let E := fun t : Fin s → ℕ × I => A.filter fun σ =>
    let n := fun i => (t i).1
    0 < law σ ∧ Local H l u (traces z n σ) ∧ #(traces z n σ) = ∑ i, n i ∧
      ∀ i, (σ^[n i]) (z i) = (t i).2
  have hc : #T ≤ ((N+1)*M)^s := by
    unfold T
    rw [Fintype.card_piFinset]
    have heq : ((N+1)*M)^s = ∏ _ : Fin s, ((N+1)*M) := by simp
    rw [heq]
    apply prod_le_prod
    intro i _
    rw [card_product,Nat.card_Ico]
    exact Nat.mul_le_mul (Nat.sub_le _ _) (hb _)
  have hsub : (A.filter fun σ => 0 < law σ) ⊆ T.biUnion E := by
    intro σ hσ
    obtain ⟨hσ',hp⟩ := mem_filter.mp hσ
    obtain ⟨n,hl,hn,hf⟩ := he σ hσ' hp
    let t := fun i => (n i,(σ^[n i]) (z i))
    refine mem_biUnion.mpr ⟨t,Fintype.mem_piFinset.mpr ?_,
      mem_filter.mpr ⟨hσ',hp,hl,hn,fun _ => rfl⟩⟩
    exact fun i => mem_product.mpr ⟨mem_Ico.mpr ⟨(hf i).1,Nat.lt_succ_of_le (hf i).2.1⟩,
      (hf i).2.2⟩
  calc
    _ = ∑ σ ∈ A with 0 < law σ, law σ := (sum_filter_of_ne
      (fun σ _ hσ => lt_of_le_of_ne (a.nn σ) (Ne.symm hσ))).symm
    _ ≤ ∑ σ ∈ T.biUnion E, law σ :=
      sum_le_sum_of_subset_of_nonneg hsub fun σ _ _ => a.nn σ
    _ ≤ ∑ t ∈ T, ∑ σ ∈ E t, law σ := union_cost T E a.nn
    _ ≤ ∑ _ ∈ T, δ^(h*s) := by
      apply sum_le_sum
      intro t ht
      exact a.exact_endpoints (z:=z) (n:=fun i => (t i).1) (E t) (fun i => (t i).2)
        (fun i => (mem_Ico.mp (mem_product.mp (Fintype.mem_piFinset.mp ht i)).1).1)
        (fun _ hσ => (mem_filter.mp hσ).2)
    _ ≤ _ := by
      rw [sum_const,nsmul_eq_mul,mul_pow,pow_mul]
      apply mul_le_mul_of_nonneg_right _ (pow_nonneg (pow_nonneg a.low _) _)
      exact_mod_cast hc

#print axioms TraceLaw.return_bound
end
end Erdos585.Switching
