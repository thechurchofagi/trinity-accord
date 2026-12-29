/- Apache-2.0. Reverse trajectories have a specified first move.
   Sum only once over the remaining actual move counts. -/
import MoveWindow
import WordMass
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ} {t : ℕ}
    {C : Finset (List I)}

theorem first_move (hm : Mixed A t) (ha : ∀ i j, 0 ≤ A i j)
    (hr : ∀ i, ∑ j, A i j = 1) (hc : C ⊆ bag I (band t)) (x z : I) :
    (∑ l ∈ C.filter (fun l => l.head? = some z), pathWt A x l x) ≤
      A x z * (20 * rate I t) := by
  have hs : C.filter (fun l => l.head? = some z) ⊆ (bag I (far t)).image (List.cons z) := by
    intro l hl
    obtain ⟨hl,hz⟩ := mem_filter.mp hl
    have hlen := (bag_mem l (band t)).mp (hc hl)
    cases l with
    | nil => simp at hz
    | cons v l =>
      have hv : v = z := Option.some.inj hz
      subst v
      refine mem_image.mpr ⟨l,?_,rfl⟩
      rw [bag_mem,far,mem_Ico]
      rw [band,mem_Ico,List.length_cons] at hlen
      omega
  refine le_trans (sum_le_sum_of_subset_of_nonneg hs
    (fun l _ _ => pathWt_nonneg ha x l x)) ?_
  rw [sum_image]
  · simp only [pathWt,← mul_sum,bag_mass]
    exact mul_le_mul_of_nonneg_left (hm.upper ha hr z x 1) (ha x z)
  · intro l _ r _ h
    exact (List.cons.inj h).2

#print axioms first_move
end
end Erdos585.Switching
