/- Apache-2.0. A single probability law before revealing any partners. -/
import RevPairBound
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]
variable {p : Matrix I I ℝ}

/-- Hall's inequality follows from the row and column sums, including
    when entries may vanish. -/
theorem completions_nonempty (hp : ∀ i j, 0 ≤ p i j)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1) (a : I → I) :
    (completions p ∅ a).Nonempty := by
  let N : I → Finset I := fun i => univ.filter (fun j => 0 < p i j)
  have hall (S : Finset I) : S.card ≤ (S.biUnion N).card := by
    have row (i : I) (hi : i ∈ S) : ∑ j ∈ S.biUnion N, p i j = 1 := by
      refine (sum_subset (subset_univ _) ?_).trans (hr i)
      intro j _ hj
      by_contra h
      exact hj (mem_biUnion.mpr ⟨i,hi,mem_filter.mpr ⟨mem_univ j, lt_of_le_of_ne
        (hp i j) (Ne.symm h)⟩⟩)
    have col (j : I) : ∑ i ∈ S, p i j ≤ 1 :=
      (sum_le_univ_sum_of_nonneg fun i => hp i j).trans_eq (hc j)
    have hd : (S.card:ℝ) ≤ (S.biUnion N).card := by
      calc
        _ = ∑ _i ∈ S, (1:ℝ) := by simp
        _ = ∑ i ∈ S, ∑ j ∈ S.biUnion N, p i j :=
          sum_congr rfl fun i hi => (row i hi).symm
        _ = ∑ j ∈ S.biUnion N, ∑ i ∈ S, p i j := sum_comm
        _ ≤ ∑ _j ∈ S.biUnion N, (1:ℝ) := sum_le_sum fun j _ => col j
        _ = _ := by simp
    exact_mod_cast hd
  obtain ⟨f,hf,hs⟩ := (all_card_le_biUnion_card_iff_existsInjective' N).mp hall
  let σ : Equiv.Perm I := Equiv.ofBijective f (Finite.injective_iff_bijective.mp hf)
  exact ⟨σ,mem_filter.mpr ⟨mem_univ _,by simp,fun i => (mem_filter.mp (hs i)).2⟩⟩

omit [DecidableEq I] in
lemma positive_support (hp : ∀ i j, 0 ≤ p i j)
    {σ : Equiv.Perm I} (hw : weight p σ ≠ 0) (i : I) : 0 < p i (σ i) := by
  by_contra! he
  exact hw (prod_eq_zero (mem_univ i) (by rw [he.antisymm (hp i _), zero_mul]))

theorem partition_pos (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1) :
    0 < ∑ σ, weight p σ := by
  exact (weight_sum_pos hp hm (completions_nonempty hp hr hc id)).trans_le
    (sum_le_univ_sum_of_nonneg (weight_nonneg hp hm))

def partnerLaw (p : Matrix I I ℝ) (σ : Equiv.Perm I) : ℝ :=
  weight p σ / ∑ τ, weight p τ

theorem partner_probability (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1) :
    (∀ σ, 0 ≤ partnerLaw p σ) ∧ (∑ σ, partnerLaw p σ = 1) ∧
      ∀ σ, 0 < partnerLaw p σ ↔ ∀ i, 0 < p i (σ i) := by
  have hz := partition_pos hp hm hr hc
  refine ⟨fun σ => div_nonneg (weight_nonneg hp hm σ) hz.le,?_,?_⟩
  · unfold partnerLaw
    rw [← sum_div,div_self hz.ne']
  · intro σ
    rw [partnerLaw,lt_div_iff₀ hz,zero_mul]
    exact ⟨fun h => positive_support hp h.ne', fun h =>
      prod_pos fun i _ => mul_pos (h i) (sub_pos.mpr (hm _ _))⟩

#print axioms completions_nonempty
#print axioms partition_pos
#print axioms partner_probability
end
end Erdos585.Switching
