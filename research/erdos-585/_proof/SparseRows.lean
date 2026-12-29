/- Apache-2.0. Simultaneously thin the neighborhoods of an almost-regular graph. -/
import RowSign

namespace Erdos585.Common
open Finset SimpleGraph

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Repeatedly keep the positive half of a signing. Each step halves
the previous error and adds at most half the original discrepancy. -/
private theorem thin_rows (N : V → Finset V) (q B : V → ℝ)
    (hs : ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i ∈ U, |σ i| = 1) ∧ (∀ i, i ∉ U → σ i = 0) ∧
      ∀ v, |∑ i ∈ N v, σ i * q i| ≤ B v) (m : ℕ) :
    ∃ Z : Finset V, ∀ v, |(∑ i ∈ (N v).filter (· ∈ Z), q i) -
      (1/(2:ℝ)^m) * ∑ i ∈ N v, q i| ≤ B v := by
  classical
  induction m with
  | zero =>
    obtain ⟨σ, _, _, hh⟩ := hs univ
    refine ⟨univ, fun v => ?_⟩
    simpa using (abs_nonneg _).trans (hh v)
  | succ m ih =>
    obtain ⟨U, hU⟩ := ih
    obtain ⟨σ, ho, hz, hh⟩ := hs U
    let Z := U.filter fun i => σ i = 1
    refine ⟨Z, fun v => ?_⟩
    have he : (∑ i ∈ N v, σ i * q i) = 2 * (∑ i ∈ (N v).filter (· ∈ Z), q i) -
        ∑ i ∈ (N v).filter (· ∈ U), q i := by
      rw [sum_filter, sum_filter, mul_sum, ← sum_sub_distrib]
      apply sum_congr rfl
      intro i _
      by_cases hi : i ∈ U
      · rcases (abs_eq (by norm_num : (0:ℝ) ≤ 1)).mp (ho i hi) with h | h <;>
          norm_num [Z, hi, h]
        ring
      · simp [Z, hi, hz i hi]
    have h₁ := hh v
    rw [he, abs_le] at h₁
    have h₂ := abs_le.mp (hU v)
    rw [pow_succ, ← div_div, abs_le]
    constructor <;> linarith only [h₁.1, h₁.2, h₂.1, h₂.2]

private lemma choose_fraction {L : ℝ} (hl : 0 < L) (hu : L ≤ 1/8) :
    ∃ m : ℕ, 5*L ≤ 1/(2:ℝ)^m ∧ 1/(2:ℝ)^m ≤ 10*L := by
  have hp : 0 < 5*L := by positivity
  have h : 1 ≤ 1/(5*L) := (le_div_iff₀ hp).mpr (by linarith)
  obtain ⟨m, hm, hn⟩ := exists_nat_pow_near h (by norm_num : (1:ℝ) < 2)
  rw [le_div_iff₀ hp] at hm
  rw [div_lt_iff₀ hp, pow_succ] at hn
  exact ⟨m, (le_div_iff₀ (by positivity)).mpr (by linarith only [hm]),
    (div_le_iff₀ (by positivity)).mpr (by linarith only [hn])⟩

omit [Fintype V] [DecidableEq V] in
private lemma weighted_count (q : V → ℝ) (hq : ∀ i, 3/2 ≤ q i ∧ q i ≤ 3) (F : Finset V) :
    3/2 * (F.card:ℝ) ≤ ∑ i ∈ F, q i ∧ ∑ i ∈ F, q i ≤ 3 * (F.card:ℝ) := by
  have hl := sum_le_sum (s := F) fun i _ => (hq i).1
  have hu := sum_le_sum (s := F) fun i _ => (hq i).2
  rw [sum_const, nsmul_eq_mul, mul_comm] at hl
  rw [sum_const, nsmul_eq_mul, mul_comm] at hu
  exact ⟨hl, hu⟩

/-- There is a vertex set meeting every neighborhood in between
two and thirty-two times the target proportion D^(-1/24). -/
theorem sparse_rows (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^3000 ≤ D)
    (hdeg : ∀ v, |(G.degree v:ℝ) - D| ≤ D^(-(1:ℝ)/24)/2 * D) :
    ∃ Z : Finset V, ∀ v,
      (2*D^(-(1:ℝ)/24)) * (G.degree v:ℝ) ≤
        (↑((G.neighborFinset v).filter (· ∈ Z)).card:ℝ) ∧
      (↑((G.neighborFinset v).filter (· ∈ Z)).card:ℝ) ≤
        (32*D^(-(1:ℝ)/24)) * (G.degree v:ℝ) := by
  let L := D^(-(1:ℝ)/24)
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hp := zero_lt_one.trans_le h1
  have hl : 0 < L := Real.rpow_pos_of_pos hp _
  have hu : L ≤ 1/8 := by
    have hb : (2:ℝ)^72 ≤ D :=
      (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 72 ≤ 3000)).trans hd
    unfold L
    rw [neg_div, Real.rpow_neg hp.le, ← one_div]
    apply one_div_le_one_div_of_le (by norm_num)
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hb (by norm_num : (0:ℝ) ≤ 1/24))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    norm_num
  have hbounds (v : V) : 2*D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ 4*D/3 := by
    have hv : |(G.degree v:ℝ) - D| ≤ L/2 * D := hdeg v
    constructor <;> linarith only [(abs_le.mp hv).1, (abs_le.mp hv).2,
      mul_le_mul_of_nonneg_right hu hp.le, hp]
  have hlarge : (2:ℝ)^2000 ≤ 2*D :=
    (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 2000 ≤ 3000)).trans
      (hd.trans (by linarith only [hp]))
  have hg (v : V) : 2*D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ 2*D :=
    ⟨(hbounds v).1, (hbounds v).2.trans (by linarith only [hp])⟩
  let q (i : V) := 1 / ((G.degree i:ℝ) / (2*D))
  have hq (i : V) : 3/2 ≤ q i ∧ q i ≤ 3 := by
    have hi : 0 < (G.degree i:ℝ) := lt_of_lt_of_le (by positivity) (hbounds i).1
    unfold q
    rw [div_div_eq_mul_div, one_mul, le_div_iff₀ hi, div_le_iff₀ hi]
    constructor <;> linarith only [(hbounds i).1, (hbounds i).2]
  have he : (2*D)^(-(1:ℝ)/16) ≤ L :=
    (Real.rpow_le_rpow_of_nonpos hp (by linarith only [hp] : D ≤ 2*D)
      (by norm_num : -(1:ℝ)/16 ≤ 0)).trans
      (Real.rpow_le_rpow_of_exponent_le h1 (by norm_num))
  obtain ⟨m, hm, hm'⟩ := choose_fraction hl hu
  obtain ⟨Z, hZ⟩ := thin_rows (fun v => G.neighborFinset v) q
    (fun v => (2*D)^(-(1:ℝ)/16)/2 * (G.degree v:ℝ)) (row_sign G hlarge hg) m
  refine ⟨Z, fun v => ?_⟩
  have hs := weighted_count q hq (G.neighborFinset v)
  rw [card_neighborFinset_eq_degree] at hs
  have hz := weighted_count q hq ((G.neighborFinset v).filter (· ∈ Z))
  have hh := abs_le.mp (hZ v)
  have hlow := mul_le_mul hm hs.1 (by positivity) (by positivity)
  have hhigh := mul_le_mul hm' hs.2 ((show 0 ≤ 3/2 * (G.degree v : ℝ) by positivity).trans hs.1)
    (by positivity)
  have hE := mul_le_mul_of_nonneg_right he (Nat.cast_nonneg (G.degree v))
  have hL := mul_nonneg hl.le (Nat.cast_nonneg (G.degree v))
  change (2*L) * _ ≤ _ ∧ _ ≤ (32*L) * _
  constructor <;> linarith only [hh.1, hh.2, hz.1, hz.2, hlow, hhigh, hE, hL]

#print axioms sparse_rows
end Erdos585.Common
