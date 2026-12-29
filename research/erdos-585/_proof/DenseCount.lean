/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import DenseFour
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Analysis.SpecialFunctions.Pow.Real

open SimpleGraph Finset

namespace Erdos585.Dense

section Incidence

variable {V : Type*} [DecidableEq V] (G : SimpleGraph V)
  (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) (X Y : Finset V) (N : V → Finset V)
  (hadj : ∀ y ∈ Y, ∀ x ∈ N y, G.Adj y x) (hN : ∀ y ∈ Y, N y ⊆ X)

include hn hadj hN

/-- Count pairs consisting of a vertex and a four-set of its allowed neighbors. -/
theorem four_incidence_bound :
    ∑ y ∈ Y, (N y).card.choose 4 ≤ 3 * X.card.choose 4 := by
  calc
    _ = ∑ y ∈ Y, ∑ A ∈ X.powersetCard 4, if A ⊆ N y then 1 else 0 := by
      apply sum_congr rfl
      intro y hy
      have he : (X.powersetCard 4).filter (· ⊆ N y) = (N y).powersetCard 4 := by
        ext A
        rw [mem_filter, mem_powersetCard, mem_powersetCard]
        exact ⟨fun ⟨⟨_, hc⟩, ha⟩ => ⟨ha, hc⟩,
          fun ⟨ha, hc⟩ => ⟨⟨ha.trans (hN y hy), hc⟩, ha⟩⟩
      rw [← Finset.card_filter, he, card_powersetCard]
    _ = ∑ A ∈ X.powersetCard 4, (Y.filter fun y => A ⊆ N y).card := by
      rw [sum_comm]
      simp_rw [Finset.card_filter]
    _ ≤ ∑ _ ∈ X.powersetCard 4, 3 := sum_le_sum fun A hA =>
      codegree_cap G hn Y N hadj A (mem_powersetCard.mp hA).2
    _ = _ := by rw [sum_const, card_powersetCard, smul_eq_mul, mul_comm]

/-- Version of the incidence bound allowing different vertex sets on the two sides. -/
theorem four_power_bound :
    ((∑ y ∈ Y, (N y).card) - 3 * Y.card) ^ 4 ≤ 3 * X.card ^ 4 * Y.card ^ 3 := by
  let f := fun y => (N y).card - 3
  have hsum : (∑ y ∈ Y, (N y).card) - 3 * Y.card ≤ ∑ y ∈ Y, f y := by
    rw [Nat.sub_le_iff_le_add, mul_comm 3, ← smul_eq_mul, ← sum_const, ← sum_add_distrib]
    exact sum_le_sum fun i _ => by dsimp [f]; omega
  have hfour : ∑ y ∈ Y, f y ^ 4 ≤ 3 * X.card ^ 4 := by
    calc
      _ ≤ ∑ y ∈ Y, (N y).card.descFactorial 4 := by
        apply sum_le_sum
        intro i _
        dsimp [f]
        rw [show (N i).card - 3 = (N i).card + 1 - 4 by omega]
        exact Nat.pow_sub_le_descFactorial _ _
      _ = Nat.factorial 4 * ∑ y ∈ Y, (N y).card.choose 4 := by
        simp_rw [Nat.descFactorial_eq_factorial_mul_choose, mul_sum]
      _ ≤ Nat.factorial 4 * (3 * X.card.choose 4) :=
        Nat.mul_le_mul_left _ (four_incidence_bound G hn X Y N hadj hN)
      _ = 3 * X.card.descFactorial 4 := by
        rw [Nat.descFactorial_eq_factorial_mul_choose, mul_left_comm]
      _ ≤ _ := Nat.mul_le_mul_left _ (Nat.descFactorial_le_pow _ _)
  have cs (g : V → ℕ) : (∑ y ∈ Y, g y)^2 ≤ Y.card * ∑ y ∈ Y, (g y)^2 := by
    simpa using sum_mul_sq_le_sq_mul_sq Y (fun _ => 1) g
  calc
    _ ≤ (∑ y ∈ Y, f y)^4 := Nat.pow_le_pow_left hsum _
    _ = ((∑ y ∈ Y, f y)^2)^2 := by rw [← pow_mul]
    _ ≤ (Y.card * ∑ y ∈ Y, f y ^ 2)^2 := Nat.pow_le_pow_left (cs f) _
    _ = Y.card ^ 2 * (∑ y ∈ Y, f y ^ 2)^2 := mul_pow _ _ _
    _ ≤ Y.card ^ 2 * (Y.card * ∑ y ∈ Y, f y ^ 4) := by
      apply Nat.mul_le_mul_left
      apply (cs (fun y => f y ^ 2)).trans
      apply Nat.mul_le_mul_left
      exact sum_le_sum fun i _ => (show (f i ^ 2)^2 = f i ^ 4 by rw [← pow_mul]).le
    _ ≤ Y.card ^ 2 * (Y.card * (3 * X.card ^ 4)) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ hfour)
    _ = _ := by ring

end Incidence

theorem maxEdges_fourth (n : ℕ) :
    (2 * maxEdges n - 3 * n) ^ 4 ≤ 3 * n ^ 7 := by
  classical
  obtain ⟨G, hn, he⟩ := attainable n
  rw [← G.coe_edgeFinset, Set.ncard_coe_finset] at he
  have h := four_power_bound G hn univ univ (fun y => G.neighborFinset y)
    (fun y _ x hx => (G.mem_neighborFinset y x).mp hx) (fun _ _ => subset_univ _)
  simp_rw [G.card_neighborFinset_eq_degree, card_univ, Fintype.card_fin,
    G.sum_degrees_eq_twice_card_edges, he, mul_assoc, ← pow_add] at h
  exact h

/-- Explicit upper bound valid for all orders, including the empty graph. -/
theorem maxEdges_le_seven_fourths (n : ℕ) :
    (maxEdges n : ℝ) ≤ (3 ^ (1 / 4 : ℝ) * (n : ℝ) ^ (7 / 4 : ℝ) + 3 * n) / 2 := by
  let a := 2 * maxEdges n - 3 * n
  have ha : (a : ℝ) ≤ (3 : ℝ) ^ (1 / 4 : ℝ) * (n : ℝ) ^ (7 / 4 : ℝ) := by
    apply (pow_le_pow_iff_left₀ (by positivity) (by positivity) (show 4 ≠ 0 by decide)).mp
    rw [mul_pow, ← Real.rpow_mul_natCast (by norm_num : (0 : ℝ) ≤ 3),
      ← Real.rpow_mul_natCast (by positivity : (0 : ℝ) ≤ n)]
    norm_num
    exact_mod_cast maxEdges_fourth n
  have h : 2 * (maxEdges n : ℝ) ≤ (a : ℝ) + 3 * n := by
    exact_mod_cast (show 2 * maxEdges n ≤ a + 3 * n by dsimp [a]; omega)
  linarith

open Asymptotics Filter

theorem maxEdges_isBigO_seven_fourths :
    (fun n : ℕ => (maxEdges n : ℝ)) =O[atTop] (fun n => (n : ℝ) ^ (7 / 4 : ℝ)) := by
  apply IsBigO.of_bound ((3 ^ (1 / 4 : ℝ) + 3) / 2)
  filter_upwards [eventually_ge_atTop 1] with n hn
  rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg (by positivity)]
  apply (maxEdges_le_seven_fourths n).trans
  have h : (n : ℝ) ≤ (n : ℝ) ^ (7 / 4 : ℝ) := by
    simpa using Real.rpow_le_rpow_of_exponent_le (show 1 ≤ (n : ℝ) by exact_mod_cast hn)
      (show (1 : ℝ) ≤ 7 / 4 by norm_num)
  linarith

#print axioms four_incidence_bound
#print axioms four_power_bound
#print axioms maxEdges_fourth
#print axioms maxEdges_le_seven_fourths
#print axioms maxEdges_isBigO_seven_fourths

end Erdos585.Dense
