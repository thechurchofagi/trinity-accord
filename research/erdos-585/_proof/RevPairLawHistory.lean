/- Apache-2.0. Exact histories may prescribe both endpoints of queried edges. -/
import RevPairLaw
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]
variable {p : Matrix I I ℝ} {S : Finset I} {a : I → I} {x y : I}

/-- Cylinder of already prescribed partners, including permutations of zero probability. -/
def history (S : Finset I) (a : I → I) : Finset (Equiv.Perm I) :=
  univ.filter (fun σ => ∀ i ∈ S, σ i = a i)

theorem history_eq (hp : ∀ i j, 0 ≤ p i j) (S : Finset I) (a : I → I)
    (f : Equiv.Perm I → ℝ) :
    (∑ σ ∈ history S a, weight p σ * f σ) =
      ∑ σ ∈ completions p S a, weight p σ * f σ := by
  have ht : completions p S a =
      (history S a).filter (fun σ => ∀ i, 0 < p i (σ i)) := by
    ext
    simp only [completions,history,mem_filter,mem_univ,true_and]
  rw [ht]
  exact (sum_filter_of_ne fun σ _ hw => positive_support hp (left_ne_zero_of_mul hw)).symm

theorem history_prob (hp : ∀ i j, 0 ≤ p i j) (S : Finset I) (a : I → I) :
    (∑ σ ∈ history S a, partnerLaw p σ) =
      (∑ σ ∈ completions p S a, weight p σ) / ∑ τ, weight p τ := by
  have ht := history_eq hp S a (fun _ => 1)
  simp only [mul_one] at ht
  unfold partnerLaw
  rw [← sum_div,ht]

theorem history_pos (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (he : (completions p S a).Nonempty) :
    0 < ∑ σ ∈ history S a, partnerLaw p σ := by
  rw [history_prob hp]
  exact div_pos (weight_sum_pos hp hm he) (partition_pos hp hm hr hc)

theorem conditioned_ratio (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (S : Finset I) (a : I → I) (x y : I) :
    (∑ σ ∈ (history S a).filter (fun σ => σ x = y), partnerLaw p σ) /
      (∑ σ ∈ history S a, partnerLaw p σ) =
    (∑ σ ∈ (completions p S a).filter (fun σ => σ x = y), weight p σ) /
      (∑ σ ∈ completions p S a, weight p σ) := by
  have ht := history_eq hp S a (fun σ => if σ x = y then 1 else 0)
  simp only [mul_ite,mul_one,mul_zero,← sum_filter] at ht
  rw [history_prob hp]
  unfold partnerLaw
  rw [← sum_div,ht,div_div_div_cancel_right₀ (partition_pos hp hm hr hc).ne']

theorem law_of_bound (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hr : ∀ i, ∑ j, p i j = 1) (hc : ∀ j, ∑ i, p i j = 1)
    (he : (completions p S a).Nonempty) {L U : ℝ} (hl : 0 < L)
    (hb : L * (∑ σ ∈ (completions p S a).filter (fun σ => σ x = y), weight p σ) ≤
      U * ∑ σ ∈ completions p S a, weight p σ) :
    0 < (∑ σ ∈ history S a, partnerLaw p σ) ∧
    (∑ σ ∈ (history S a).filter (fun σ => σ x = y), partnerLaw p σ) /
      (∑ σ ∈ history S a, partnerLaw p σ) ≤ U / L := by
  refine ⟨history_pos hp hm hr hc he,?_⟩
  rw [conditioned_ratio hp hm hr hc,div_le_div_iff₀ (weight_sum_pos hp hm he) hl,mul_comm]
  exact hb

#print axioms history_pos
#print axioms conditioned_ratio
#print axioms law_of_bound
end
end Erdos585.Switching
