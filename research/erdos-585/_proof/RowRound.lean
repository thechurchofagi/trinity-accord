/- Apache-2.0. Dyadic rounding for sampled inverse-degree neighbor rows. -/
import SampleRows

namespace Erdos585.Common
open Finset SimpleGraph

private lemma halve_row (n M : ℕ) (s : ℝ) (hn : n ≤ 2*M)
    (hodd : n%2 = 1 → |s| = 1) (heven : n%2 ≠ 1 → s = 0) :
    ∃ k : ℕ, k ≤ M ∧ 2*(k:ℝ) = (n:ℝ) + s := by
  by_cases h : n%2 = 1
  · rcases _root_.le_total 0 s with hp | hm
    · have hs : s = 1 := (abs_of_nonneg hp).symm.trans (hodd h)
      refine ⟨n/2+1, by omega, ?_⟩
      rw [hs]
      exact_mod_cast (show 2*(n/2+1) = n+1 by omega)
    · have hs : -s = 1 := (abs_of_nonpos hm).symm.trans (hodd h)
      refine ⟨n/2, by omega, ?_⟩
      have hh : 2*(↑(n/2:ℕ):ℝ) + 1 = n := by
        exact_mod_cast (show 2*(n/2) + 1 = n by omega)
      linarith only [hh, hs]
  · refine ⟨n/2, by omega, ?_⟩
    rw [heven h, add_zero]
    exact_mod_cast (show 2*(n/2) = n by omega)

variable {V : Type*} [DecidableEq V]

/-- Rounding one odd numerator per active coordinate uses one common signing
across all rows, with error at most (2^m - 1) times the signing bound. -/
private lemma dyadic_rows [Fintype V] (N : V → Finset V) (q B : V → ℝ)
    (hs : ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i ∈ U, |σ i| = 1) ∧ (∀ i, i ∉ U → σ i = 0) ∧
      ∀ v, |∑ i ∈ N v, σ i * q i| ≤ B v)
    (m : ℕ) (a : V → ℕ) (ha : ∀ i, a i ≤ 2^m) :
    ∃ S : Finset V, ∀ v,
      |(2:ℝ)^m * (∑ i ∈ (N v).filter (· ∈ S), q i) - ∑ i ∈ N v, (a i:ℝ) * q i| ≤
        ((2:ℝ)^m - 1) * B v := by
  induction m generalizing a with
  | zero =>
    refine ⟨univ.filter (fun i => a i = 1), ?_⟩
    intro v
    have he : (∑ i ∈ (N v).filter (· ∈ univ.filter (fun i => a i = 1)), q i) =
        ∑ i ∈ N v, (a i:ℝ) * q i := by
      rw [sum_filter]
      apply sum_congr rfl
      intro i _
      have hn : a i ≤ 1 := ha i
      rcases (show a i = 0 ∨ a i = 1 by omega) with h | h <;> simp [h]
    rw [he, pow_zero, one_mul, sub_self, abs_zero, sub_self, zero_mul]
  | succ m ih =>
    obtain ⟨σ, ho, hz, hσ⟩ := hs (univ.filter fun i => a i % 2 = 1)
    have hall (i : V) : ∃ k : ℕ, k ≤ 2^m ∧ 2*(k:ℝ) = (a i:ℝ) + σ i := by
      exact halve_row (a i) (2^m) (σ i) (by rw [← pow_succ']; exact ha i)
        (fun h => ho i (mem_filter.mpr ⟨mem_univ _, h⟩))
        (fun h => hz i (fun hi => h (mem_filter.mp hi).2))
    choose c hc he using hall
    obtain ⟨S, hr⟩ := ih c hc
    refine ⟨S, ?_⟩
    intro v
    have hw : 2 * ∑ i ∈ N v, (c i:ℝ) * q i =
        (∑ i ∈ N v, (a i:ℝ) * q i) + ∑ i ∈ N v, σ i * q i := by
      rw [mul_sum, ← sum_add_distrib]
      apply sum_congr rfl
      intro i _
      rw [← mul_assoc, he i, add_mul]
    have hid (y : ℝ) :
        (2:ℝ)^(m+1) * y - ∑ i ∈ N v, (a i:ℝ)*q i =
        2 * ((2:ℝ)^m * y - ∑ i ∈ N v, (c i:ℝ)*q i) + ∑ i ∈ N v, σ i * q i := by
      rw [pow_succ']
      linarith only [hw]
    rw [hid]
    apply (abs_add_le _ _).trans
    rw [abs_mul, abs_of_pos (show (0:ℝ) < 2 by norm_num), pow_succ']
    linarith only [hr v, hσ v]

variable [Fintype V]

/-- Hereditary control of inverse-probability rows gives one common vertex
sample. Half of the allowed error pays for truncating all probabilities. -/
theorem row_round_exists (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hdeg : ∀ v, D/3 ≤ (G.degree v : ℝ) ∧ (G.degree v : ℝ) ≤ D)
    (hs : let p := fun v => (G.degree v : ℝ) / D
          ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i ∈ U, |σ i| = 1) ∧ (∀ i, i ∉ U → σ i = 0) ∧
            ∀ v, |∑ i ∈ G.neighborFinset v, σ i * (1/p i)| ≤
              (D^(-(1:ℝ)/16) / 2) * (G.degree v : ℝ)) :
    ∃ S : Finset V, let p := fun v => (G.degree v : ℝ) / D
                    ∀ v, |(∑ i ∈ (G.neighborFinset v).filter (· ∈ S), 1/p i) -
                      (G.degree v : ℝ)| ≤ D^(-(1:ℝ)/16) * (G.degree v : ℝ) := by
  let E := D^(-(1:ℝ)/16)
  let p (v : V) := (G.degree v : ℝ) / D
  let q (v : V) := 1 / p v
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hE : 0 < E := Real.rpow_pos_of_pos hD _
  have hpl (v : V) : 1/3 ≤ p v := (le_div_iff₀ hD).mpr (by linarith only [(hdeg v).1])
  have hpp (v : V) : 0 < p v := lt_of_lt_of_le (by norm_num) (hpl v)
  have hpu (v : V) : p v ≤ 1 := (div_le_iff₀ hD).mpr (by rw [one_mul]; exact (hdeg v).2)
  have hq (v : V) : 0 ≤ q v ∧ q v ≤ 3 :=
    ⟨(one_div_pos.mpr (hpp v)).le, (div_le_iff₀ (hpp v)).mpr (by linarith only [hpl v])⟩
  obtain ⟨m, hm⟩ := pow_unbounded_of_one_lt (6/E) (show (1:ℝ) < 2 by norm_num)
  have hp : 0 < (2:ℝ)^m := by positivity
  let a (i : V) := ⌊(2:ℝ)^m * p i⌋₊
  have ha (i : V) : a i ≤ 2^m := by
    apply Nat.floor_le_of_le
    rw [Nat.cast_pow, Nat.cast_two]
    exact mul_le_of_le_one_right hp.le (hpu i)
  obtain ⟨S, hS⟩ := dyadic_rows (fun v => G.neighborFinset v) q (fun v => E/2*(G.degree v:ℝ)) hs m a ha
  refine ⟨S, ?_⟩
  intro p' v
  have hf : |(∑ i ∈ G.neighborFinset v, (a i : ℝ) * q i) -
      (2:ℝ)^m * (G.degree v : ℝ)| ≤ 3 * (G.degree v : ℝ) := by
    have hsum (b : ℝ) : (∑ _i ∈ G.neighborFinset v, b) = b * (G.degree v : ℝ) := by
      rw [sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree, mul_comm]
    rw [← hsum, ← hsum, ← sum_sub_distrib]
    apply (abs_sum_le_sum_abs _ _).trans
    apply sum_le_sum
    intro i _
    have h₁ : (a i:ℝ) ≤ (2:ℝ)^m * p i := Nat.floor_le (mul_nonneg hp.le (hpp i).le)
    have h₂ : (2:ℝ)^m * p i < (a i:ℝ) + 1 := Nat.lt_floor_add_one _
    have hh : (2:ℝ)^m * p i * q i = (2:ℝ)^m := by
      rw [mul_assoc, show p i * q i = 1 from mul_one_div_cancel (hpp i).ne', mul_one]
    rw [abs_le]
    constructor <;> linarith only [hh, (hq i).2,
      mul_le_mul_of_nonneg_right h₁ (hq i).1, mul_le_mul_of_nonneg_right h₂.le (hq i).1]
  change |(∑ i ∈ (G.neighborFinset v).filter (· ∈ S), q i) - (G.degree v:ℝ)| ≤
    E * (G.degree v:ℝ)
  apply le_of_mul_le_mul_left _ hp
  rw [← abs_of_pos hp, ← abs_mul, abs_of_pos hp, mul_sub]
  apply (abs_sub_le _ (∑ i ∈ G.neighborFinset v, (a i:ℝ) * q i) _).trans
  have hcost := mul_le_mul_of_nonneg_right ((div_lt_iff₀ hE).mp hm).le (Nat.cast_nonneg (G.degree v))
  linarith only [hS v, hf, hcost, mul_nonneg hE.le (Nat.cast_nonneg (G.degree v))]

/-- On a nonempty host every sampled row must be nonzero, so the chosen
set is nonempty as well. -/
theorem row_round [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hdeg : ∀ v, D/3 ≤ (G.degree v : ℝ) ∧ (G.degree v : ℝ) ≤ D)
    (hs : let p := fun v => (G.degree v : ℝ) / D
          ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i ∈ U, |σ i| = 1) ∧ (∀ i, i ∉ U → σ i = 0) ∧
            ∀ v, |∑ i ∈ G.neighborFinset v, σ i * (1/p i)| ≤
              (D^(-(1:ℝ)/16) / 2) * (G.degree v : ℝ)) :
    ∃ S : Finset V, S.Nonempty ∧
      let p := fun v => (G.degree v : ℝ) / D
      ∀ v, |(∑ i ∈ (G.neighborFinset v).filter (· ∈ S), 1/p i) - (G.degree v : ℝ)| ≤
        D^(-(1:ℝ)/16) * (G.degree v : ℝ) := by
  obtain ⟨S, hS⟩ := row_round_exists G hd hdeg hs
  refine ⟨S, ?_, hS⟩
  by_contra! h
  obtain ⟨v⟩ := ‹Nonempty V›
  have hD : 1 < D := by
    have h4 : (2:ℝ)^4 ≤ D := (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 4 ≤ 2000)).trans hd
    exact lt_of_lt_of_le (by norm_num : (1:ℝ) < 2^4) h4
  have he : D^(-(1:ℝ)/16) < 1 := Real.rpow_lt_one_of_one_lt_of_neg hD (by norm_num)
  have hv : 0 < (G.degree v : ℝ) := by linarith only [hD, (hdeg v).1]
  have hh := hS v
  simp [h, abs_of_pos hv] at hh
  linarith only [hh, mul_lt_mul_of_pos_right he hv]

#print axioms row_round_exists
#print axioms row_round
end Erdos585.Common
