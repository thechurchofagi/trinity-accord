/- Apache-2.0. A balanced deletion set with uniform neighbor control
   on the almost-regular graph selected by rounding. -/
import DemandData
import SampleCore
import SparseRows
import EqualSides

namespace Erdos585.Common
open Bands Energy SimpleGraph Finset
noncomputable section

lemma deletion_rate_small {D : ℝ} (hd : (2 : ℝ)^3000 ≤ D) :
    D^(-(1 : ℝ)/24) ≤ 1/2^40 := by
  have h : (2 : ℝ)^960 ≤ D :=
    (pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (by decide : 960 ≤ 3000)).trans hd
  have hD : 0 < D := lt_of_lt_of_le (by positivity) h
  rw [neg_div,Real.rpow_neg hD.le,← one_div]
  apply one_div_le_one_div_of_le (by norm_num)
  apply le_trans _ (Real.rpow_le_rpow (by norm_num) h (by norm_num : (0 : ℝ) ≤ 1/24))
  rw [← Real.rpow_natCast_mul (by norm_num)]
  norm_num

namespace Near
variable {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} {b : V → V → B}
    {m : ℕ} {D C : ℝ} {F : Finset (Sym2 V)}
    (H : Near G x y right b F m D C)
include H

lemma sub_edges (v u : V) :
    (Split.sub F).Adj v u ↔ ∃ i : ↥F, s(x i.val,y i.val) = s(v,u) := by
  rw [Split.sub,fromEdgeSet_adj]
  constructor
  · rintro ⟨hi,_⟩
    exact ⟨⟨s(v,u),hi⟩,H.ends _ hi⟩
  · rintro ⟨i,hi⟩
    have he : i.val = s(v,u) := (H.ends _ i.property).symm.trans hi
    have hm : s(v,u) ∈ F := he ▸ i.property
    exact ⟨hm,(G.mem_edgeSet.mp (mem_edgeFinset.mp (H.sub hm))).ne⟩

lemma sub_sides (v u : V) (h : (Split.sub F).Adj v u) : right v ↔ ¬right u := by
  obtain ⟨i,hi⟩ := (H.sub_edges v u).mp h
  have hs := H.sides _ i.property
  rcases Sym2.eq_iff.mp hi with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ <;> simp [hs.1,hs.2]

section
variable [DecidableRel (Split.sub F).Adj]

/-- Counting both orientations of an edge recovers one contribution
    from each neighbor in the graph on the selected edges. -/
lemma neighborSum_eq (f : V → ℝ) (v : V) :
    neighborSum F x y f v = ∑ u ∈ (Split.sub F).neighborFinset v, f u := by
  have hinj : Function.Injective (fun i : ↥F => s(x i.val,y i.val)) := by
    intro i j hij
    exact Subtype.ext (((H.ends _ i.property).symm.trans hij).trans (H.ends _ j.property))
  have hne (i : ↥F) : x i.val ≠ y i.val := ((H.sub_edges _ _).mpr ⟨i,rfl⟩).ne
  rw [neighborSum,← sum_attach F,attach_eq_univ,
    ← sum_oriented (Split.sub F) (fun i : ↥F => x i.val) (fun i => y i.val)
      H.sub_edges hinj hne (fun t u => if t = v then f u else 0)]
  rw [sum_eq_single v]
  · have he : (univ.filter fun u => (Split.sub F).Adj v u) = (Split.sub F).neighborFinset v := by
      ext u
      simp [mem_neighborFinset]
    simp only [ite_true]
    rw [← sum_filter,he]
  · intro u _ hne
    simp [hne]
  · simp

lemma neighborSum_bit (Z : Finset V) (v : V) :
    neighborSum F x y (bit Z) v =
      (#(((Split.sub F).neighborFinset v).filter (· ∈ Z)) : ℝ) := by
  rw [H.neighborSum_eq]
  exact sum_boole _ _

lemma degree_eq (v : V) : degAt F x y v = ((Split.sub F).degree v : ℝ) := by
  have h := H.neighborSum_eq (fun _ => 1) v
  rw [sum_const,nsmul_eq_mul,mul_one,card_neighborFinset_eq_degree] at h
  apply Eq.trans _ h
  apply sum_congr rfl
  intro i _
  by_cases hx : x i = v <;> by_cases hy : y i = v <;> simp [bit,hx,hy]
end

/-- A sparse set meets every neighborhood sufficiently often to correct
    the imbalance. Delete only the vertices needed to make the sides equal. -/
theorem local_demand [Nonempty V] [DecidablePred right] (hd : (2:ℝ)^3000 ≤ D) :
    ∃ Z : Finset V, (univ \ Z : Finset V).Nonempty ∧
      DemandData F x y right Z D (32*D^(-(1:ℝ)/24)) := by
  classical
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hη : 0 ≤ D^(-(1:ℝ)/24) := (Real.rpow_pos_of_pos hD _).le
  have hu := deletion_rate_small hd
  have hdeg (v : V) : |((Split.sub F).degree v : ℝ) - D| ≤ D^(-(1:ℝ)/24)/2*D := by
    rw [← H.degree_eq]
    exact H.almost v
  obtain ⟨Z,hZ⟩ := sparse_rows (Split.sub F) hd hdeg
  obtain ⟨W,hpar,hb,hne⟩ :=
    equal_sides (Split.sub F) right H.sub_sides hD hη (hu.trans (by norm_num)) hdeg Z hZ
  refine ⟨W,hne,?_,hD,by positivity,by linarith only [hu],?_,?_,hpar⟩
  · intro i hi
    simp [side,(H.sides i hi).1,(H.sides i hi).2]
  · intro v
    apply (H.almost v).trans
    exact mul_le_mul_of_nonneg_right (by linarith only [hη]) hD.le
  · intro v
    rw [H.neighborSum_bit,H.degree_eq]
    exact hb v

#print axioms degree_eq
#print axioms neighborSum_eq
#print axioms local_demand
end Near
end
end Erdos585.Common
