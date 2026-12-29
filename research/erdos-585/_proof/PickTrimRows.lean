/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimScale
/- Adapted from the Apache-2.0 implementation. A slightly enlarged reference degree reserves enough
    missing neighbors to equalize the bipartition after sampling. -/

namespace Erdos585.Common
open Energy SimpleGraph Finset
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]

def trim_bufferD (D : ℝ) := (1+8*D^(-(1:ℝ)/48))*D

private lemma buffer_scalar {D d : ℝ} (hd : (2:ℝ)^6000 ≤ D)
    (h : |d-D| ≤ D^(-(1:ℝ)/48)/2*D) :
    let δ := D^(-(1:ℝ)/48)
    D ≤ trim_bufferD D ∧ trim_bufferD D/3 ≤ d ∧ d ≤ trim_bufferD D ∧
    1-d/trim_bufferD D + 2/trim_bufferD D ≤ 16*δ ∧
    1 + 5*δ ≤ 1/(d/trim_bufferD D) ∧ 1/(d/trim_bufferD D) ≤ 1 + 12*δ := by
  intro δ
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hD := zero_lt_one.trans_le h1
  have hδ : 0 < δ := Real.rpow_pos_of_pos hD _
  have hs : δ ≤ 1/100 := (trim_deletion_rate_small hd).trans (by norm_num)
  have hh : 1 ≤ δ * D := by
    unfold δ
    rw [← Real.rpow_add_one hD.ne']
    exact Real.one_le_rpow h1 (by norm_num)
  obtain ⟨hl,hu⟩ : -(δ/2*D) ≤ d-D ∧ d-D ≤ δ/2*D := abs_le.mp h
  have hh' := mul_le_mul_of_nonneg_right hs hD.le
  have he : trim_bufferD D = (1+8*δ)*D := rfl
  have hR : D ≤ trim_bufferD D := by rw [he]; linarith only [hh]
  have hp := hD.trans_le hR
  have hlow : trim_bufferD D/3 ≤ d := by rw [he]; linarith only [hl,hh',hD]
  have hd' := (div_pos hp (by norm_num : (0:ℝ) < 3)).trans_le hlow
  refine ⟨hR,hlow,by rw [he]; linarith only [hu,hh],?_,?_⟩
  · rw [sub_add,← sub_div,sub_le_comm,le_div_iff₀ hp]
    rw [he]
    linarith only [hl,hh,mul_nonneg (sq_nonneg δ) hD.le]
  · rw [one_div,inv_div,le_div_iff₀ hd',div_le_iff₀ hd']
    rw [he]
    have hc := mul_le_mul_of_nonneg_right hs (mul_nonneg hδ.le hD.le)
    constructor
    · linarith only [hu,hh,hc,mul_le_mul_of_nonneg_left hu hδ.le]
    · linarith only [hl,hh,hc,mul_le_mul_of_nonneg_left hl hδ.le]

omit [DecidableEq V] in
theorem trim_buffer_bounds (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^6000 ≤ D)
    (hdeg : ∀ v, |(G.degree v:ℝ)-D| ≤ D^(-(1:ℝ)/48)/2*D) :
    D ≤ trim_bufferD D ∧
    (∀ v, trim_bufferD D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ trim_bufferD D) ∧
    (∀ v, 1 - (G.degree v:ℝ)/trim_bufferD D + 2/trim_bufferD D ≤ 16*D^(-(1:ℝ)/48)) := by
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  refine ⟨?_,fun v => ?_,fun v => (buffer_scalar hd (hdeg v)).2.2.2.1⟩
  · unfold trim_bufferD
    exact le_mul_of_one_le_left hp.le (le_add_of_nonneg_right (by positivity))
  · obtain ⟨_,h₁,h₂,_⟩ := buffer_scalar hd (hdeg v)
    exact ⟨h₁,h₂⟩

theorem trim_buffer_rows (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^6000 ≤ D)
    (hdeg : ∀ v, |(G.degree v:ℝ)-D| ≤ D^(-(1:ℝ)/48)/2*D)
    {S : Finset V} (hrow : Rows G S (trim_bufferD D)) :
    ∀ v, (2*D^(-(1:ℝ)/48))*(G.degree v:ℝ) ≤
      (#((G.neighborFinset v).filter (·∈univ \ S)):ℝ) ∧
      (#((G.neighborFinset v).filter (·∈univ \ S)):ℝ) ≤
      (32*D^(-(1:ℝ)/48))*(G.degree v:ℝ) := by
  intro v
  let δ := D^(-(1:ℝ)/48)
  let d := (G.degree v:ℝ)
  let A := (G.neighborFinset v).filter (·∈S)
  let a := (A.card:ℝ)
  let z := (#((G.neighborFinset v).filter (·∈univ \ S)):ℝ)
  let q := fun i => 1/((G.degree i:ℝ)/trim_bufferD D)
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hD := zero_lt_one.trans_le h1
  have hδ : 0 < δ := Real.rpow_pos_of_pos hD _
  have hs : δ ≤ 1/100 := (trim_deletion_rate_small hd).trans (by norm_num)
  have hdp : 0 ≤ d := Nat.cast_nonneg _
  have hq (i : V) : 1 + 5*δ ≤ q i ∧ q i ≤ 1 + 12*δ :=
    (buffer_scalar hd (hdeg i)).2.2.2.2
  have hcost : (trim_bufferD D)^(-(1:ℝ)/16) ≤ δ :=
    (Real.rpow_le_rpow_of_nonpos hD (trim_buffer_bounds G hd hdeg).1
      (show -(1:ℝ)/16 ≤ 0 by norm_num)).trans
      (Real.rpow_le_rpow_of_exponent_le h1 (by norm_num))
  have herr : |(∑ i∈A, q i)-d| ≤ δ*d :=
    (hrow v).trans (mul_le_mul_of_nonneg_right hcost hdp)
  obtain ⟨hl,hu⟩ := abs_le.mp herr
  have hlo : a*(1+5*δ) ≤ ∑ i∈A, q i := by
    have h := sum_le_sum (s:=A) (fun i _ => (hq i).1)
    rwa [sum_const,nsmul_eq_mul] at h
  have hhi : (∑ i∈A, q i) ≤ a*(1+12*δ) := by
    have h := sum_le_sum (s:=A) (fun i _ => (hq i).2)
    rwa [sum_const,nsmul_eq_mul] at h
  have hadd : a + z = d := by
    unfold a z d A
    simp only [mem_sdiff,mem_univ,true_and]
    rw [← Nat.cast_add,card_filter_add_card_filter_not,card_neighborFinset_eq_degree]
  change 2*δ*d ≤ z ∧ z ≤ 32*δ*d
  constructor
  · apply le_of_mul_le_mul_right _ (by positivity : 0 < 1+5*δ)
    linarith only [congrArg (· * (1+5*δ)) hadd, hlo, hu,
      mul_le_mul_of_nonneg_right hs (mul_nonneg hδ.le hdp), mul_nonneg hδ.le hdp]
  · have hz : 0 ≤ z := Nat.cast_nonneg _
    have ha : a ≤ d := by linarith only [hz,hadd]
    linarith only [hadd,hl,hhi,mul_le_mul_of_nonneg_left ha hδ.le,mul_nonneg hδ.le hdp]

#print axioms trim_buffer_bounds
#print axioms trim_buffer_rows
end
end Erdos585.Common
