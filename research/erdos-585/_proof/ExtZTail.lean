/- Apache-2.0. Ambient row version of BadTail.lean. The row size is independent of
   the graph degree used by the sampling probabilities. -/
import ExtraBase
import CubeSample
import RowTail

namespace Erdos585.Extra
open Energy Finset SimpleGraph
open Common (cube_cancel independent_moment invRate inv_bounds)

private lemma tail_scales {D d : ℝ} (hd : (2:ℝ)^2000 ≤ D) (hl : D/3 ≤ d) :
    let δ := D^(-(1:ℝ)/16)
    let m := 8*(⌈16/δ⌉₊ + 1)
    3/D ≤ δ/8 ∧
      (16*(↑(2*m):ℝ)*3^2*d)^(2*m) * D^m ≤ (δ/8*d)^(2*(2*m)) := by
  intro δ m
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  let t := D^((1:ℝ)/16)
  have ht : (2:ℝ)^100 ≤ t := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hd
      (show (0:ℝ) ≤ 1/16 by norm_num))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    norm_num
  have ht₁ : 1 ≤ t := le_trans (by norm_num) ht
  have ht₀ := zero_lt_one.trans_le ht₁
  have hδ : δ = 1/t := by rw [show δ = D^(-(1:ℝ)/16) from rfl, neg_div,
    Real.rpow_neg hp.le, one_div t]
  have htD : t^16 = D := by
    unfold t
    rw [← Real.rpow_mul_natCast hp.le]; norm_num
  have h₁₅ : 24 ≤ t^15 := le_trans (le_trans (by norm_num) ht)
    (by simpa using (pow_le_pow_right₀ ht₁ (by decide : 1 ≤ 15)))
  constructor
  · rw [hδ,div_le_div_iff₀ hp (by norm_num),one_div, inv_mul_eq_div, le_div_iff₀ ht₀, ← htD]
    linarith only [mul_le_mul_of_nonneg_right h₁₅ ht₀.le]
  have hn : 16/δ = 16*t := by rw [hδ,one_div t,div_inv_eq_mul]
  have hm : (↑(2*m):ℝ) ≤ 288*t := by
    have h : 0 ≤ 16/δ := by rw [hn]; positivity
    have h' := Nat.ceil_lt_add_one h
    rw [hn] at h'
    unfold m
    rw [hn]
    push_cast
    linarith only [h', ht₁]
  have h₅ : 16 * 288 * 3^2 * 64 * 3 ≤ t^5 := le_trans (le_trans (by norm_num) ht)
    (by simpa using (pow_le_pow_right₀ ht₁ (by decide : 1 ≤ 5)))
  have hdp : 0 < d := lt_of_lt_of_le (by positivity) hl
  have ha : 16*(↑(2*m):ℝ)*3^2*d * t^8 ≤ (δ/8*d)^2 := by
    rw [hδ]
    have hl' : 16*288*3^2 * t^11 ≤ d / 64 := by
      linarith only [mul_le_mul_of_nonneg_right h₅ (show 0 ≤ t^11 by positivity),
        htD, hl]
    field_simp
    linarith only [mul_le_mul_of_nonneg_right hm (show 0 ≤ t^10 by positivity),hl']
  have hlp := pow_le_pow_left₀ (by positivity) ha (2*m)
  rw [mul_pow, ← pow_mul t, show (8:ℕ)*(2*m) = 16*m by omega, pow_mul t, htD, ← pow_mul] at hlp
  exact hlp

variable {V R : Type*} [DecidableEq V] [Fintype V] [DecidableEq R] [Fintype R]

theorem row_tail (G : SimpleGraph V) [DecidableRel G.Adj] {D:ℝ} (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (N : R → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D) {n : ℕ}
    (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/D| ≤ 1/D) (v : R) :
    (∑ w, bit (badRows N (invRate G D) (X w) (D^(-(1:ℝ)/16))) v)
      ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D^(8*(⌈16/D^(-(1:ℝ)/16)⌉₊+1)) := by
  let W := (V × Fin n) → Bool
  let size := (Fintype.card W:ℝ)
  let S := N v
  let d := (#(N v):ℝ)
  let δ := D^(-(1:ℝ)/16)
  let m := 8*(⌈16/δ⌉₊+1)
  let q := invRate G D
  let r (i : V) := (∑ w, bit (X w) i)/size
  let a (i : V) (w : W) := (bit (X w) i - r i)*q i
  let b (w : W) := badRows N q (X w) δ
  have hN : 0 < size := by unfold size W; positivity
  have hs : (S.card:ℝ) = d := rfl
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hδ : 0 < δ := Real.rpow_pos_of_pos hD _
  have hdp : 0 < d := lt_of_lt_of_le (by positivity) (hrow v).1
  obtain ⟨hsmall,hscale⟩ := tail_scales hd (hrow v).1
  have hq (i : V) : 0 ≤ q i ∧ q i ≤ 3 := (inv_bounds G hd hdeg i).2
  have hb (i : V) (w : W) : 0 ≤ bit (X w) i ∧ bit (X w) i ≤ 1 := by
    unfold bit; split <;> norm_num
  have hr (i : V) : 0 ≤ r i ∧ r i ≤ 1 := by
    unfold r
    refine ⟨div_nonneg (sum_nonneg fun _ _ => (hb _ _).1) hN.le,?_⟩
    rw [div_le_iff₀ hN, one_mul]
    apply le_trans (sum_le_sum (s := univ) (fun w _ => (hb i w).2))
    simp [size,W]
  have ha (i : V) (_ : i∈S) (w : W) : |a i w| ≤ 3 := by
    unfold a
    rw [abs_mul,abs_of_nonneg (hq i).1]
    have hh : |bit (X w) i-r i| ≤ 1 := by
      rw [abs_le]
      constructor <;> linarith only [(hr i).1,(hr i).2,(hb i w).1,(hb i w).2]
    exact (mul_le_of_le_one_left (hq i).1 hh).trans (hq i).2
  have ha' (i : V) (w w' : W) (h : ∀ j, w (i,j) = w' (i,j)) :
      a i w = a i w' := by unfold a; rw [hx w w' i h]
  have hc (i : V) (_ : i∈S) (k : ℕ) :
      (∑ w, a i w * (∑ j∈S.erase i, a j w)^k) = 0 := by
    have hzero : ∑ w, a i w = 0 := by
      unfold a
      rw [← sum_mul,sum_sub_distrib,sum_const,card_univ,nsmul_eq_mul]
      change ((∑ w, bit (X w) i) - size * ((∑ w, bit (X w) i)/size))*q i = 0
      rw [mul_div_cancel₀ _ hN.ne',sub_self,zero_mul]
    have he := cube_cancel i (a i) (fun w => (∑ j∈S.erase i, a j w)^k) (ha' i)
      (fun w w' h => congrArg (· ^ k) (sum_congr rfl fun j hj =>
        ha' j w w' (h j (mem_erase.mp hj).1)))
    rw [hzero, zero_div, zero_mul] at he
    exact he
  have hint (i : V) : |r i*q i - 1| ≤ δ/8 := by
    have hpos := (inv_bounds G hd hdeg i).1.1
    have hq' : (G.degree i:ℝ)/D * q i = 1 := mul_one_div_cancel hpos.ne'
    rw [← hq',← sub_mul,abs_mul,abs_of_nonneg (hq i).1]
    apply le_trans (mul_le_mul (hm i) (hq i).2 (hq i).1 (by positivity))
    simpa only [one_div, show D⁻¹ * 3 = 3 / D by ring] using hsmall
  have herr : |∑ i∈S, (r i*q i - 1)| ≤ δ/8 * d := by
    apply (abs_sum_le_sum_abs _ _).trans
    apply (sum_le_sum fun i _ => hint i).trans
    rw [sum_const,nsmul_eq_mul,hs,mul_comm]
  have hh (w : W) (_ : w∈univ) :
      bit (b w) v * (δ/8*d)^(2*(2*m)) ≤ (∑ i∈S, a i w)^(2*(2*m)) := by
    by_cases hw : v ∈ b w
    · rw [show bit (b w) v = 1 from ite_eq_left hw,one_mul]
      rw [← (even_two_mul (2*m)).pow_abs (∑ i∈S, a i w)]
      apply pow_le_pow_left₀ (by positivity)
      have hw' : δ/4 * (S.card:ℝ) < |∑ i∈S, (bit (X w) i * q i - 1)| :=
        (mem_filter.mp hw).2
      have hid : (∑ i∈S, (bit (X w) i * q i - 1)) =
          (∑ i∈S, a i w) + (∑ i∈S, (r i*q i - 1)) := by
        rw [← sum_add_distrib]
        apply sum_congr rfl
        intro i _
        unfold a
        ring
      rw [hid,hs] at hw'
      linarith only [hw'.trans_le (abs_add_le _ _),herr]
    · rw [show bit (b w) v = 0 from ite_eq_right hw,zero_mul]
      exact (even_two_mul _).pow_nonneg _
  have hmom := independent_moment a S 3 (by norm_num) ha hc (2*m)
  rw [hs] at hmom
  have hcount := (sum_le_sum hh).trans hmom
  rw [← sum_mul] at hcount
  change (∑ w : W, bit (b w) v) ≤ size / D^m
  rw [le_div_iff₀ (by positivity)]
  apply le_of_mul_le_mul_right _ (show 0 < (δ/8*d)^(2*(2*m)) by positivity)
  rw [mul_right_comm]
  apply (mul_le_mul_of_nonneg_right hcount (by positivity : 0 ≤ D^m)).trans
  rw [mul_assoc]
  exact mul_le_mul_of_nonneg_left hscale hN.le

#print axioms row_tail

end Erdos585.Extra

