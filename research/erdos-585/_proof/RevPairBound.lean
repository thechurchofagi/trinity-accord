/- Apache-2.0. Conditional probabilities after prescribing matching edges. -/
import RevPairTotal
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]
variable {p : Matrix I I ℝ} {S : Finset I} {x : I} {C : Finset (List I)}

theorem partner_bound (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hx : x ∉ S) (hc : Reversible x S C) (a : I → I) (y : I) (α : ℕ → ℝ) {L U : ℝ}
    (hL : ∀ σ ∈ completions p S a, σ x = y →
      L ≤ ∑ l ∈ C, α (l.length + 1) * pathWt (Q p σ) x l x)
    (hU : ∀ σ ∈ completions p S a,
      (∑ l ∈ C.filter (fun l => l.head? = some (σ.symm y)),
        α (l.length + 1) * pathWt (Q p σ) x l x) ≤ U) :
    L * (∑ σ ∈ (completions p S a).filter (fun σ => σ x = y), weight p σ) ≤
      U * ∑ σ ∈ completions p S a, weight p σ := by
  rw [mul_comm L,mul_comm U,sum_mul,sum_mul]
  refine le_trans ?_ ((total_balance hp hm hx hc a y α).le.trans ?_)
  · apply sum_le_sum
    intro σ hσ
    obtain ⟨hσ,hxy⟩ := mem_filter.mp hσ
    exact mul_le_mul_of_nonneg_left (hL σ hσ hxy) (weight_nonneg hp hm σ)
  · apply sum_le_sum
    intro σ hσ
    exact mul_le_mul_of_nonneg_left (hU σ hσ) (weight_nonneg hp hm σ)

theorem weight_sum_pos (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    {a : I → I} (he : (completions p S a).Nonempty) :
    0 < ∑ σ ∈ completions p S a, weight p σ := by
  obtain ⟨σ,hσ⟩ := he
  have hs := (mem_filter.mp hσ).2.2
  exact sum_pos' (fun τ _ => weight_nonneg hp hm τ)
    ⟨σ,hσ,prod_pos fun i _ => mul_pos (hs i) (sub_pos.mpr (hm _ _))⟩

theorem conditional_bound (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hx : x ∉ S) (hc : Reversible x S C) (a : I → I) (y : I) (α : ℕ → ℝ) {L U : ℝ}
    (hL : ∀ σ ∈ completions p S a, σ x = y →
      L ≤ ∑ l ∈ C, α (l.length + 1) * pathWt (Q p σ) x l x)
    (hU : ∀ σ ∈ completions p S a,
      (∑ l ∈ C.filter (fun l => l.head? = some (σ.symm y)),
        α (l.length + 1) * pathWt (Q p σ) x l x) ≤ U)
    (he : (completions p S a).Nonempty) (hl : 0 < L) :
    (∑ σ ∈ (completions p S a).filter (fun σ => σ x = y), weight p σ) /
      (∑ σ ∈ completions p S a, weight p σ) ≤ U / L := by
  rw [div_le_div_iff₀ (weight_sum_pos hp hm he) hl,mul_comm]
  exact partner_bound hp hm hx hc a y α hL hU

#print axioms partner_bound
#print axioms weight_sum_pos
#print axioms conditional_bound
end
end Erdos585.Switching
