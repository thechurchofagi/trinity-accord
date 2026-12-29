/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import OrderWeave
namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
def trim_tau (D : ℝ) := D^(-(1:ℝ)/80)
def trim_slack (D : ℝ) := D^(-(1:ℝ)/64)
def trim_sparse (D : ℝ) := 32 * D^(-(1:ℝ)/48)

lemma trim_slack_rate (hd : (2:ℝ)^6000 ≤ D) :
    0 ≤ trim_sparse D ∧ trim_sparse D ≤ trim_slack D ∧ trim_slack D ≤ 1/80 ∧
    2*(101*(4*trim_slack D)+240*trim_slack D) ≤ trim_tau D := by
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ)≤2)).trans hd
  have hp := zero_lt_one.trans_le h1
  have he : (2048:ℝ) ≤ D^((1:ℝ)/320) := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hd
      (by norm_num : (0:ℝ) ≤ 1/320))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    apply le_trans (show (2048:ℝ) = (2:ℝ)^((11:ℕ):ℝ) by norm_num).le
    exact Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
  have hl : 0 ≤ trim_slack D := by unfold trim_slack; positivity
  refine ⟨by unfold trim_sparse; positivity,?_,?_,?_⟩
  · unfold trim_sparse trim_slack
    apply le_trans (mul_le_mul_of_nonneg_right (show 32 ≤ D^((1:ℝ)/320) by linarith only [he]) (by positivity : 0≤ D^(-(1:ℝ)/48)))
    rw [← Real.rpow_add hp]
    exact Real.rpow_le_rpow_of_exponent_le h1 (by norm_num)
  · have h : 80 ≤ D^((1:ℝ)/64) :=
      le_trans (by norm_num : (80:ℝ)≤2048)
        (he.trans (Real.rpow_le_rpow_of_exponent_le h1 (by norm_num)))
    rw [trim_slack,neg_div,Real.rpow_neg hp.le,← one_div]
    exact one_div_le_one_div_of_le (by norm_num) h
  · have ht : D^((1:ℝ)/320) * trim_slack D = trim_tau D := by
      rw [trim_slack,trim_tau,← Real.rpow_add hp]; norm_num
    rw [← ht]; linarith only [mul_le_mul_of_nonneg_right he hl,hl]


variable {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
structure TrimNear (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    (right : V → Prop) (b : V → V → B)
    (F : Finset (Sym2 V)) (m : ℕ) (D C : ℝ) : Prop where
  sub : F ⊆ G.edgeFinset
  ends : ∀ i∈F, s(x i,y i) = i
  sides : ∀ i∈F, ¬right (x i) ∧ right (y i)
  size : ∀ j, Split.deg F (blockOf x y b) j ≤ m
  gap : Poincare F x y C
  almost : ∀ v, |vol F x y (bit {v}) - D| ≤ (D^(-(1:ℝ)/48)/2)*D

def TrimLocalChoice (F : Finset (Sym2 V)) (x y : Sym2 V → V) (right : V → Prop)
    [DecidablePred right] (Z : Finset V) (D : ℝ) :=
  (univ \ Z : Finset V).Nonempty ∧ DemandData F x y right Z D (trim_sparse D)


#print axioms trim_slack_rate
end
end Erdos585.Common

namespace Erdos585.Common
open Bands Energy SimpleGraph Finset
noncomputable section

lemma trim_deletion_rate_small {D : ℝ} (hd : (2 : ℝ)^6000 ≤ D) :
    D^(-(1 : ℝ)/48) ≤ 1/2^40 := by
  have h : (2 : ℝ)^1920 ≤ D :=
    (pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) (by decide : 1920 ≤ 6000)).trans hd
  have hD : 0 < D := lt_of_lt_of_le (by positivity) h
  rw [neg_div,Real.rpow_neg hD.le,← one_div]
  apply one_div_le_one_div_of_le (by norm_num)
  apply le_trans _ (Real.rpow_le_rpow (by norm_num) h (by norm_num : (0 : ℝ) ≤ 1/48))
  rw [← Real.rpow_natCast_mul (by norm_num)]
  norm_num

namespace TrimNear
variable {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} {b : V → V → B}
    {m : ℕ} {D C : ℝ} {F : Finset (Sym2 V)}
    (H : TrimNear G x y right b F m D C)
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


#print axioms degree_eq
#print axioms neighborSum_eq
end TrimNear
end
end Erdos585.Common
