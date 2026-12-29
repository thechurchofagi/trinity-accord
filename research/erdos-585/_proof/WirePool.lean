/- Apache-2.0. Double counting the surviving internal edges in a pool. -/
import Lemma72
import GrowPoolSample

namespace Erdos585.Wiring
open Finset SimpleGraph
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
  [DecidableRel H.Adj] {J Z : Finset V} {d η : ℝ}

private lemma pool_sum (hu : ∀ v, (H.degree v:ℝ) ≤ 2*d) (A B : Finset V) :
    (∑ v ∈ A, (#(H.neighborFinset v ∩ B):ℝ)) ≤ #B * (2*d) := by
  have h (v : V) : (#(H.neighborFinset v ∩ B):ℝ) =
      ∑ u ∈ B, if H.Adj u v then (1:ℝ) else 0 := by
    rw [sum_boole]
    congr 2
    ext u
    simp only [mem_inter,mem_neighborFinset,mem_filter]
    exact ⟨fun ⟨h,g⟩ => ⟨g,h.symm⟩,fun ⟨g,h⟩ => ⟨h.symm,g⟩⟩
  simp_rw [h]
  rw [sum_comm,← nsmul_eq_mul,← sum_const]
  apply sum_le_sum
  intro u _
  rw [sum_boole]
  apply le_trans _ (hu u)
  apply Nat.cast_le.mpr
  rw [← card_neighborFinset_eq_degree]
  exact card_le_card fun _ hv => (H.mem_neighborFinset _ _).mpr (mem_filter.mp hv).2

theorem pool_left [Nonempty V] (hj : Link.PoolRows H d η J) (hl : 512 ≤ η*d)
    (hu : ∀ v, (H.degree v:ℝ) ≤ 2*d) (hd : 1 ≤ d)
    (hz : (#Z:ℝ) * d^2 ≤ Fintype.card V) :
    4 * #(J \ Z) < ∑ v ∈ J \ Z, #(H.neighborFinset v ∩ (J \ Z)) := by
  have hd' : 0 < d := zero_lt_one.trans_le hd
  have hmin (v : V) : 16 ≤ (#(H.neighborFinset v ∩ J):ℝ) := by
    linarith only [hl,(hj v).1]
  have hsize := (sum_le_sum (s:=univ) fun v _ => hmin v).trans (pool_sum hu univ J)
  rw [sum_const,card_univ,nsmul_eq_mul] at hsize
  have hcard : (#J:ℝ) ≤ #(J \ Z) + (#Z:ℝ) := by
    exact_mod_cast (card_le_card_sdiff_add_card (s:=J) (t:=Z))
  have hz' : (#Z:ℝ)*d ≤ (#Z:ℝ)*d^2 :=
    mul_le_mul_of_nonneg_left (le_self_pow₀ hd (by decide)) (by positivity)
  have hpos : 0 < (Fintype.card V:ℝ) := by positivity
  have hcost : (#Z:ℝ) * (2*d) < 12*(#(J \ Z):ℝ) := by
    apply lt_of_mul_lt_mul_right _ hd'.le
    linarith only [hsize,hz,hz',hpos,mul_le_mul_of_nonneg_right hcard hd'.le]
  have hrow (v : V) : 16 ≤ (#(H.neighborFinset v ∩ (J \ Z)):ℝ) +
      (#(H.neighborFinset v ∩ Z):ℝ) := by
    have hsub : H.neighborFinset v ∩ J ⊆
        (H.neighborFinset v ∩ (J \ Z)) ∪ (H.neighborFinset v ∩ Z) := by
      intro i hi
      obtain ⟨hn,hj'⟩ := mem_inter.mp hi
      by_cases hi' : i ∈ Z
      · exact mem_union_right _ (mem_inter.mpr ⟨hn,hi'⟩)
      · exact mem_union_left _ (mem_inter.mpr ⟨hn,mem_sdiff.mpr ⟨hj',hi'⟩⟩)
    apply (hmin v).trans
    exact_mod_cast (card_le_card hsub).trans (card_union_le _ _)
  have htot := sum_le_sum (s:=J \ Z) fun v _ => hrow v
  rw [sum_const,nsmul_eq_mul,sum_add_distrib] at htot
  have ht : 4 * (#(J \ Z):ℝ) <
      ∑ v ∈ J \ Z, (#(H.neighborFinset v ∩ (J \ Z)):ℝ) := by
    linarith only [htot,pool_sum hu (J \ Z) Z,hcost]
  exact_mod_cast ht

#print axioms pool_left
end Erdos585.Wiring
