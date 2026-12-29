/- Apache-2.0. Iterate a one-query bound over exact histories. No independence
   is assumed. Inconsistent partial matchings have zero extension mass. -/
import RevPairLawHistory
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]
variable {p : Matrix I I ℝ} {S R : Finset I} {a : I → I} {b : ℝ}

theorem history_insert (S : Finset I) (a : I → I) (x : I) :
    history (insert x S) a = (history S a).filter (fun σ => σ x = a x) := by
  ext σ
  simp only [history,mem_filter,mem_univ,true_and,forall_mem_insert,and_comm]

private theorem history_step (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (hb : 0 ≤ b) {x : I} (hx : x ∉ S)
    (h : (completions p S a).Nonempty → a x ∉ S.image a →
      (∑ σ ∈ (completions p S a).filter (fun σ => σ x = a x), weight p σ) /
        (∑ σ ∈ completions p S a, weight p σ) ≤ b) :
    (∑ σ ∈ history (insert x S) a, partnerLaw p σ) ≤
      b * ∑ σ ∈ history S a, partnerLaw p σ := by
  have hn := (partner_probability hp hm hr hc).1
  have hz : 0 ≤ b * ∑ σ ∈ history S a, partnerLaw p σ :=
    mul_nonneg hb (sum_nonneg fun σ _ => hn σ)
  by_cases he : (completions p (insert x S) a).Nonempty
  · obtain ⟨σ,hσ⟩ := he
    obtain ⟨ha,hs⟩ := (mem_filter.mp hσ).2
    have hu : (completions p S a).Nonempty :=
      ⟨σ,mem_filter.mpr ⟨mem_univ _,fun i hi => ha i (mem_insert_of_mem hi),hs⟩⟩
    have hy : a x ∉ S.image a := by
      intro hu'
      obtain ⟨i,hi,hix⟩ := mem_image.mp hu'
      have hxi := σ.injective ((ha x (mem_insert_self _ _)).trans
        (hix.symm.trans (ha i (mem_insert_of_mem hi)).symm))
      exact hx (hxi.symm ▸ hi)
    rw [history_insert,← div_le_iff₀ (history_pos hp hm hr hc hu),conditioned_ratio hp hm hr hc]
    exact h hu hy
  · rw [history_prob hp,not_nonempty_iff_eq_empty.mp he,sum_empty,zero_div]
    exact hz

/-- Product estimate for any specified list of fresh partner queries.
    Only bounds along the actual extension subsets are needed. -/
theorem history_product (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (hb : 0 ≤ b) (hd : Disjoint R S)
    (h : ∀ T ⊆ R, ∀ x ∈ R, x ∉ T → (completions p (T ∪ S) a).Nonempty →
      a x ∉ (T ∪ S).image a →
      (∑ σ ∈ (completions p (T ∪ S) a).filter (fun σ => σ x = a x), weight p σ) /
        (∑ σ ∈ completions p (T ∪ S) a, weight p σ) ≤ b) :
    (∑ σ ∈ history (R ∪ S) a, partnerLaw p σ) ≤
      b^R.card * ∑ σ ∈ history S a, partnerLaw p σ := by
  induction R using Finset.induction_on with
  | empty => simp
  | @insert x R hx ih =>
    have hs : x ∉ S := disjoint_left.mp hd (mem_insert_self _ _)
    have hd' : Disjoint R S := hd.mono_left (subset_insert _ _)
    have ht := ih hd' (fun T hT i hi =>
      h T (hT.trans (subset_insert _ _)) i (mem_insert_of_mem hi))
    have hmem : x ∉ R ∪ S := fun he => (mem_union.mp he).elim hx hs
    rw [insert_union,card_insert_of_notMem hx,pow_succ',mul_assoc]
    exact (history_step hp hm hr hc hb hmem
      (h R (subset_insert _ _) x (mem_insert_self _ _) hx)).trans
      (mul_le_mul_of_nonneg_left ht hb)

#print axioms history_insert
#print axioms history_product
end
end Erdos585.Switching
