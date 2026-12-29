/- Apache-2.0. One round, checking every ambient row. -/
import ExtDegree
import ExtLift
namespace Erdos585.Extra
open Common Energy Finset SimpleGraph Bands
noncomputable section
variable {V R : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d ε : ℝ} {J : Finset V}

private lemma half_scalar {a n w : ℝ} (hd : 0 < d) (he : 0 ≤ ε) (he' : ε ≤ 1/8)
    (ha : (1-ε)*d ≤ a ∧ a ≤ (1+ε)*d)
    (hw : (1-ε)*a ≤ w ∧ w ≤ (1+ε)*a)
    (hn : (1-ε)*w ≤ 2*n ∧ 2*n ≤ (1+ε)*w) :
    (1-4*ε)*(d/2) ≤ n ∧ n ≤ (1+4*ε)*(d/2) := by
  have hl : 0 ≤ 1-ε := by linarith only [he']
  have hu : 0 ≤ 1+ε := by linarith only [he]
  have hlow := (mul_le_mul_of_nonneg_left
    ((mul_le_mul_of_nonneg_left ha.1 hl).trans hw.1) hl).trans hn.1
  have hhigh := hn.2.trans (mul_le_mul_of_nonneg_left
    (hw.2.trans (mul_le_mul_of_nonneg_left ha.2 hu)) hu)
  have hs : 3*ε+ε^2 ≤ 1 := by
    nlinarith only [he,he',mul_le_mul_of_nonneg_left he' he]
  have hb : ε^2 ≤ 1 := by linarith only [hs,he]
  constructor
  · linarith only [hlow,mul_le_mul_of_nonneg_right hb (mul_nonneg he hd.le),
      mul_nonneg (sq_nonneg ε) hd.le]
  · linarith only [hhigh,mul_le_mul_of_nonneg_right hs (mul_nonneg he hd.le)]

theorem half_rows (hd : 0 < d) (he : 0 ≤ ε) (he' : ε ≤ 1/8)
    (he'' : (2*d)^(-(1:ℝ)/16) ≤ ε)
    (hg : ∀ v, (1-ε)*d ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ (1+ε)*d)
    (N : Finset V) (hn : (1-ε)*d ≤ (#N:ℝ) ∧ (#N:ℝ) ≤ (1+ε)*d)
    (hj : |(∑ i ∈ N.filter (· ∈ J), invRate H (2*d) i) - (#N:ℝ)| ≤
      (2*d)^(-(1:ℝ)/16)*(#N:ℝ)) :
    (1-4*ε)*(d/2) ≤ (#(N ∩ J):ℝ) ∧ (#(N ∩ J):ℝ) ≤ (1+4*ε)*(d/2) := by
  let q (i : V) := 1 / ((H.degree i:ℝ)/(2*d))
  let S := N ∩ J
  have hq (i : V) : (1-ε)*q i ≤ 2 ∧ 2 ≤ (1+ε)*q i := by
    have hp : 0 < (H.degree i:ℝ) := lt_of_lt_of_le
      (mul_pos (by linarith only [he'] : 0 < 1-ε) hd) (hg i).1
    unfold q
    rw [div_div_eq_mul_div,one_mul,← mul_div_assoc,← mul_div_assoc,
      div_le_iff₀ hp,le_div_iff₀ hp]
    constructor <;> linarith only [(hg i).1,(hg i).2]
  refine half_scalar (w := ∑ i ∈ S, q i) hd he he' hn ?_ ?_
  · have hh := abs_le.mp (hj.trans (mul_le_mul_of_nonneg_right he''
      (Nat.cast_nonneg (α:=ℝ) (N.card))))
    rw [filter_mem_eq_inter] at hh
    change -(ε*N.card) ≤ (∑ i ∈ S, q i) - N.card ∧
      (∑ i ∈ S, q i) - N.card ≤ ε*N.card at hh
    constructor <;> linarith only [hh.1,hh.2]
  · have hl := sum_le_sum (s:=S) fun i _ => (hq i).1
    have hu := sum_le_sum (s:=S) fun i _ => (hq i).2
    rw [← mul_sum,sum_const,nsmul_eq_mul,mul_comm (S.card:ℝ)] at hl hu
    exact ⟨hl,hu⟩

theorem half_ambient (d C : ℝ) (hd : 2^2000 ≤ 2*d) (hc : 1 ≤ C) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
      (H : SimpleGraph V) [DecidableRel H.Adj] (p : V → Prop) [DecidablePred p],
      (Fintype.card V:ℝ) ≤ Real.exp T → Split.NoShort H g →
      (∀ i j, H.Adj i j → (p i ↔ ¬p j)) → Gap H p (C*T^2) →
      ∀ ε : ℝ, (2*d)^(-(1:ℝ)/16) ≤ ε → ε ≤ 1/8 →
      (∀ v, (1-ε)*d ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ (1+ε)*d) →
      ∀ {R : Type} [Fintype R] [DecidableEq R] (N : R → Finset V),
      (∀ i, ∃ r, N r = H.neighborFinset i) →
      (∀ r, (1-ε)*d ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ (1+ε)*d) →
      (∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ (2*d)^2) →
      ∃ J : Finset V, J.Nonempty ∧
        (∀ r, (1-4*ε)*(d/2) ≤ (#(N r ∩ J):ℝ) ∧
          (#(N r ∩ J):ℝ) ≤ (1+4*ε)*(d/2)) ∧
        Gap (H.induce (↑J : Set V)) (fun i => p i.val) ((216*C)*T^2) := by
  have hbase : 20000*(↑(1:ℕ):ℝ) ≤ 2*d := ((by norm_num : 20000*(↑(1:ℕ):ℝ) ≤ 2^16).trans
    (pow_le_pow_right₀ (by norm_num) (by decide : 16 ≤ 2000))).trans hd
  obtain ⟨A,T₀,ha,ht₀,h⟩ := degree_sample.{0,0} (2*d) 1 hd le_rfl hbase C hc
  refine ⟨A,T₀,ha,ht₀,?_⟩
  intro T ht g hT V _ _ _ H _ p _ hn hcy hb hp ε he he' hg R _ _ N hself hrow hcol
  have hd₀ : 0 < d := by norm_num at hbase; linarith only [hbase]
  have he₀ : 0 ≤ ε := (Real.rpow_nonneg (by positivity) _).trans he
  have hh : Context H p (fun _ v => v) 1 g T := by
    refine ⟨hn,hb,?_,?_⟩
    · intro v _ j
      exact Nat.cast_le.mpr (card_le_one.mpr fun _ hx _ hy =>
        (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm)
    · intro v _ q hq hl
      exact ((hcy v q hq).not_ge hl).elim
  have hdeg (v : V) : 2*d/3 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 2*d := by
    constructor <;> linarith only [(hg v).1,(hg v).2,hd₀,mul_le_mul_of_nonneg_right he' hd₀.le]
  have hrows (r : R) : 2*d/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ 2*d := by
    constructor <;> linarith only [(hrow r).1,(hrow r).2,hd₀,mul_le_mul_of_nonneg_right he' hd₀.le]
  obtain ⟨J,hJ,hr,hj⟩ := h T ht g hT H p _ hh hdeg hp N hrows hcol hself
  exact ⟨J,hJ,fun r => half_rows hd₀ he₀ he' he hg (N r) (hrow r) (hr r),hj⟩

#print axioms half_ambient
#print axioms half_rows
end
end Erdos585.Extra
