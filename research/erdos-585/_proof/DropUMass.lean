/- Apache-2.0. Control the volume on internal edges via the ambient
   rows. The full frequency complement only costs q times the ambient
   energy once it has been shifted across an incident edge. -/
import DropBCut

namespace Erdos585.Weave
open Common Energy Bands Switching Link Wiring Finset Matrix SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U : Finset V} {q : ℝ}
    {x y : Sym2 V → V}

private lemma dropU_incoming (hpos : ∀ v, 0 < H.degree v)
    (hu : ∀ v, Link.load (W H v) U ≤ 4*q) (f : V → ℝ) :
    (∑ v, ∑ w ∈ H.neighborFinset v, bit U w*(f v)^2) ≤
      4*q*(∑ v, (H.degree v:ℝ)*(f v)^2) := by
  rw [mul_sum]
  apply sum_le_sum
  intro v _
  rw [← sum_mul,← mul_assoc]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  have hp : 0 < (H.degree v:ℝ) := by exact_mod_cast hpos v
  have heq : U.filter (H.Adj v) = (H.neighborFinset v).filter (· ∈ U) := by
    ext i
    simp [and_comm]
  have h := hu v
  simp only [Link.load,W,Matrix.of_apply,← sum_filter,heq,sum_const,nsmul_eq_mul,
    ← mul_div_assoc,mul_one] at h
  rw [show (∑ w ∈ H.neighborFinset v, bit U w) =
    (#((H.neighborFinset v).filter (· ∈ U)):ℝ) by
      simp only [bit,← sum_filter,sum_const,nsmul_eq_mul,mul_one]]
  exact (div_le_iff₀ hp).mp h

private lemma dropU_internal (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hpos : ∀ v, 0 < H.degree v) (hu : ∀ v, Link.load (W H v) U ≤ 4*q)
    (f : V → ℝ) :
    vol (inside H.edgeFinset x y U) x y f ≤
      4*q*(∑ v, ∑ w ∈ H.neighborFinset v, bit U w*(f w)^2) := by
  let r (v : V) := if v ∈ U then f v else 0
  have heq : (∑ v, (H.degree v:ℝ)*(r v)^2) =
      ∑ v, ∑ w ∈ H.neighborFinset v, bit U w*(f w)^2 := by
    calc
      _ = ∑ v, ∑ _w ∈ H.neighborFinset v, (r v)^2 := by
        simp only [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree]
      _ = _ := by
        rw [drop_oriented he (fun v _ => (r v)^2),
          drop_oriented he (fun _ w => bit U w * (f w)^2)]
        apply sum_congr rfl
        intro i _
        rw [add_comm]
        by_cases hx : x i ∈ U <;> by_cases hy : y i ∈ U <;> simp [r,bit,hx,hy]
  rw [← heq]
  refine le_trans ?_ (dropU_incoming hpos hu r)
  rw [drop_oriented he (fun v w => bit U w*(r v)^2),vol,inside,sum_filter]
  apply sum_le_sum
  intro i _
  by_cases hx : x i ∈ U <;> by_cases hy : y i ∈ U <;> simp [r,bit,hx,hy]

private lemma dropU_shift (hpos : ∀ v, 0 < H.degree v)
    (hu : ∀ v, Link.load (W H v) U ≤ 4*q) (f g : V → ℝ) :
    (∑ v, ∑ w ∈ H.neighborFinset v, bit U w*(f w-g w)^2) ≤
      2*zoneMass H U f + 4*zoneMass H U g +
      4*(4*q*(∑ v, (H.degree v:ℝ)*(f v-g v)^2)) := by
  refine le_trans ?_ (add_le_add (le_refl _) (mul_le_mul_of_nonneg_left
    (dropU_incoming hpos hu (fun v => f v - g v)) (by norm_num : (0:ℝ) ≤ 4)))
  rw [zoneMass,zoneMass,mul_sum,mul_sum,mul_sum,← sum_add_distrib,← sum_add_distrib]
  apply sum_le_sum
  intro v _
  rw [mul_sum,mul_sum,mul_sum,← sum_add_distrib,← sum_add_distrib]
  apply sum_le_sum
  intro w _
  by_cases hw : w ∈ U
  · simp only [bit,hw,ite_true,one_mul]
    linarith only [sq_nonneg (f w-2*f v+g w),sq_nonneg (f v-2*g v+g w)]
  · simp [bit,hw]

private lemma dropU_zone (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (U B : Finset V) (f : V → ℝ) :
    zoneMass H U f ≤ 2*en (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y f := by
  let R := kept H.edgeFinset x y (U ∪ B)
  let r (i : Sym2 V) := bit U (y i)*(f (x i)-f (y i))^2 +
      bit U (x i)*(f (y i)-f (x i))^2
  have hzero : ∑ i ∈ R, r i = 0 := by
    apply sum_eq_zero
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    have hx' : x i ∉ U := fun h => (mem_sdiff.mp hx).2 (mem_union_left _ h)
    have hy' : y i ∉ U := fun h => (mem_sdiff.mp hy).2 (mem_union_left _ h)
    simp [r,bit,hx',hy']
  rw [zoneMass,drop_oriented he (fun v w => bit U w*(f v-f w)^2),
    ← sum_sdiff (f:=r) (show R ⊆ H.edgeFinset from filter_subset _ _),hzero,
    add_zero,en,mul_sum]
  apply sum_le_sum
  intro i _
  unfold r
  rw [sub_sq_comm (f (y i)) (f (x i)),← add_mul]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  unfold bit
  split_ifs <;> norm_num

theorem dropU_volume (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hpos : ∀ v, 0 < H.degree v) (hq : 0 < q) (hu : ∀ v, Link.load (W H v) U ≤ 4*q)
    (B : Finset V) (f g : V → ℝ) :
    vol (inside H.edgeFinset x y U) x y (f-g) ≤
      4*q*(4*en (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y f +
        4*zoneMass H U g + 16*q*(∑ v, (H.degree v:ℝ)*(f v-g v)^2)) := by
  refine (dropU_internal he hpos hu (f-g)).trans (mul_le_mul_of_nonneg_left ?_ (by positivity))
  refine (dropU_shift hpos hu f g).trans ?_
  linarith only [dropU_zone he U B f]

#print axioms dropU_volume
end
end Erdos585.Weave
