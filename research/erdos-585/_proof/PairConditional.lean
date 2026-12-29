/- Apache-2.0. A uniform partner bound for every extendible history and
   a multiplicative bound for prescribed continuations, with no independence. -/
import MatchingData
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] [Nonempty I]

open SimpleGraph
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V} [DecidableRel H.Adj]
  {l r : I ↪ V} {p : Matrix I I ℝ} {a C : ℝ} {u t : ℕ} {S : Finset I}

def PartnerBound (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (u : ℕ) (δ : ℝ) (law : Equiv.Perm I → ℝ) : Prop :=
  ∀ S : Finset I, SparseHistory H l u S → ∀ f : I → I, ∀ x : I, x ∉ S → ∀ y : I,
    (∑ σ ∈ (history S f).filter (fun σ => σ x = y), law σ) /
      (∑ σ ∈ history S f, law σ) ≤ δ

namespace MatchingData
variable (h : MatchingData H l r p a C u t)
include h

theorem conditional (hs : SparseHistory H l u S) (f : I → I) (x : I) (hx : x ∉ S) (y : I)
    (he : (completions p S f).Nonempty) :
    (∑ σ ∈ (completions p S f).filter (fun σ => σ x = y), weight p σ) /
      (∑ σ ∈ completions p S f, weight p σ) ≤ 160*a := by
  have ht : 0 < t := h.time
  have hrt : 0 < rate I t := by unfold rate; positivity
  have H := conditional_bound h.pos h.lt_one hx (good_rev h.time x S) f y (fun _ => 1)
    (L:=rate I t / 8) (U:=a*(20*rate I t))
    (fun σ hσ _ => by simpa only [one_mul] using h.forward hs x σ (mem_filter.mp hσ).2.2)
    (fun σ _ => by simpa only [one_mul] using h.backward x (σ.symm y) S σ)
    he (by positivity)
  exact H.trans_eq (by field_simp; ring)

theorem partner : PartnerBound H l u (160*a) (partnerLaw p) := by
  intro S hs f x hx y
  rw [conditioned_ratio h.pos h.lt_one h.rows h.cols]
  by_cases he : (completions p S f).Nonempty
  · exact h.conditional hs f x hx y he
  · rw [not_nonempty_iff_eq_empty.mp he,sum_empty,div_zero]
    exact mul_nonneg (by norm_num) h.low

theorem extension {R : Finset I} (f : I → I)
    (hd : Disjoint R S) (hs : SparseHistory H l u (R ∪ S)) :
    (∑ σ ∈ history (R ∪ S) f, partnerLaw p σ) ≤
      (160*a)^R.card * ∑ σ ∈ history S f, partnerLaw p σ := by
  refine history_product h.pos h.lt_one h.rows h.cols (mul_nonneg (by norm_num) h.low) hd ?_
  intro T hT x hx hx' hn _
  exact h.conditional (hs.sub (union_subset_union hT Subset.rfl)) f x
    (fun he => (mem_union.mp he).elim hx' (disjoint_left.mp hd hx)) (f x) hn

#print axioms conditional
#print axioms partner
#print axioms extension
end MatchingData
end
end Erdos585.Switching
