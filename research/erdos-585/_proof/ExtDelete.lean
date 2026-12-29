/- Apache-2.0. A sparse vertex deletion preserving the Poincaré inequality. -/
import EraseEnergy
import BufferSplit
import SampleMean
import InduceCore
import LinkPotential

namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] (H : SimpleGraph V)
  [DecidableRel H.Adj] (B : Finset V) (p : V → Prop) [DecidablePred p]
  (L : (V → ℝ) → V → ℝ) {C η : ℝ}

private lemma delete_sym (q : V → V → ℝ) :
    (∑ v, ∑ w ∈ H.neighborFinset v, q v w) =
      ∑ i ∈ H.edgeFinset, (q (firstEnd i) (lastEnd i) + q (lastEnd i) (firstEnd i)) := by
  let x (i : ↥H.edgeFinset) := firstEnd i.val
  let y (i : ↥H.edgeFinset) := lastEnd i.val
  have eq (i : ↥H.edgeFinset) : s(x i,y i) = i.val := ends_eq _
  have hj : Function.Injective (fun i => s(x i,y i)) := by
    intro i j he
    exact Subtype.ext ((eq i).symm.trans (he.trans (eq j)))
  have he (v w : V) : H.Adj v w ↔ ∃ i, s(x i,y i) = s(v,w) := by
    constructor
    · intro h
      exact ⟨⟨s(v,w),mem_edgeFinset.mpr (H.mem_edgeSet.mpr h)⟩,ends_eq _⟩
    · rintro ⟨i,hi⟩
      rw [← H.mem_edgeSet,← hi,eq]
      exact mem_edgeFinset.mp i.property
  have hn (i) : x i ≠ y i := ((he _ _).mpr ⟨i,rfl⟩).ne
  have hh (v) : H.neighborFinset v = univ.filter (H.Adj v) := by ext; simp
  simp_rw [hh,sum_filter]
  rw [← sum_attach H.edgeFinset,attach_eq_univ]
  exact sum_oriented H x y he hj hn q

private lemma delete_vol (f : V → ℝ) :
    vol H.edgeFinset firstEnd lastEnd f = ∑ v, (H.degree v:ℝ)*(f v)^2 := by
  rw [vol,← delete_sym H (fun v _ => (f v)^2)]
  simp only [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree]

private lemma delete_en (hs : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (f : V → ℝ) :
    en H.edgeFinset firstEnd lastEnd f = baseEn H p f := by
  have h := energy_twice H p hs f
  rw [delete_sym H (fun v w => (f v-f w)^2)] at h
  have hid (a b : ℝ) : (a-b)^2+(b-a)^2 = 2*(a-b)^2 := by ring
  simp_rw [hid,← mul_sum] at h
  exact mul_left_cancel₀ (by norm_num : (2:ℝ) ≠ 0) h

private lemma delete_zone (f : V → ℝ) :
    en (H.edgeFinset \ kept H.edgeFinset firstEnd lastEnd B) firstEnd lastEnd f ≤
      zoneMass H B f := by
  rw [zoneMass,delete_sym H (fun v w => bit B w*(f v-f w)^2)]
  let c (i : Sym2 V) := bit B (lastEnd i)*(f (firstEnd i)-f (lastEnd i))^2 +
    bit B (firstEnd i)*(f (lastEnd i)-f (firstEnd i))^2
  have hc (i) : 0 ≤ c i := by unfold c bit; split_ifs <;> positivity
  apply le_trans _ (sum_le_sum_of_subset_of_nonneg
    (show H.edgeFinset \ kept H.edgeFinset firstEnd lastEnd B ⊆ H.edgeFinset from sdiff_subset)
    (fun i _ _ => hc i))
  apply sum_le_sum
  intro i hi
  obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
  by_cases hx : firstEnd i ∈ B
  · unfold c
    rw [bit,bit,ite_eq_left hx,one_mul,sub_sq_comm (f (lastEnd i)) (f (firstEnd i))]
    exact le_add_of_nonneg_left (mul_nonneg (by split <;> norm_num) (sq_nonneg _))
  · have hy : lastEnd i ∈ B := by
      by_contra hy
      exact hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hx⟩,mem_sdiff.mpr ⟨mem_univ _,hy⟩⟩)
    simp [c,bit,hx,hy]

private lemma delete_cross (hd : ∀ i, 0 < H.degree i)
    (hb : ∀ v, Link.load (W H v) B ≤ η) (f : V → ℝ) :
    (∑ i ∈ H.edgeFinset, (bit B (lastEnd i)*(f (firstEnd i))^2 +
      bit B (firstEnd i)*(f (lastEnd i))^2)) ≤ η * vol H.edgeFinset firstEnd lastEnd f := by
  rw [← delete_sym H (fun v w => bit B w*(f v)^2),delete_vol,mul_sum]
  apply sum_le_sum
  intro v _
  rw [← sum_mul,← mul_assoc]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  have hpos : 0 < (H.degree v:ℝ) := by exact_mod_cast hd v
  have heq : B.filter (H.Adj v) = (H.neighborFinset v).filter (· ∈ B) := by
    ext i
    simp [and_comm]
  have h := hb v
  simp only [Link.load,W,Matrix.of_apply,← sum_filter,heq,sum_const,nsmul_eq_mul,
    ← mul_div_assoc,mul_one] at h
  rw [show (∑ w ∈ H.neighborFinset v, bit B w) =
    (#((H.neighborFinset v).filter (· ∈ B)):ℝ) by simp only [bit,← sum_filter,sum_const,nsmul_eq_mul,mul_one]]
  exact (div_le_iff₀ hpos).mp h

private lemma delete_control (hs : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hd : ∀ i, 0 < H.degree i) (hL : Band H L) (het : 0 ≤ η)
    (hb : ∀ v, Link.load (W H v) B ≤ η)
    (hl : ∀ f, zoneMass H B (L f) ≤ η * baseEn H p (L f)) :
    EraseControl H.edgeFinset firstEnd lastEnd B η := by
  let c (f : V → ℝ) (i : Sym2 V) :=
    bit B (lastEnd i)*(f (firstEnd i))^2 + bit B (firstEnd i)*(f (lastEnd i))^2
  have hn (f i) : 0 ≤ c f i := by unfold c bit; split_ifs <;> positivity
  refine ⟨het,?_,?_,?_⟩
  · intro f
    obtain ⟨a,hv,he⟩ := hL.decompose p hs hd f
    refine ⟨L a,?_,?_⟩
    · rw [delete_vol,delete_en H p hs]
      exact hv
    · rw [delete_en H p hs]
      exact (delete_zone H B (L a)).trans ((hl a).trans (mul_le_mul_of_nonneg_left he het))
  · intro f
    apply le_trans _ (delete_cross H B hd hb f)
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (show H.edgeFinset \ kept H.edgeFinset firstEnd lastEnd B ⊆ H.edgeFinset from sdiff_subset)
      (fun i _ _ => hn f i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hi,hm⟩ := mem_sdiff.mp hi
    by_cases hx : firstEnd i ∈ B
    · by_cases hy : lastEnd i ∈ B
      · rw [ite_eq_left hx,ite_eq_left hy,zero_add]
        exact hn f i
      · simp [c,bit,hx,hy]
    · have hy : lastEnd i ∈ B := by
        by_contra hy
        exact hm (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hx⟩,mem_sdiff.mpr ⟨mem_univ _,hy⟩⟩)
      simp [c,bit,hx,hy]
  · intro f
    apply le_trans _ (delete_cross H B hd hb f)
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (show inside H.edgeFinset firstEnd lastEnd B ⊆ H.edgeFinset from filter_subset _ _)
      (fun i _ _ => hn f i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    simp [c,bit,hx,hy]

/-- The full and projected walk bounds suffice to preserve the gap on
    the surviving induced graph. -/
theorem delete_gap (hc : 0 ≤ C) (hs : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hd : ∀ i, 0 < H.degree i) (hp : Gap H p C) (hL : Band H L)
    (het : 0 ≤ η) (hsm : η ≤ 1/10000)
    (hb : ∀ v, Link.load (W H v) B ≤ η)
    (hl : ∀ f, zoneMass H B (L f) ≤ η * baseEn H p (L f)) :
    Gap (H.induce (↑(univ \ B) : Set V)) (fun i => p i.val) (2*C) := by
  apply induced_gap H p (univ \ B) hs
  apply (delete_control H B p L hs hd hL het hb hl).poincare
    (hsm.trans (by norm_num)) hc
  intro f
  obtain ⟨z,hz⟩ := hp f
  refine ⟨z,?_⟩
  rw [delete_vol,delete_en H p hs]
  exact hz

#print axioms delete_gap
end
end Erdos585.Extra
