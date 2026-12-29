/- Apache-2.0. Transport the load along edges incident to the buffer. -/
import BufferGap

namespace Erdos585.Common
open Energy Rademacher Finset
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V}
    {right : V → Prop} [DecidablePred right] {U : Finset V}

private lemma route_neighbors (g h : V → ℝ) :
    (∑ v, neighborSum F x y g v * h v) =
      ∑ i ∈ F, (g (y i) * h (x i) + g (x i) * h (y i)) := by
  simp_rw [neighborSum,sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  simp only [add_mul,ite_mul,zero_mul,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]

theorem route_load (hs : Sides F x y (side right)) (c : V → ℝ) (hc : ∀ v, |c v| ≤ 1/2)
    (b η : ℝ) (hb : |b| ≤ 32*η) (R Y z : V → ℝ)
    (hR : ∀ v, degAt F x y v * R v = -side right v * c v * neighborSum F x y (bit U) v)
    (hY : ∀ v, degAt F x y v * Y v = side right v * bit U v * neighborSum F x y c v)
    (hy : ∀ v, |Y v| ≤ 1/2 * bit U v)
    (hz : ∀ v, degAt F x y v * z v = -side right v * b * degAt F x y v +
      degAt F x y v * R v - neighborSum F x y Y v) (T : Finset V) :
    |load F x y z (bit T)| ≤ 32*η*cut F x y T + 2*cut (F \ kept F x y U) x y T := by
  let f := bit T
  let k := fun i => -(c (x i) * bit U (y i)) - c (y i) * bit U (x i) + Y (x i) - Y (y i)
  have hid (v : V) : degAt F x y v * (z v * f v) =
      degAt F x y v * (-side right v * b * f v) +
      (neighborSum F x y (bit U) v * (-side right v * c v * f v) -
       neighborSum F x y c v * (side right v * bit U v * f v) +
       degAt F x y v * (Y v * f v) - neighborSum F x y Y v * f v) := by
    rw [← mul_assoc,hz,hR,← mul_assoc (degAt F x y v) (Y v),hY]
    ring
  have hr : load F x y z f = (∑ i ∈ F, -b * grad x y f i) +
      ∑ i ∈ F, k i * grad x y f i := by
    rw [load,← degree_sum F x y (fun v => z v * f v)]
    simp_rw [hid]
    rw [sum_add_distrib,sum_sub_distrib,sum_add_distrib,sum_sub_distrib,
      degree_sum,route_neighbors,route_neighbors,degree_sum,route_neighbors]
    simp only [← sum_add_distrib,← sum_sub_distrib]
    apply sum_congr rfl
    intro i hi
    simp only [k,grad,(hs i hi).1,(hs i hi).2]
    ring
  have hzero (v : V) (hn : v ∉ U) : Y v = 0 := by
    apply abs_nonpos_iff.mp
    simpa [bit,hn] using hy v
  have hrestrict : (∑ i ∈ F, k i * grad x y f i) =
      ∑ i ∈ F \ kept F x y U, k i * grad x y f i := by
    symm
    apply sum_subset sdiff_subset
    intro i hi hn
    have hk : i ∈ kept F x y U := by
      by_contra h
      exact hn (mem_sdiff.mpr ⟨hi,h⟩)
    obtain ⟨ha,hb'⟩ := (mem_filter.mp hk).2
    have hx := (mem_sdiff.mp ha).2
    have hy' := (mem_sdiff.mp hb').2
    simp [k,bit,hx,hy',hzero _ hx,hzero _ hy']
  have hbit (v : V) : |bit U v| ≤ 1 := by unfold bit; split <;> norm_num
  have hh (u v : V) : |c u * bit U v| ≤ 1/2 := by
    rw [abs_mul]
    exact (mul_le_mul (hc u) (hbit v) (abs_nonneg _) (by norm_num)).trans_eq (mul_one _)
  have hhalf (v : V) : |Y v| ≤ 1/2 := by
    exact (hy v).trans ((mul_le_mul_of_nonneg_left ((le_abs_self _).trans (hbit v))
      (show (0:ℝ) ≤ 1/2 by norm_num)).trans_eq (mul_one _))
  have hcoeff (i) : |k i| ≤ 2 := by
    dsimp only [k]
    rw [abs_le]
    constructor <;> linarith only [abs_le.mp (hh (x i) (y i)),abs_le.mp (hh (y i) (x i)),
      abs_le.mp (hhalf (x i)),abs_le.mp (hhalf (y i))]
  change |load F x y z f| ≤ _
  rw [hr,hrestrict]
  apply (abs_add_le _ _).trans
  apply add_le_add
  · apply (abs_sum_le_sum_abs _ _).trans
    rw [cut,mul_sum]
    apply sum_le_sum
    intro i _
    rw [abs_mul,abs_neg]
    exact mul_le_mul_of_nonneg_right hb (abs_nonneg _)
  · apply (abs_sum_le_sum_abs _ _).trans
    rw [cut,mul_sum]
    apply sum_le_sum
    intro i _
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_right (hcoeff i) (abs_nonneg _)

#print axioms route_load
end
end Erdos585.Common
