/- Apache-2.0. Optional cuts for the alternating matching in Lemma 6.2.
   Any matching can be indexed by two embeddings with disjoint images. -/
import ExpCutGroup
namespace Erdos585.ExpCut
open Finset
noncomputable section
variable {I E K V : Type} [Fintype I] [DecidableEq I] [DecidableEq E]
    [Fintype V] [DecidableEq V] {A : I → Finset E} {L : ℕ} {a T : ℝ}

def ends (l r : E ↪ V) (D : Finset E) := D.image l ∪ D.image r

omit [Fintype V] [DecidableEq E] in
lemma ends_sum (l r : E ↪ V) (hsep : ∀ i j, l i ≠ r j) (D : Finset E) (w : V → ℝ) :
    ∑ v ∈ ends l r D, w v = ∑ i ∈ D, (w (l i)+w (r i)) := by
  have hh : Disjoint (D.image l) (D.image r) := by
    apply disjoint_left.mpr
    intro v hv hv'
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    obtain ⟨j,_,he⟩ := mem_image.mp hv'
    exact hsep i j he.symm
  rw [ends,sum_union hh,sum_image l.injective.injOn,
    sum_image r.injective.injOn,sum_add_distrib]

/-- The same choice works for all the test functions. Test weights may
    vanish identically. Empty families of groups or tests are allowed. -/
theorem optional_cuts (l r : E ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hL : 0 < L) (hA : ∀ i, L ≤ (A i).card) (hd : ∀ i j, i ≠ j → Disjoint (A i) (A j))
    (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (ha : (tests.card:ℝ)*Real.exp (-a) < 1) :
    ∃ D ⊆ univ.biUnion A, D.card = Fintype.card I ∧
      (∀ i, (D ∩ A i).card = 1) ∧
      ∀ k ∈ tests, ∑ v ∈ ends l r D, W k v ≤ 2 * (∑ v, W k v) / L + 2*a*B k := by
  let F (k : K) (e : E) := W k (l e) + W k (r e)
  have htest (k : K) (hk : k ∈ tests) (_i : I) (e : E) (_he : e ∈ A _i) :
      0 ≤ F k e ∧ F k e ≤ 2 * B k :=
    ⟨add_nonneg (hw k hk _).1 (hw k hk _).1,by rw [two_mul]; exact add_le_add (hw k hk _).2 (hw k hk _).2⟩
  obtain ⟨x,hx,hw'⟩ := group_choice hL hA tests F (fun k => 2 * B k)
    (fun k hk => mul_nonneg (by norm_num) (hb k hk)) htest ha
  have hi : Function.Injective x := by
    intro i j he
    by_contra hn
    exact disjoint_left.mp (hd i j hn) (hx i) (he.symm ▸ hx j)
  refine ⟨univ.image x,?_,by rw [card_image_of_injective _ hi, card_univ],?_,?_⟩
  · intro e he
    obtain ⟨i,hu,rfl⟩ := mem_image.mp he
    exact mem_biUnion.mpr ⟨i,hu,hx i⟩
  · intro i
    apply card_eq_one.mpr
    refine ⟨x i,eq_singleton_iff_unique_mem.mpr
      ⟨mem_inter.mpr ⟨mem_image.mpr ⟨i,mem_univ _,rfl⟩,hx i⟩,?_⟩⟩
    intro e he
    obtain ⟨hu,ha'⟩ := mem_inter.mp he
    obtain ⟨j,_,rfl⟩ := mem_image.mp hu
    by_cases hij : j = i
    · rw [hij]
    · exact (disjoint_left.mp (hd j i hij) (hx j) ha').elim
  · intro k hk
    have hs : ∑ i, ∑ u ∈ A i, F k u ≤ ∑ v, W k v := by
      have hdis : (↑(univ : Finset I) : Set I).PairwiseDisjoint A := fun i _ j _ h => hd i j h
      rw [← sum_biUnion hdis]
      change (∑ e ∈ univ.biUnion A, (W k (l e) + W k (r e))) ≤ _
      rw [← ends_sum l r hsep]
      exact sum_le_univ_sum_of_nonneg (fun v => (hw k hk v).1)
    rw [ends_sum l r hsep,sum_image hi.injOn]
    refine (hw' k hk).trans (add_le_add ?_ (le_of_eq (by ring)))
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hs (by norm_num)) (by positivity)

theorem test_budget {n : ℕ} (ht : 2 ≤ T) (hn : (n:ℝ) ≤ 2*Real.exp T) :
    (n:ℝ) * Real.exp (-(T^2)) < 1 := by
  rw [Real.exp_neg,← div_eq_mul_inv,div_lt_iff₀ (Real.exp_pos _),one_mul]
  have hh : 2 < Real.exp (T^2-T) :=
    lt_of_lt_of_le (by nlinarith : 2 < T^2-T+1) (Real.add_one_le_exp _)
  exact hn.trans_lt ((mul_lt_mul_of_pos_right hh (Real.exp_pos T)).trans_eq
    (by rw [← Real.exp_add,sub_add_cancel]))

#print axioms optional_cuts
#print axioms test_budget
end
end Erdos585.ExpCut
