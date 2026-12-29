/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimUniform
/- Adapted from the Apache-2.0 implementation. Deletion control on an entire reservoir, with no
   side-balance constraint, and the condition for admissible subsets. -/

namespace Erdos585.Common
open Energy Finset
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V}
    {right : V → Prop} [DecidablePred right] {U : Finset V} {D C : ℝ}

private lemma pool_endpoint_sum {I : Type*} (F : Finset I) (x y : I → V) (a c : I → ℝ) (f : V → ℝ) :
    (∑ v, (∑ i ∈ F, ((if x i = v then a i else 0) + (if y i = v then c i else 0))) * f v) =
      ∑ i ∈ F, (a i * f (x i) + c i * f (y i)) := by
  simp_rw [sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  simp only [add_mul,ite_mul,zero_mul,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]

theorem TrimPool.all_control (h : TrimPool F x y right U D C)
    (hd : (2:ℝ)^6000 ≤ D) (hlow : TrimLowPool F x y U D) :
    EraseControl F x y U (trim_slack D) := by
  have pool := h
  obtain ⟨_,_,_,H⟩ := h.2.1
  have hρ := (trim_slack_rate hd).2.1
  let cost (h : V → ℝ) (i : Sym2 V) := bit U (y i) * (h (x i))^2 + bit U (x i) * (h (y i))^2
  have hc (h : V → ℝ) (i : Sym2 V) : 0 ≤ cost h i := by
    unfold cost bit
    split_ifs <;> positivity
  have hbound (h : V → ℝ) : (∑ i ∈ F, cost h i) ≤ (trim_slack D) * vol F x y h := by
    unfold cost vol
    rw [← pool_endpoint_sum F x y (fun i => bit U (y i)) (fun i => bit U (x i)) (fun v => (h v)^2),
      ← degree_sum F x y (fun v => (h v)^2), mul_sum]
    apply sum_le_sum
    intro v _
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right (((pool.1 v).2).trans
      (mul_le_mul_of_nonneg_right hρ (H.positive v).le)) (sq_nonneg _)
  refine ⟨H.nonneg.trans hρ,hlow U Subset.rfl,?_,?_⟩
  · intro h
    apply le_trans _ (hbound h)
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (show F \ kept F x y U ⊆ F from sdiff_subset) (fun i _ _ => hc h i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
    by_cases hx : x i ∈ U
    · by_cases hy : y i ∈ U
      · rw [ite_eq_left hx,ite_eq_left hy,zero_add]
        exact hc h i
      · simp [cost,bit,hx,hy]
    · have hy : y i ∈ U := by
        by_contra h
        exact hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hx⟩,
          mem_sdiff.mpr ⟨mem_univ _,h⟩⟩)
      simp [cost,bit,hx,hy]
  · intro h
    apply le_trans _ (hbound h)
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (show inside F x y U ⊆ F from filter_subset _ _) (fun i _ _ => hc h i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    simp [cost,bit,hx,hy]

theorem TrimPool.local_of_zero (h : TrimPool F x y right U D C) {Z : Finset V} (hz : Z ⊆ U)
    (hp : ∑ v ∈ univ \ Z, side right v = 0) : TrimLocalChoice F x y right Z D := by
  obtain ⟨W,_,hw,H⟩ := h.2.1
  have hbit (v : V) : bit Z v ≤ bit U v := by
    by_cases hv : v ∈ Z
    · simp [bit,hv,hz hv]
    · simp only [bit,ite_eq_right hv]
      split <;> norm_num
  have hb (v : V) : neighborSum F x y (bit Z) v ≤ trim_sparse D * degAt F x y v := by
    apply le_trans _ (h.1 v).2
    apply sum_le_sum
    intro i _
    by_cases hx : x i = v <;> by_cases hy : y i = v <;>
      simp only [hx,hy,ite_true,ite_false] <;> apply add_le_add <;>
        first | apply hbit | exact le_rfl
  refine ⟨?_,H.sides,H.pos,H.nonneg,H.small,H.degree,hb,hp⟩
  obtain ⟨v,_⟩ := hw
  by_contra! hn
  have hall (u : V) : u ∈ Z := sdiff_eq_empty_iff_subset.mp hn (mem_univ u)
  have he : neighborSum F x y (bit Z) v = degAt F x y v := by
    apply sum_congr rfl
    intro i _
    by_cases hx : x i = v <;> by_cases hy : y i = v <;> simp [bit,hx,hy,hall]
  have ht := hb v
  rw [he] at ht
  exact (mul_lt_of_lt_one_left (H.positive v) (by linarith only [H.small] :
    trim_sparse D < 1)).not_ge ht

#print axioms TrimPool.all_control
#print axioms TrimPool.local_of_zero
end
end Erdos585.Common
