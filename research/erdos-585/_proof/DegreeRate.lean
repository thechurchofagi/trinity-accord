/- Apache-2.0. Degree parameters for a uniform spectral and cut error target. -/
import SignPattern
import Mathlib.Analysis.SpecialFunctions.Pow.Real

namespace Erdos585.Bands
noncomputable section

private lemma count_bucket (q : ℕ) : 2 * (64 * (2^q)^4 + 1)^2 ≤ (2:ℕ)^(8*q+16) := by
  have hl : 1 ≤ ((2:ℕ)^q)^4 := by exact Nat.one_le_of_lt (by positivity)
  have hh : 64 * (2^q)^4 + 1 ≤ 65 * ((2:ℕ)^q)^4 := by omega
  apply (Nat.mul_le_mul_left 2 (Nat.pow_le_pow_left hh 2)).trans
  rw [pow_add, Nat.mul_comm 8 q, pow_mul]
  calc
    2 * (65 * ((2:ℕ)^q)^4)^2 = 8450 * (2^q)^8 := by ring
    _ ≤ 2^16 * (2^q)^8 := Nat.mul_le_mul_right _ (by decide)
    _ = _ := by rw [mul_comm]

private lemma cut_rate (L D : ℝ) (hL : 80000 ≤ L) (hD : 0 < D)
    (ht : D ≤ (2*L)^4) : 100 * (2/L) ≤ D^(-(1:ℝ)/20) := by
  have hl : 0 < L := by linarith
  have ha : 1 ≤ L / 200 := by linarith
  have hb : 2*L ≤ (L/200)^2 := by
    linarith only [mul_le_mul_of_nonneg_right hL hl.le]
  have hc : D ≤ (L/200)^20 := by
    apply ht.trans
    apply (pow_le_pow_left₀ (by positivity) hb 4).trans
    rw [← pow_mul]
    exact pow_le_pow_right₀ ha (by decide)
  have hh : D ^ (1/20:ℝ) ≤ L / 200 := by
    apply (Real.rpow_le_rpow hD.le hc (by norm_num : (0:ℝ) ≤ 1/20)).trans_eq
    rw [← Real.rpow_natCast_mul (by positivity)]
    norm_num
  rw [neg_div, Real.rpow_neg hD.le, le_inv_comm₀ (by positivity) (by positivity)]
  exact hh.trans_eq (show L/200 = (100*(2/L))⁻¹ by field_simp; norm_num)

private lemma dyadic (D B : ℝ) (hb : 1 ≤ B) (hD : (2*B)^4 ≤ D) :
    ∃ q : ℕ, B ≤ (2:ℝ)^q ∧ ((2:ℝ)^q)^4 ≤ D ∧ D ≤ (2*(2:ℝ)^q)^4 := by
  have hd : 1 ≤ D := (one_le_pow₀ (show (1:ℝ) ≤ 2*B by linarith)).trans hD
  obtain ⟨q,hq,hq'⟩ := exists_nat_pow_near hd (by norm_num : (1:ℝ) < 2^4)
  rw [← pow_mul, Nat.mul_comm 4 q, pow_mul] at hq
  rw [← pow_mul, Nat.mul_comm 4 (q+1), pow_mul, pow_succ' _ q] at hq'
  refine ⟨q,?_,hq,hq'.le⟩
  have hh := (pow_le_pow_iff_left₀ (show 0 ≤ 2*B by linarith)
    (show 0 ≤ 2*(2:ℝ)^q by positivity) (by decide : 4 ≠ 0)).mp (hD.trans hq'.le)
  exact le_of_mul_le_mul_left hh (by norm_num)

theorem degree_rate {ε : ℝ} (he : 0 < ε) :
    ∃ M : ℝ, 4 ≤ M ∧ ∀ D r : ℝ, 1 ≤ r → M*r ≤ D →
    ∃ (q N t : ℕ) (β ξ α R : ℝ),
      0 < β ∧ β ≤ 1 ∧ 0 ≤ ξ ∧ 0 < α ∧ 1 ≤ R ∧ 4*D ≤ (N:ℝ) ∧
      (4*r*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2 ∧
      32*(↑(2*2^q:ℕ):ℝ) ≤ β^2*(D/4) ∧ 4*r*(4*D) ≤ α^2 ∧
      6*(4*α*R^2/(D/4))+1/R ≤ 2*ξ ∧ 0<t ∧ 2*(N+1)^2 ≤ 2^t ∧
      16*(t:ℝ)*(↑(2*2^q:ℕ):ℝ)*(4*D) ≤ α^2 ∧ 1/(2:ℝ)^q+3/(D/4) ≤ β ∧
      4*β+8*ξ ≤ ε ∧ 100*β ≤ D^(-(1:ℝ)/20) := by
  let ξ := ε/16
  have hx : 0 < ξ := by unfold ξ; positivity
  let R := max 1 (1/ξ)
  have hR : 1 ≤ R := le_max_left _ _
  have hRp : 0 < R := zero_lt_one.trans_le hR
  have hRx : 1/R ≤ ξ := by
    rw [div_le_iff₀ hRp, mul_comm]
    exact (div_le_iff₀ hx).mp (le_max_right (1:ℝ) (1/ξ))
  let Q := 96*R^3
  have hQ : 0 < Q := by unfold Q; positivity
  let B := 100000 + 16/ε + 3072*Q^2
  have hB : 100000 ≤ B := by
    unfold B
    exact le_trans (le_add_of_nonneg_right (by positivity)) (le_add_of_nonneg_right (by positivity))
  have hBQ : 3072*Q^2 ≤ B := by unfold B; exact le_add_of_nonneg_left (by positivity)
  have hBe : 16/ε ≤ B := by unfold B; linarith only [sq_nonneg Q]
  have hMB : B ≤ (2*B)^4 := by
    apply (show B ≤ 2*B by linarith).trans
    exact le_self_pow₀ (by linarith) (by decide)
  refine ⟨(2*B)^4, by linarith only [hMB,hB], ?_⟩
  intro D r hr hdr
  have hr' : 0 < r := zero_lt_one.trans_le hr
  have hm : (2*B)^4 ≤ D := (le_mul_of_one_le_right (by positivity) hr).trans hdr
  have hD : 0 < D := by linarith only [hMB,hB,hm]
  obtain ⟨q,hL,hlo,hhi⟩ := dyadic D B (by linarith only [hB]) hm
  let L := (2:ℝ)^q
  have hlarge : 100000 ≤ L := hB.trans hL
  have hl : 0 < L := by positivity
  have hL1 : 1 ≤ L := by linarith only [hlarge]
  have hcalc : 64*L^3 ≤ D := by
    apply le_trans _ hlo
    change 64*L^3 ≤ L^4
    rw [pow_succ' L 3]
    exact mul_le_mul_of_nonneg_right (by linarith only [hlarge]) (by positivity)
  let N := 64 * ((2:ℕ)^q)^4
  let t := 8*q+16
  have ht : (t:ℝ) ≤ 24*L := by
    have hq : (q:ℝ) ≤ L := by unfold L; exact_mod_cast (Nat.lt_two_pow_self (n:=q)).le
    unfold t
    push_cast
    linarith only [hq,hL1]
  have ht' : (↑(2*2^q:ℕ):ℝ) = 2 * L := by simp [L]
  refine ⟨q,N,t,2/L,ξ,D/Q,R,by positivity,?_,hx.le,by positivity,hR,?_,?_,?_,?_,?_,
    by unfold t; omega, count_bucket q,?_,?_,?_, cut_rate L D (by linarith only [hlarge]) hD hhi⟩
  · rw [div_le_iff₀ hl]
    linarith only [hlarge]
  · unfold N
    push_cast
    linarith only [hhi]
  · have hh : 65536*r ≤ D :=
      (mul_le_mul_of_nonneg_right (by linarith only [hMB,hB] : 65536 ≤ (2*B)^4) hr'.le).trans hdr
    field_simp
    linarith only [hh]
  · rw [ht']
    field_simp
    linarith only [hcalc]
  · have hh : (16*Q^2)*r ≤ D :=
      (mul_le_mul_of_nonneg_right
        ((show 16*Q^2 ≤ 3072*Q^2 by linarith only [sq_nonneg Q]).trans (hBQ.trans hMB)) hr'.le).trans hdr
    field_simp
    linarith only [hh]
  · rw [show 6*(4*(D/Q)*R^2/(D/4))+1/R = 2*(1/R) by unfold Q; field_simp; ring]
    exact mul_le_mul_of_nonneg_left hRx (by norm_num)
  · rw [ht']
    have hh : 3072*L^2*Q^2 ≤ D := by
      apply le_trans _ hlo
      calc
        _ = (3072*Q^2) * L^2 := by ring
        _ ≤ L * L^2 := mul_le_mul_of_nonneg_right (hBQ.trans hL) (sq_nonneg _)
        _ = L^3 := by ring
        _ ≤ L^4 := pow_le_pow_right₀ hL1 (by decide)
    have hh' := mul_le_mul_of_nonneg_right ht (show 0 ≤ L*Q^2 by positivity)
    field_simp
    linarith only [hh,hh']
  · have hm' : 12*L ≤ D := by
      have hh : L ≤ L^3 := le_self_pow₀ hL1 (by decide)
      linarith only [hh,hl,hcalc]
    change 1/L + 3/(D/4) ≤ 2/L
    field_simp
    linarith only [hm']
  · have hh := (div_le_iff₀ he).mp (show 16/ε ≤ L from hBe.trans hL)
    unfold ξ
    field_simp
    linarith only [hh]

#print axioms degree_rate
end
end Erdos585.Bands
