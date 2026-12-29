/- Apache-2.0. Convert sampled neighbor rows into symmetric fractional edge weights. -/
import InduceCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph

private lemma row_error_small {D : ℝ} (hd : (2:ℝ)^2000 ≤ D) :
    D^(-(1:ℝ)/16) ≤ 1/4 := by
  have hl : (2:ℝ)^32 ≤ D :=
    (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 32 ≤ 2000)).trans hd
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hl
  rw [neg_div, Real.rpow_neg hD.le, ← one_div]
  apply one_div_le_one_div_of_le (by norm_num)
  apply le_trans _ (Real.rpow_le_rpow (by positivity) hl (by norm_num : (0:ℝ) ≤ 1/16))
  rw [← Real.rpow_natCast_mul (by norm_num)]
  norm_num

/-- A sampled inverse-probability row controls the induced degree.
Multiplication by the inverse probability at the other endpoint gives
symmetric weights whose row sums approximate D/16. -/
theorem sample_rows {V : Type*} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v : ℝ) ∧ (G.degree v : ℝ) ≤ D)
    (hrow : let p := fun v => (G.degree v : ℝ) / D
            ∀ v, |(∑ u ∈ (G.neighborFinset v).filter (· ∈ S), 1/p u) - (G.degree v : ℝ)| ≤
              D^(-(1:ℝ)/16) * (G.degree v : ℝ)) :
    let J := G.induce (↑S : Set V)
    (∀ v : ↥S, D/12 ≤ (J.degree v : ℝ) ∧ (J.degree v : ℝ) ≤ D) ∧
    ∃ w : Sym2 ↥S → ℝ, (∀ i ∈ J.edgeFinset, 1/16 ≤ w i ∧ w i ≤ 9/16) ∧
      ∀ v, |(∑ u ∈ J.neighborFinset v, w s(v,u)) - D/16| ≤ D^(-(1:ℝ)/16) * (D/16) := by
  intro J
  let q (v : V) : ℝ := 1 / ((G.degree v : ℝ) / D)
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hq (v : V) : 1 ≤ q v ∧ q v ≤ 3 := by
    have hp : 0 < (G.degree v : ℝ) := lt_of_lt_of_le (by positivity) (hdeg v).1
    unfold q
    rw [div_div_eq_mul_div, one_mul, le_div_iff₀ hp, div_le_iff₀ hp]
    constructor <;> linarith only [(hdeg v).1, (hdeg v).2]
  have hqp (v : V) : 0 ≤ q v := zero_le_one.trans (hq v).1
  let e : ↥S ↪ V := Function.Embedding.subtype (· ∈ S)
  have hmap (v : ↥S) :
      (J.neighborFinset v).map e = (G.neighborFinset v.val).filter (· ∈ S) := by
    ext u
    rw [mem_map, mem_filter]
    constructor
    · rintro ⟨z, hz, rfl⟩
      exact ⟨(G.mem_neighborFinset _ _).mpr ((J.mem_neighborFinset _ _).mp hz), z.property⟩
    · rintro ⟨hu, hm⟩
      exact ⟨⟨u,hm⟩, (J.mem_neighborFinset _ _).mpr ((G.mem_neighborFinset _ _).mp hu), rfl⟩
  have hs (v : ↥S) :
      |(∑ u ∈ J.neighborFinset v, q u.val) - (G.degree v.val : ℝ)| ≤
        D^(-(1:ℝ)/16) * (G.degree v.val : ℝ) := by
    have h := hrow v.val
    rw [← hmap, sum_map] at h
    exact h
  constructor
  · intro v
    constructor
    · have h₁ := (abs_le.mp ((hs v).trans
        (mul_le_mul_of_nonneg_right (row_error_small hd) (Nat.cast_nonneg _)))).1
      have h₂ : ∑ u ∈ J.neighborFinset v, q u.val ≤ 3 * (J.degree v:ℝ) := by
        calc
          _ ≤ ∑ _u ∈ J.neighborFinset v, (3:ℝ) := sum_le_sum fun u _ => (hq u.val).2
          _ = _ := by rw [sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree, mul_comm]
      linarith only [h₁, h₂, (hdeg v.val).1]
    · apply le_trans _ (hdeg v.val).2
      rw [← J.card_neighborFinset_eq_degree, ← G.card_neighborFinset_eq_degree, ← card_map e, hmap]
      exact Nat.cast_le.mpr (card_le_card (filter_subset _ _))
  · let w : Sym2 ↥S → ℝ := Sym2.lift
      ⟨fun v u => q v.val * q u.val / 16, fun v u => by dsimp; rw [mul_comm]⟩
    refine ⟨w, ?_, ?_⟩
    · intro i _
      induction i using Sym2.inductionOn with
      | mk v u =>
        change 1/16 ≤ q v.val * q u.val / 16 ∧ q v.val * q u.val / 16 ≤ 9/16
        have hlo := mul_le_mul (hq v.val).1 (hq u.val).1 zero_le_one (hqp _)
        have hhi := mul_le_mul (hq v.val).2 (hq u.val).2 (hqp _) (by norm_num)
        constructor <;> linarith only [hlo, hhi]
    · intro v
      have hp : 0 < (G.degree v.val : ℝ) := lt_of_lt_of_le (by positivity) (hdeg v.val).1
      have hscale : q v.val / 16 * (G.degree v.val : ℝ) = D/16 := by
        unfold q
        field_simp
      have he : (∑ u ∈ J.neighborFinset v, w s(v,u)) =
          q v.val / 16 * ∑ u ∈ J.neighborFinset v, q u.val := by
        rw [mul_sum]
        apply sum_congr rfl
        intro u _
        change q v.val * q u.val / 16 = _
        ring
      have hh := mul_le_mul_of_nonneg_left (hs v)
        (div_nonneg (hqp v.val) (by norm_num : (0:ℝ) ≤ 16))
      rw [← abs_of_nonneg (div_nonneg (hqp v.val) (by norm_num : (0:ℝ) ≤ 16)),
        ← abs_mul, abs_of_nonneg (div_nonneg (hqp v.val) (by norm_num : (0:ℝ) ≤ 16)),
        mul_sub, hscale, ← he, mul_left_comm, hscale] at hh
      exact hh

#print axioms sample_rows
end Erdos585.Common
