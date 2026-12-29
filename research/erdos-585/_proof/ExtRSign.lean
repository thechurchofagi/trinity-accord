/- Apache-2.0. Uniform inverse-probability neighborhood discrepancy.
The eighth moment suffices for the finite local lemma. -/
import ExtRCube

namespace Erdos585.Extra
open Common Rademacher Finset SimpleGraph
universe u

private lemma row_rate {D d : ℝ} (hd : (2:ℝ)^2000 ≤ D) (hl : D/3 ≤ d) :
    8 * D^3 * (72*D)^4 ≤ ((D^(-(1:ℝ)/16)/2) * d)^8 := by
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hp := zero_lt_one.trans_le h1
  have hc : 8*72^4*6^8 ≤ D^((1:ℝ)/2) := by
    apply le_of_pow_le_pow_left₀ (by decide : (2:ℕ) ≠ 0) (by positivity)
    rw [← Real.rpow_mul_natCast hp.le,show (1:ℝ)/2 * ↑(2:ℕ) = 1 by norm_num,Real.rpow_one]
    apply le_trans _ hd
    exact le_trans (by norm_num : ((8:ℝ)*72^4*6^8)^2 ≤ 2^120)
      (pow_le_pow_right₀ (by norm_num) (by decide))
  have hq : D^((15:ℝ)/16) / 6 ≤ (D^(-(1:ℝ)/16)/2)*d := by
    rw [show (15:ℝ)/16 = -1/16 + 1 by norm_num,Real.rpow_add hp,Real.rpow_one]
    linarith only [mul_le_mul_of_nonneg_left hl (Real.rpow_pos_of_pos hp (-(1:ℝ)/16)).le]
  apply le_trans _ (pow_le_pow_left₀ (by positivity) hq 8)
  rw [div_pow, ← Real.rpow_mul_natCast hp.le,
    show (15:ℝ)/16 * ↑(8:ℕ) = ↑(7:ℕ) + 1/2 by norm_num,
    Real.rpow_add hp,Real.rpow_natCast, le_div_iff₀ (by norm_num)]
  linarith only [mul_le_mul_of_nonneg_right hc (show 0 ≤ D^7 by positivity)]

variable {V : Type u} [Fintype V] [DecidableEq V]

private lemma row_rare {D d : ℝ} (hd : (2:ℝ)^2000 ≤ D) (hl : D/3 ≤ d)
    (a : V → ℝ) (ha : ∑ i, (a i)^2 ≤ 9 * D) (s : Finset (V → Bool))
    (hs : ∀ w∈s, (D^(-(1:ℝ)/16)/2)*d ≤ |∑ i, sgn w i * a i|) :
    8*D^3*(s.card:ℝ) ≤ (Fintype.card (V → Bool):ℝ) := by
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hl
  have hh : (s.card:ℝ) * ((D^(-(1:ℝ)/16)/2)*d)^8 ≤
      (Fintype.card (V → Bool):ℝ) * (72*D)^4 := by
    calc
      _ = ∑ _w ∈ s, ((D^(-(1:ℝ)/16)/2)*d)^8 := by rw [sum_const,nsmul_eq_mul]
      _ ≤ ∑ w ∈ s, (∑ i, sgn w i * a i)^8 := by
        apply sum_le_sum
        intro w hw
        have hk := pow_le_pow_left₀ (by positivity) (hs w hw) 8
        simpa only [(show Even 8 by decide).pow_abs] using hk
      _ ≤ ∑ w : V → Bool, (∑ i, sgn w i * a i)^8 :=
        sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => by positivity)
      _ ≤ _ := by
        apply (even_moment a 4).trans
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        have hn : 0 ≤ ∑ i, (a i)^2 := sum_nonneg fun _ _ => sq_nonneg _
        apply pow_le_pow_left₀ (by positivity)
        push_cast
        linarith only [ha]
  apply le_of_mul_le_mul_right _ (show 0 < (72*D)^4 by positivity)
  apply le_trans _ hh
  exact le_trans (le_of_eq (by ring : 8 * D^3 * (s.card:ℝ) * (72*D)^4 =
      (s.card:ℝ) * (8 * D^3 * (72*D)^4)))
    (mul_le_mul_of_nonneg_left (row_rate hd hl) (Nat.cast_nonneg _))

/-- Uniform signs on a prescribed set of vertices. Every weighted neighborhood
sum is small, with no dependence on the total number of vertices. -/
theorem row_sign {R : Type*} [Fintype R] [DecidableEq R] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (N : R → Finset V)
    (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (q : V → ℝ) (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3) :
    ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i∈U, |σ i|=1) ∧ (∀ i, i∉U → σ i=0) ∧
      ∀ v, |∑ i∈N v, σ i * q i| ≤ (D^(-(1:ℝ)/16)/2)*(#(N v):ℝ) := by
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  intro U
  let f (w : V → Bool) (i : V) : ℝ := if i ∈ U then sgn w i else 0
  let X (v : R) (w : V → Bool) := ∑ i∈N v, f w i * q i
  let t (v : R) := (D^(-(1:ℝ)/16)/2)*(#(N v):ℝ)
  let bad (v : R) := univ.filter fun w => t v < |X v w|
  have hloc : ∀ v w z, (∀ i ∈ N v, w i = z i) → (w ∈ bad v ↔ z ∈ bad v) := by
    intro v w z hw
    have he : X v w = X v z := by
      apply sum_congr rfl
      intro i hi
      simp only [f,sgn,hw i hi]
    simp [bad,he]
  have hrare (v : R) : 8*D^3*((bad v).card:ℝ) ≤ (Fintype.card (V → Bool):ℝ) := by
    let a (i : V) := if i∈N v then (if i∈U then q i else 0) else 0
    have he (w : V → Bool) : (∑ i, sgn w i * a i) = X v w := by
      have h : (∑ i, sgn w i * a i) = ∑ i ∈ N v, sgn w i * a i := by
        symm
        apply sum_subset (subset_univ _)
        intro i _ hi
        simp [a,hi]
      rw [h]
      apply sum_congr rfl
      intro i hi
      by_cases hu : i ∈ U <;> simp [a,f,hi,hu]
    apply row_rare hd (hrow v).1 a _ (bad v)
    · intro w hw
      rw [he]
      exact (mem_filter.mp hw).2.le
    · have h : (∑ i, (a i)^2) = ∑ i ∈ N v, (a i)^2 := by
        symm
        apply sum_subset (subset_univ _)
        intro i _ hi
        simp [a,hi]
      rw [h]
      calc
        _ ≤ ∑ _i∈N v, (9:ℝ) := by
          apply sum_le_sum
          intro i hi
          by_cases hu : i ∈ U
          · simp only [a,ite_eq_left hi,ite_eq_left hu]
            exact (pow_le_pow_left₀ (hq i).1 (hq i).2 2).trans (by norm_num)
          · simp [a,hu]
        _ ≤ _ := by
          rw [sum_const,nsmul_eq_mul,mul_comm]
          exact mul_le_mul_of_nonneg_left (hrow v).2 (by norm_num)
  obtain ⟨w,hw⟩ := local_cube h1 N (fun v => (hrow v).2) hcol bad hloc hrare
  refine ⟨f w,?_,fun i hi => by simp [f,hi],?_⟩
  · intro i hi
    cases h : w i <;> simp [f,hi,sgn,h]
  · intro v
    exact le_of_not_gt fun hh => hw v (mem_filter.mpr ⟨mem_univ _,hh⟩)

#print axioms row_sign
end Erdos585.Extra

