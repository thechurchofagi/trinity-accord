/- Apache-2.0. Independent cuts in groups, simultaneous for any finite
   family of nonnegative tests. Explicit finite products suffice. -/
import ExpCut
namespace Erdos585.ExpCut
open Finset
noncomputable section
variable {I V K : Type} [Fintype I] [DecidableEq I] {A : I → Finset V}
    {X : V → ℝ} {a b : ℝ} {L : ℕ}

private lemma one_group (hL : 0 < L) (S : Finset V) (hs : L ≤ S.card)
    (hx : ∀ v ∈ S, 0 ≤ X v ∧ X v ≤ b) :
    (∑ v ∈ S, Real.exp ((X v - 2 * ((∑ u ∈ S, X u) / L)) / b)) ≤ S.card := by
  by_cases hb : 0 < b
  · have hh : (∑ v ∈ S, 1 * X v) ≤ (∑ _v ∈ S, (1:ℝ)) * ((∑ u ∈ S, X u) / L) := by
      simp only [one_mul, sum_const, nsmul_eq_mul, mul_one]
      have h₁ : 0 < (L:ℝ) := by exact_mod_cast hL
      rw [← mul_div_assoc, le_div_iff₀ h₁,mul_comm]
      exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr hs) (sum_nonneg fun v hv => (hx v hv).1)
    simpa using step (fun _ _ => (by norm_num : (0:ℝ) ≤ 1)) hb hx hh
  · obtain ⟨v,hv⟩ := card_pos.mp (hL.trans_le hs)
    have he : b = 0 := le_antisymm (le_of_not_gt hb) ((hx v hv).1.trans (hx v hv).2)
    simp [he]

theorem product_bound (hL : 0 < L) (hA : ∀ i, L ≤ (A i).card)
    (hx : ∀ i, ∀ v ∈ A i, 0 ≤ X v ∧ X v ≤ b) :
    (∑ x ∈ Fintype.piFinset A,
      Real.exp (((∑ i, X (x i)) - 2 * (∑ i, ∑ u ∈ A i, X u) / L) / b)) ≤
      (Fintype.piFinset A).card := by
  let r (i : I) (v : V) := (X v - 2 * ((∑ u ∈ A i, X u) / L)) / b
  have he (x : I → V) : ((∑ i, X (x i)) - 2 * (∑ i, ∑ u ∈ A i, X u) / L) / b =
      ∑ i, r i (x i) := by
    unfold r
    rw [← sum_div,sum_sub_distrib,← mul_sum,← sum_div,mul_div_assoc]
  simp only [he,Real.exp_sum]
  rw [← prod_univ_sum A (fun i u => Real.exp (r i u)), Fintype.card_piFinset,Nat.cast_prod]
  exact prod_le_prod₀ (fun _ _ => sum_nonneg fun _ _ => (Real.exp_pos _).le)
    (fun i _ => one_group hL (A i) (hA i) (hx i))

theorem group_choice (hL : 0 < L) (hA : ∀ i, L ≤ (A i).card) (tests : Finset K)
    (W : K → V → ℝ) (B : K → ℝ)
    (hb₀ : ∀ t ∈ tests, 0 ≤ B t)
    (hw : ∀ t ∈ tests, ∀ i, ∀ v ∈ A i, 0 ≤ W t v ∧ W t v ≤ B t)
    (ha : (tests.card:ℝ)*Real.exp (-a) < 1) :
    ∃ x : I → V, (∀ i, x i ∈ A i) ∧
     ∀ t ∈ tests, ∑ i, W t (x i) ≤ 2 * (∑ i, ∑ u ∈ A i, W t u) / L + a * B t := by
  let Ω := Fintype.piFinset A
  have hΩ : 0 < (Ω.card:ℝ) := by
    exact_mod_cast card_pos.mpr (Fintype.piFinset_nonempty.mpr
      fun i => card_pos.mp (hL.trans_le (hA i)))
  let F (x : I → V) (t : K) :=
    Real.exp (((∑ i, W t (x i)) - 2 * (∑ i, ∑ u ∈ A i, W t u) / L) / B t)
  have hmean : (∑ x ∈ Ω, ∑ t ∈ tests, F x t) < ∑ _x ∈ Ω, Real.exp a := by
    rw [sum_comm]
    apply lt_of_le_of_lt (sum_le_sum (s:=tests)
      (fun t ht => product_bound hL hA (hw t ht)))
    rw [Real.exp_neg,← div_eq_mul_inv,div_lt_iff₀ (Real.exp_pos _),one_mul] at ha
    rw [sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul,mul_comm (tests.card:ℝ)]
    exact mul_lt_mul_of_pos_left ha hΩ
  obtain ⟨x,hx,hx'⟩ := exists_lt_of_sum_lt hmean
  refine ⟨x,Fintype.mem_piFinset.mp hx,?_⟩
  intro t ht
  have hlt : F x t < Real.exp a :=
    lt_of_le_of_lt (single_le_sum (f := F x) (fun _ _ => (Real.exp_pos _).le) ht) hx'
  by_cases hb : 0 < B t
  · have hh := (div_lt_iff₀ hb).mp (Real.exp_lt_exp.mp hlt)
    linarith only [hh]
  · have he : B t = 0 := le_antisymm (le_of_not_gt hb) (hb₀ t ht)
    have hz (j : I) (v : V) (hv : v ∈ A j) : W t v = 0 :=
      le_antisymm ((hw t ht j v hv).2.trans_eq he) (hw t ht j v hv).1
    rw [sum_eq_zero (fun j _ => hz j _ (Fintype.mem_piFinset.mp hx j)),
      sum_eq_zero (fun j _ => sum_eq_zero (hz j)), he]
    simp

#print axioms product_bound
#print axioms group_choice
end
end Erdos585.ExpCut
