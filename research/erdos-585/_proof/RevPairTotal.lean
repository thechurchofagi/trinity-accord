/- Apache-2.0. Sum the balance identities, preserving all previously prescribed partners. -/
import RevPairBalance
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]

private def allExt (S : Finset I) (a : I → I) :=
  univ.filter (fun σ : Equiv.Perm I => ∀ i ∈ S, σ i = a i)

variable {p : Matrix I I ℝ} {S : Finset I} {x : I} {C : Finset (List I)}

/-- A finite, reversal-invariant family of simple cycles based at x,
    represented by lists of the internal vertices. -/
structure Reversible (x : I) (S : Finset I) (C : Finset (List I)) : Prop where
  rev : ∀ l ∈ C, l.reverse ∈ C
  nodup : ∀ l ∈ C, (x::l).Nodup
  nonempty : ∀ l ∈ C, l ≠ []
  avoid : ∀ l ∈ C, ∀ i ∈ l, i ∉ S

private theorem preserve (hx : x ∉ S) (hc : Reversible x S C) {a : I → I}
    {σ : Equiv.Perm I} {l : List I} (hσ : σ ∈ allExt S a) (hl : l ∈ C) :
    reroute x l σ ∈ allExt S a := by
  refine mem_filter.mpr ⟨mem_univ _,?_⟩
  intro i hi
  have hm : i ∉ x::l := by
    intro hh
    rcases List.mem_cons.mp hh with rfl|hm
    · exact hx hi
    · exact hc.avoid l hl i hm hi
  rw [reroute_off σ hm]
  exact (mem_filter.mp hσ).2 i hi

private theorem weighted_ext (hp : ∀ i j, 0 ≤ p i j) (S : Finset I)
    (a : I → I) (f : Equiv.Perm I → ℝ) :
    (∑ σ ∈ completions p S a, weight p σ * f σ) =
    ∑ σ ∈ allExt S a, weight p σ * f σ := by
  have ht : completions p S a =
      (allExt S a).filter (fun σ => ∀ i, 0 < p i (σ i)) := by
    ext
    simp only [completions,allExt,mem_filter,mem_univ,true_and]
  rw [ht]
  apply sum_filter_of_ne
  intro σ _ hn i
  by_contra! he
  have hz := (hp i (σ i)).antisymm he
  have hzero : weight p σ = 0 :=
    prod_eq_zero (mem_univ i) (by rw [← hz,zero_mul])
  exact hn (by rw [hzero,zero_mul])

theorem total_balance (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (hx : x ∉ S) (hc : Reversible x S C) (a : I → I) (y : I) (α : ℕ → ℝ) :
    (∑ σ ∈ (completions p S a).filter (fun σ => σ x = y), weight p σ *
      ∑ l ∈ C, α (l.length + 1) * pathWt (Q p σ) x l x) =
    ∑ σ ∈ completions p S a, weight p σ *
      ∑ l ∈ C.filter (fun l => l.head? = some (σ.symm y)),
        α (l.length + 1) * pathWt (Q p σ) x l x := by
  let D := allExt S a ×ˢ C
  let flip (z : Equiv.Perm I × List I) := (reroute x z.2 z.1, z.2.reverse)
  have sub (z : Equiv.Perm I × List I) (hz : z ∈ D) : flip z ∈ D := by
    obtain ⟨hσ,hl⟩ := mem_product.mp hz
    exact mem_product.mpr ⟨preserve hx hc hσ hl,hc.rev _ hl⟩
  have inv (z : Equiv.Perm I × List I) : flip (flip z) = z := by
    simp only [flip,undo_reroute,List.reverse_reverse]
  let left (z : Equiv.Perm I × List I) :=
    if z.1 x = y then weight p z.1 * (α (z.2.length + 1) * pathWt (Q p z.1) x z.2 x) else 0
  let right (z : Equiv.Perm I × List I) :=
    if z.2.head? = some (z.1.symm y) then
      weight p z.1 * (α (z.2.length + 1) * pathWt (Q p z.1) x z.2 x) else 0
  have agree : (∑ z ∈ D, left z) = ∑ z ∈ D, right z := by
    apply sum_bij (fun z _ => flip z) sub
    · intro z _ w _ h
      exact (inv z).symm.trans ((congrArg flip h).trans (inv w))
    · intro z hz
      exact ⟨flip z,sub z hz,inv z⟩
    · rintro ⟨σ,l⟩ hz
      have hl := (mem_product.mp hz).2
      have hr := hc.rev _ hl
      have hv := reroute_head (y:=y) (hc.nodup _ hr) (hc.nonempty _ hr) (reroute x l σ)
      rw [undo_reroute] at hv
      simp only [left,right,flip,hv,List.length_reverse]
      split
      · rw [mul_left_comm,detailed_balance hm σ x l (hc.nodup l hl),mul_left_comm]
      · rfl
  simp only [D,sum_product,left,right] at agree
  simp only [sum_filter]
  have hw := weighted_ext hp S a (fun σ => if σ x = y then
    ∑ l ∈ C, α (l.length+1) * pathWt (Q p σ) x l x else 0)
  simp only [mul_ite,mul_zero] at hw
  rw [hw,weighted_ext hp S a]
  simpa only [mul_sum,mul_ite,mul_zero,← ite_sum_zero] using agree

#print axioms total_balance
end
end Erdos585.Switching
