/- Apache-2.0. Uniform inverse-probability neighborhood discrepancy.
The eighth moment suffices for the finite local lemma. -/
import State
import LocalLemma

namespace Erdos585.Common
open Rademacher Finset SimpleGraph
universe u

private lemma row_rate {D d : ℝ} (hd : (2:ℝ)^2000 ≤ D) (hl : D/3 ≤ d) :
    8 * D^2 * (72*D)^4 ≤ ((D^(-(1:ℝ)/16)/2) * d)^8 := by
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hp := zero_lt_one.trans_le h1
  have hc : 8*72^4*6^8 ≤ D := by
    apply le_trans _ hd
    exact le_trans (by norm_num : (8:ℝ)*72^4*6^8 ≤ 2^60)
      (pow_le_pow_right₀ (by norm_num) (by decide))
  have hq : D^((7:ℝ)/8) / 6 ≤ (D^(-(1:ℝ)/16)/2)*d := by
    rw [show (7:ℝ)/8 = -1/8 + 1 by norm_num,Real.rpow_add hp,Real.rpow_one]
    have hm := Real.rpow_le_rpow_of_exponent_le h1 (by norm_num : -(1:ℝ)/8 ≤ -1/16)
    linarith only [mul_le_mul_of_nonneg_right hm hp.le,
      mul_le_mul_of_nonneg_left hl (Real.rpow_pos_of_pos hp (-(1:ℝ)/16)).le]
  apply le_trans _ (pow_le_pow_left₀ (by positivity) hq 8)
  rw [div_pow, ← Real.rpow_mul_natCast hp.le,show (7:ℝ)/8 * ↑(8:ℕ) = ↑(7:ℕ) by norm_num,
    Real.rpow_natCast, le_div_iff₀ (by norm_num)]
  linarith only [mul_le_mul_of_nonneg_right hc (show 0 ≤ D^6 by positivity)]

variable {V : Type u} [Fintype V] [DecidableEq V]

private lemma row_rare {D d : ℝ} (hd : (2:ℝ)^2000 ≤ D) (hl : D/3 ≤ d)
    (a : V → ℝ) (ha : ∑ i, (a i)^2 ≤ 9 * D) (s : Finset (V → Bool))
    (hs : ∀ w∈s, (D^(-(1:ℝ)/16)/2)*d ≤ |∑ i, sgn w i * a i|) :
    8*D^2*(s.card:ℝ) ≤ (Fintype.card (V → Bool):ℝ) := by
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
  exact le_trans (le_of_eq (by ring : 8 * D^2 * (s.card:ℝ) * (72*D)^4 =
      (s.card:ℝ) * (8 * D^2 * (72*D)^4)))
    (mul_le_mul_of_nonneg_left (row_rate hd hl) (Nat.cast_nonneg _))

/-- Uniform signs on a prescribed set of vertices. Every weighted neighborhood
sum is small, with no dependence on the total number of vertices. -/
theorem row_sign (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v : ℝ) ∧ (G.degree v : ℝ) ≤ D) :
    let p := fun v => (G.degree v:ℝ)/D
    ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i∈U, |σ i|=1) ∧ (∀ i, i∉U → σ i=0) ∧
      ∀ v, |∑ i∈G.neighborFinset v, σ i * (1/p i)| ≤ (D^(-(1:ℝ)/16)/2)*(G.degree v:ℝ) := by
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  intro p U
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  let f (w : V → Bool) (i : V) : ℝ := if i ∈ U then sgn w i else 0
  let X (v : V) (w : V → Bool) := ∑ i∈G.neighborFinset v, f w i * (1/p i)
  let t (v : V) := (D^(-(1:ℝ)/16)/2)*(G.degree v:ℝ)
  let bad (v : V) := univ.filter fun w => t v < |X v w|
  have hloc : ∀ v w z, (∀ i ∈ G.neighborFinset v, w i = z i) → (w ∈ bad v ↔ z ∈ bad v) := by
    intro v w z hw
    have he : X v w = X v z := by
      apply sum_congr rfl
      intro i hi
      simp only [f,sgn,hw i hi]
    simp [bad,he]
  have hrare (v : V) : 8*D^2*((bad v).card:ℝ) ≤ (Fintype.card (V → Bool):ℝ) := by
    let a (i : V) := if i∈G.neighborFinset v then (if i∈U then 1/p i else 0) else 0
    have he (w : V → Bool) : (∑ i, sgn w i * a i) = X v w := by
      have h : (∑ i, sgn w i * a i) = ∑ i ∈ G.neighborFinset v, sgn w i * a i := by
        symm
        apply sum_subset (subset_univ _)
        intro i _ hi
        simp [a,hi,-mem_neighborFinset]
      rw [h]
      apply sum_congr rfl
      intro i hi
      by_cases hu : i ∈ U <;> simp [a,f,hi,hu,-mem_neighborFinset]
    apply row_rare hd (hdeg v).1 a _ (bad v)
    · intro w hw
      rw [he]
      exact (mem_filter.mp hw).2.le
    · have h : (∑ i, (a i)^2) = ∑ i ∈ G.neighborFinset v, (a i)^2 := by
        symm
        apply sum_subset (subset_univ _)
        intro i _ hi
        simp [a,hi,-mem_neighborFinset]
      rw [h]
      calc
        _ ≤ ∑ _i∈G.neighborFinset v, (9:ℝ) := by
          apply sum_le_sum
          intro i hi
          by_cases hu : i ∈ U
          · have hp' : 1/3 ≤ p i := (le_div_iff₀ hp).mpr (by linarith only [(hdeg i).1])
            have hpos : 0 < p i := lt_of_lt_of_le (by norm_num) hp'
            have hh : 1/p i ≤ 3 := (div_le_iff₀ hpos).mpr (by linarith only [hp'])
            simp only [a,ite_eq_left hi,ite_eq_left hu]
            exact (pow_le_pow_left₀ (by positivity) hh 2).trans (by norm_num)
          · simp [a,hu]
        _ ≤ _ := by
          rw [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree,mul_comm]
          exact mul_le_mul_of_nonneg_left (hdeg v).2 (by norm_num)
  obtain ⟨w,hw⟩ := local_cube G h1 (fun v => (hdeg v).2) bad hloc hrare
  refine ⟨f w,?_,fun i hi => by simp [f,hi],?_⟩
  · intro i hi
    cases h : w i <;> simp [f,hi,sgn,h]
  · intro v
    exact le_of_not_gt fun hh => hw v (mem_filter.mpr ⟨mem_univ _,hh⟩)

#print axioms row_sign
end Erdos585.Common
