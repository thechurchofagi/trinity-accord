/- Apache-2.0. Control every ambient row when selecting a subset outside a
   forbidden region. The probability is tilted by the inverse of the row weight. -/
import GrowPoolMix
namespace Erdos585.Link
open Finset SimpleGraph Common Bands Switching Energy
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T δ : ℝ} {g : ℕ}

omit [DecidableEq V] in
lemma pool_degrees (a : HamInput H d C T g) (hd : 2^400 ≤ d) (v : V) :
    4*d/5 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 6*d/5 := by
  obtain ⟨w,hw,hs⟩ := a.2.2.2
  have hc (y : V) (hy : y ∈ H.neighborFinset v) : |w s(v,y) - 1| ≤ 1/8 :=
    (hw _ (mem_edgeFinset.mpr (H.mem_edgeSet.mpr ((H.mem_neighborFinset _ _).mp hy)))).trans
      ((tau_small hd).trans (by norm_num))
  have hh := (abs_sum_le_sum_abs _ _).trans (sum_le_sum hc)
  rw [sum_sub_distrib,hs,sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul,
    card_neighborFinset_eq_degree] at hh
  have hl := abs_le.mp hh
  constructor <;> linarith only [hl.1,hl.2,Nat.cast_nonneg (α:=ℝ) (H.degree v)]

lemma pool_load (H : SimpleGraph V) [DecidableRel H.Adj] (B : Finset V) (v : V) :
    load (W H v) B = (#(H.neighborFinset v ∩ B):ℝ) / H.degree v := by
  have he : B.filter (H.Adj v) = H.neighborFinset v ∩ B := by ext; simp [and_comm]
  simp only [load,W,Matrix.of_apply,← sum_filter,he,sum_const,nsmul_eq_mul,← mul_div_assoc,mul_one]

omit [Fintype V] [DecidableEq V] in
private lemma pool_weight {q : V → ℝ} (hq : ∀ i, 3/2 ≤ q i ∧ q i ≤ 3) (S : Finset V) :
    3/2 * (S.card:ℝ) ≤ ∑ i ∈ S, q i ∧ ∑ i ∈ S, q i ≤ 3 * (S.card:ℝ) := by
  have hl := sum_le_sum (s:=S) (fun i _ => (hq i).1)
  have hu := sum_le_sum (s:=S) (fun i _ => (hq i).2)
  rw [sum_const,nsmul_eq_mul,mul_comm] at hl hu
  exact ⟨hl,hu⟩

set_option maxHeartbeats 350000 in
lemma pool_rows (H : SimpleGraph V) [DecidableRel H.Adj] (hd : 2^2000 ≤ d)
    (hg : ∀ v, 4*d/5 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 6*d/5)
    (hδ : 0 < δ) (hδ' : δ ≤ 1) (he : (2*d)^(-(1:ℝ)/16) ≤ δ/32)
    (B : Finset V) :
    ∃ J : Finset V, Disjoint B J ∧ ∀ v,
      let n := (#(H.neighborFinset v ∩ J) : ℝ)
      let b := (#(H.neighborFinset v ∩ B) : ℝ)
      δ/4*((H.degree v:ℝ)-b) - δ/32*H.degree v ≤ 3*n ∧
      3/2*n ≤ δ/4*((H.degree v:ℝ)-b) + δ/32*H.degree v := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hhigh : 2^2000 ≤ 2*d := hd.trans (by linarith only [hd'])
  have hdeg (v : V) : 2*d/3 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 2*d := by
    constructor <;> linarith only [(hg v).1,(hg v).2,hd']
  let q (i : V) := 1 / ((H.degree i:ℝ)/(2*d))
  have hq (i : V) : 3/2 ≤ q i ∧ q i ≤ 3 := by
    have hh := lt_of_lt_of_le (by positivity : 0 < 4*d/5) (hg i).1
    unfold q
    rw [div_div_eq_mul_div,one_mul,le_div_iff₀ hh,div_le_iff₀ hh]
    constructor <;> linarith only [(hg i).1,(hg i).2,hd']
  let t (i : V) := if i ∈ B then 0 else (δ/4) / q i
  have hp (i : V) : 0 < q i := lt_of_lt_of_le (by norm_num) (hq i).1
  have ht (i : V) : 0 ≤ t i ∧ t i ≤ 1 := by
    unfold t
    split
    · exact ⟨le_rfl,zero_le_one⟩
    exact ⟨div_nonneg (by positivity) (hp i).le,
      (div_le_one (hp i)).mpr (by linarith only [hδ',(hq i).1])⟩
  obtain ⟨m,hm⟩ := pow_unbounded_of_one_lt (192/δ) (by norm_num : (1:ℝ) < 2)
  have hsmall : 3/(2:ℝ)^m ≤ δ/64 := by
    rw [div_le_div_iff₀ (by positivity) (by norm_num)]
    linarith only [(div_lt_iff₀ hδ).mp hm]
  obtain ⟨J,hfix,hrow⟩ := mix_round (fun v => H.neighborFinset v) q
    (fun v => (2*d)^(-(1:ℝ)/16)/2 * H.degree v)
    (fun i => ⟨(hp i).le,(hq i).2⟩) (fun v => by positivity)
    (row_sign H hhigh hdeg) m t ht
  refine ⟨J,disjoint_left.mpr ?_,?_⟩
  · intro i hi hj
    have h := hfix i (.inl (ite_eq_left hi))
    simp [bit,hj,t,hi] at h
  intro v n b
  have hu : ∑ i ∈ H.neighborFinset v, t i * q i = δ/4*((H.degree v:ℝ)-b) := by
    have hrel (i : V) : t i * q i = δ/4 - (if i ∈ B then δ/4 else 0) := by
      by_cases hi : i ∈ B
      · simp [t,hi]
      · simp [t,hi,div_mul_cancel₀ _ (hp i).ne']
    simp_rw [hrel]
    rw [sum_sub_distrib,sum_ite_mem,sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul,
      card_neighborFinset_eq_degree]
    unfold b
    ring
  have hv : ∑ i ∈ H.neighborFinset v, bit J i * q i =
      ∑ i ∈ H.neighborFinset v ∩ J, q i := by
    simp only [bit,ite_mul,one_mul,zero_mul,sum_ite_mem]
  have h := hrow v
  simp only [sub_mul,sum_sub_distrib,hv,hu,card_neighborFinset_eq_degree] at h
  obtain ⟨hl,hh⟩ := abs_le.mp h
  have hf := pool_weight hq (H.neighborFinset v ∩ J)
  have herr : (2*d)^(-(1:ℝ)/16)/2 + 3/(2:ℝ)^m ≤ δ/32 := by linarith only [he,hsmall]
  have hr := mul_le_mul_of_nonneg_right herr (Nat.cast_nonneg (α:=ℝ) (H.degree v))
  unfold n
  constructor <;> linarith only [hl,hh,hr,hf.1,hf.2]

#print axioms pool_degrees
#print axioms pool_rows
end
end Erdos585.Link
