/- Apache-2.0. Partition the probability space by a simultaneous, adaptive
   exposure of all prefixes. No independence between coordinates is needed. -/
import ReadyLaw
namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I : Type} [DecidableEq I] {s : ℕ}

def traceSet (σ : Equiv.Perm I) (x : I) (n : ℕ) :=
  (range n).image fun i => (σ^[i]) x

def traces (z : Fin s → I) (n : Fin s → ℕ) (σ : Equiv.Perm I) :=
  univ.biUnion fun i => traceSet σ (z i) (n i)

variable {z : Fin s → I} {n : Fin s → ℕ} {σ τ : Equiv.Perm I}

lemma mem_traces {i : Fin s} {k : ℕ} (hk : k < n i) :
    (σ^[k]) (z i) ∈ traces z n σ :=
  mem_biUnion.mpr ⟨i,mem_univ _,mem_image.mpr ⟨k,mem_range.mpr hk,rfl⟩⟩

lemma traces_sub {m : Fin s → ℕ} (h : ∀ i, m i ≤ n i) :
    traces z m σ ⊆ traces z n σ := by
  intro x hx
  obtain ⟨i,_,hi⟩ := mem_biUnion.mp hx
  obtain ⟨k,hk,rfl⟩ := mem_image.mp hi
  exact mem_traces ((mem_range.mp hk).trans_le (h i))

lemma traces_le : #(traces z n σ) ≤ ∑ i, n i := by
  refine card_biUnion_le.trans (sum_le_sum fun i _ => ?_)
  exact card_image_le.trans (card_range _).le

variable [Fintype I]

def prefixClass (z : Fin s → I) (n : Fin s → ℕ) (σ : Equiv.Perm I) :=
  history (traces z n σ) σ

lemma self_class : σ ∈ prefixClass z n σ :=
  mem_filter.mpr ⟨mem_univ _,fun _ _ => rfl⟩

lemma agree_prefix (ha : τ ∈ prefixClass z n σ) (i : Fin s) :
    ∀ k ≤ n i, (τ^[k]) (z i) = (σ^[k]) (z i) := by
  intro k hk
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [Function.iterate_succ_apply',Function.iterate_succ_apply',ih (by omega)]
    exact (mem_filter.mp ha).2 _ (mem_traces hk)

lemma same_class (ha : τ ∈ prefixClass z n σ) :
    prefixClass z n τ = prefixClass z n σ := by
  have eq : traces z n τ = traces z n σ := by
    apply biUnion_congr rfl
    intro i _
    apply image_congr
    intro k hk
    exact agree_prefix ha i k (mem_range.mp hk).le
  unfold prefixClass history
  rw [eq]
  apply filter_congr
  intro ρ _
  exact forall_congr' fun x => forall_congr' fun hx => by rw [(mem_filter.mp ha).2 x hx]

theorem prefix_bound {law : Equiv.Perm I → ℝ} {A : Finset (Equiv.Perm I)} {p : ℝ}
    (hl : ∀ σ, 0 ≤ law σ) (hs : ∑ σ, law σ = 1) (hp : 0 ≤ p)
    (h : ∀ σ ∈ A, ∑ τ ∈ A ∩ prefixClass z n σ, law τ ≤
      p * ∑ τ ∈ prefixClass z n σ, law τ) : ∑ σ ∈ A, law σ ≤ p := by
  classical
  let B := A.image (prefixClass z n)
  have hsub : A ⊆ B.biUnion (fun b => A ∩ b) :=
    fun σ hσ => mem_biUnion.mpr ⟨_,mem_image_of_mem _ hσ,mem_inter.mpr ⟨hσ,self_class⟩⟩
  have hd : (B : Set (Finset (Equiv.Perm I))).PairwiseDisjoint id := by
    intro b hb c hc hne
    obtain ⟨σ,_,rfl⟩ := mem_image.mp hb
    obtain ⟨τ,_,rfl⟩ := mem_image.mp hc
    exact disjoint_left.mpr fun _ hx hy => hne ((same_class hx).symm.trans (same_class hy))
  calc
    _ ≤ ∑ τ ∈ B.biUnion (fun b => A ∩ b), law τ :=
      sum_le_sum_of_subset_of_nonneg hsub fun i _ _ => hl i
    _ ≤ ∑ b ∈ B, ∑ τ ∈ A ∩ b, law τ := union_cost B _ hl
    _ ≤ ∑ b ∈ B, p * ∑ τ ∈ id b, law τ := by
      apply sum_le_sum
      intro b hb
      obtain ⟨σ,hσ,rfl⟩ := mem_image.mp hb
      exact h σ hσ
    _ ≤ p := by
      rw [← mul_sum,← sum_biUnion hd]
      apply mul_le_of_le_one_right hp
      exact (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun i _ _ => hl i)).trans hs.le

#print axioms prefix_bound
end
end Erdos585.Switching
