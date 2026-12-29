/- Apache-2.0. Unions of independent samples and disjoint color classes. -/
import Bernoulli
import Mathlib.Algebra.BigOperators.Group.Finset.Powerset

namespace Erdos585.Dense
open Finset
variable {V : Type*} [DecidableEq V]

/-- Condition on the inclusion of a single new element. -/
private lemma law_insert {U : Finset V} {a : V} (ha : a ∉ U)
    (p : ℝ) (f : Finset V → ℝ) :
    ∑ X ∈ (insert a U).powerset, law (insert a U) p X * f X =
      ∑ X ∈ U.powerset, law U p X * ((1-p)*f X + p*f (insert a X)) := by
  rw [sum_powerset_insert ha,← sum_add_distrib]
  apply sum_congr rfl
  intro X hX
  have hn : a ∉ X := fun h => ha (mem_powerset.mp hX h)
  have hs := card_le_card (mem_powerset.mp hX)
  unfold law
  rw [card_insert_of_notMem ha,card_insert_of_notMem hn,Nat.succ_sub_succ_eq_sub,
    Nat.succ_sub hs,pow_succ,pow_succ]
  ring

/-- Taking the union of independent samples of rates p and s includes each
element with probability p + (1-p)s, independently across the universe. -/
theorem law_union (U : Finset V) (p s : ℝ) (f : Finset V → ℝ) :
    ∑ X ∈ U.powerset, law U p X * ∑ Y ∈ U.powerset, law U s Y * f (X ∪ Y) =
      ∑ Z ∈ U.powerset, law U (p + (1-p)*s) Z * f Z := by
  induction U using Finset.induction_on generalizing f with
  | empty => simp [law]
  | @insert a U ha ih =>
    rw [law_insert ha p,law_insert ha (p + (1-p)*s),← ih]
    apply sum_congr rfl
    intro X _
    congr 1
    rw [law_insert ha s,law_insert ha s,mul_sum,mul_sum,← sum_add_distrib]
    apply sum_congr rfl
    intro Y _
    simp only [insert_union,union_insert,insert_idem]
    ring

/-- When a new point is assigned to a uniformly chosen color, its contribution
to each class has the one-point Bernoulli average. Choose a color whose total
cost is at most this average. -/
private lemma choose_color {q : ℕ} (hq : 0 < q) (a : V) (C : Fin q → Finset V)
    (f : Finset V → ℝ) :
    ∃ i : Fin q, (∑ j, f (if i = j then insert a (C j) else C j)) ≤
      ∑ j, ((1-1/(q:ℝ))*f (C j) + (1/(q:ℝ))*f (insert a (C j))) := by
  have hnon : Nonempty (Fin q) := ⟨⟨0,hq⟩⟩
  let g (i j : Fin q) := f (if i = j then insert a (C j) else C j)
  let r (j : Fin q) := (1-1/(q:ℝ))*f (C j) + (1/(q:ℝ))*f (insert a (C j))
  have havg : (∑ i, ∑ j, g i j) = ∑ _i : Fin q, ∑ j, r j := by
    rw [sum_comm,sum_const,nsmul_eq_mul,card_univ,Fintype.card_fin,mul_sum]
    apply sum_congr rfl
    intro j _
    have heq (i : Fin q) : g i j =
        f (C j) + if i = j then f (insert a (C j)) - f (C j) else 0 := by
      unfold g
      split <;> ring
    simp_rw [heq]
    rw [sum_add_distrib,sum_ite_eq',ite_eq_left (mem_univ _),sum_const,nsmul_eq_mul,
      card_univ,Fintype.card_fin]
    unfold r
    have hpos : (0:ℝ) < q := Nat.cast_pos.mpr hq
    field_simp
    ring
  obtain ⟨i,_,hi⟩ := exists_le_of_sum_le univ_nonempty havg.le
  exact ⟨i,hi⟩

/-- A coloring with total cost at most the sum of the marginal expectations.
The support inclusion lets the induction assign the new point to one class. -/
private lemma color_cost (U : Finset V) (q : ℕ) (hq : 0 < q) (f : Finset V → ℝ) :
    ∃ C : Fin q → Finset V, (∀ i, C i ⊆ U) ∧ (∀ i j, i ≠ j → Disjoint (C i) (C j)) ∧
      ∑ i, f (C i) ≤ (q:ℝ) * (∑ X ∈ U.powerset, law U (1 / (q:ℝ)) X * f X) := by
  induction U using Finset.induction_on generalizing f with
  | empty =>
    refine ⟨fun _ => ∅,by simp,by simp,?_⟩
    simp [law]
  | @insert a U ha ih =>
    rw [law_insert ha]
    obtain ⟨C,hC,hd,hcost⟩ := ih (fun X => (1-1/(q:ℝ))*f X + (1/(q:ℝ))*f (insert a X))
    obtain ⟨i,hi⟩ := choose_color hq a C f
    refine ⟨fun j => if i = j then insert a (C j) else C j,?_,?_,hi.trans hcost⟩
    · intro j
      dsimp only
      split
      · exact insert_subset_insert a (hC j)
      · exact (hC j).trans (subset_insert _ _)
    · intro j k hjk
      have hn (l) : a ∉ C l := fun h => ha (hC l h)
      dsimp only
      split
      · next hij =>
        rw [ite_eq_right (show i ≠ k from hij ▸ hjk)]
        exact disjoint_insert_left.mpr ⟨hn k,hd j k hjk⟩
      · split
        · exact disjoint_insert_right.mpr ⟨hn j,hd j k hjk⟩
        · exact hd j k hjk

/-- If the combined expected cost is strictly below one, all classes of a
suitable coloring simultaneously have cost below one. -/
theorem disjoint_samples (U : Finset V) (q : ℕ) (hq : 2 ≤ q) (f : Finset V → ℝ)
    (hf : ∀ X, 0 ≤ f X)
    (hs : (q:ℝ) * (∑ X ∈ U.powerset, law U (1 / (q:ℝ)) X * f X) < 1) :
    ∃ C : Fin q → Finset V, (∀ i j, i ≠ j → Disjoint (C i) (C j)) ∧
      ∀ i, f (C i) < 1 := by
  obtain ⟨C,_,hd,hcost⟩ := color_cost U q (by omega) f
  refine ⟨C,hd,fun i => ?_⟩
  exact lt_of_le_of_lt (single_le_sum (f := fun j => f (C j)) (fun _ _ => hf _) (mem_univ i))
    (hcost.trans_lt hs)

#print axioms law_union
#print axioms disjoint_samples
end Erdos585.Dense
