/- Apache-2.0. Transfer the error bound on an extended cut to the original cut,
   accounting for the change of signs only on the deleted vertices. -/
import BufferGap

namespace Erdos585.Common
open Energy Rademacher Finset
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V} {U : Finset V} {η : ℝ}

theorem extend_load (h : EraseControl F x y U η) (he : η ≤ 1/80) (z : V → ℝ)
    (hz : ∀ v, |z v| ≤ 4*η)
    (hlocal : ∀ T, |load F x y z (bit T)| ≤ 32*η*cut F x y T +
      2*cut (F \ kept F x y U) x y T) (S : Finset V) :
    |load F x y z (bit S)| ≤ 300*η*cut F x y S := by
  obtain ⟨T,hT,hl⟩ := h.extend_cut (S ∩ (univ \ U)) inter_subset_right
  have hagree (v : V) (hv : v ∉ U) : bit T v = bit S v := by
    have hi : v ∈ T ∩ (univ \ U) ↔ v ∈ S ∩ (univ \ U) := by rw [hT]
    have hv' : v ∈ T ↔ v ∈ S := by simpa [hv] using hi
    simp [bit,hv']
  have hK : kept F x y U ⊆ F := filter_subset _ _
  have hsame : cut (kept F x y U) x y T = cut (kept F x y U) x y S := by
    apply sum_congr rfl
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    rw [hagree _ (mem_sdiff.mp hx).2,hagree _ (mem_sdiff.mp hy).2]
  have hsum : cut (F \ kept F x y U) x y T + cut (kept F x y U) x y T = cut F x y T :=
    sum_sdiff hK
  have hsub : cut (kept F x y U) x y S ≤ cut F x y S :=
    sum_le_sum_of_subset_of_nonneg hK (fun _ _ _ => abs_nonneg _)
  have hn : 0 ≤ cut F x y T := sum_nonneg fun _ _ => abs_nonneg _
  have hc : cut F x y T ≤ 2*cut F x y S := by
    linarith only [hsum,hsame,hsub,hl,mul_le_mul_of_nonneg_right he hn]
  let d := fun v => bit S v - bit T v
  have hb (v : V) : |d v| = (d v)^2 := by
    unfold d bit
    split_ifs <;> norm_num
  have hcmp : vol F x y d ≤ cut F x y S + cut F x y T + vol (inside F x y U) x y d := by
    unfold vol cut inside
    rw [sum_filter,← sum_add_distrib,← sum_add_distrib]
    apply sum_le_sum
    intro i _
    by_cases hi : x i ∈ U ∧ y i ∈ U
    · rw [ite_eq_left hi]
      exact le_add_of_nonneg_left (add_nonneg (abs_nonneg _) (abs_nonneg _))
    rw [ite_eq_right hi,add_zero,← hb,← hb]
    unfold d
    by_cases hx : x i ∈ U
    · rw [hagree (y i) (fun hy => hi ⟨hx,hy⟩),sub_self,abs_zero,add_zero]
      rw [abs_sub_comm (bit T (x i)) (bit S (y i))]
      exact abs_sub_le _ _ _
    · rw [hagree _ hx,sub_self,abs_zero,zero_add]
      rw [abs_sub_comm (bit S (x i)) (bit S (y i))]
      exact abs_sub_le _ _ _
  have hv : 0 ≤ vol F x y d := sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)
  have hs : 0 ≤ cut F x y S := sum_nonneg fun _ _ => abs_nonneg _
  have hm : vol F x y d ≤ 4*cut F x y S := by
    linarith only [hcmp,h.inner d,hc,hs,mul_le_mul_of_nonneg_right he hv]
  have hd := load_bound F x y z d d (4*η) 1 hz (fun v => by rw [hb,one_mul])
  unfold d at hd
  rw [load_sub F x y z (bit S) (bit T),mul_one] at hd
  have htri := abs_add_le (load F x y z (bit S) - load F x y z (bit T)) (load F x y z (bit T))
  rw [sub_add_cancel] at htri
  linarith only [htri,hd,hl,hlocal T,mul_le_mul_of_nonneg_left hm h.nonneg,
    mul_le_mul_of_nonneg_left hc h.nonneg,mul_nonneg h.nonneg hs]

#print axioms extend_load
end
end Erdos585.Common
