/- Apache-2.0. Turn a full signing into a bisection preserving energy,
   flow and the two block-size caps. -/
import Available

namespace Erdos585.Common
open Bands Energy Finset SimpleGraph

/-- For every weight, a sign sum measures twice its positive part minus
    its total. Test this identity on squared gradients, cuts and blocks. -/
theorem bisect {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V} {b : V → V → B} {δ : ℝ} {m : ℕ}
    (h : Available F x y b (1/1000) δ)
    (hsize : ∀ c, Split.deg F (blockOf x y b) c ≤ 2*m) :
    ∃ R ⊆ F, Spectral F R x y ∧ FlowError F R x y univ δ ∧
      (∀ c, Split.deg R (blockOf x y b) c ≤ m) ∧
      (∀ c, Split.deg (F \ R) (blockOf x y b) c ≤ m) := by
  obtain ⟨σ,hs,_,hb,he,hf⟩ := h F Subset.rfl
  let R := F.filter fun i => σ i = 1
  have hR : R ⊆ F := filter_subset _ _
  have shift (f : Sym2 V → ℝ) : ∑ i ∈ F, σ i * f i =
      2 * (∑ i ∈ R, f i) - ∑ i ∈ F, f i := by
    unfold R
    rw [sum_filter,mul_sum,← sum_sub_distrib]
    apply sum_congr rfl
    intro i hi
    rcases (abs_eq (by norm_num : (0 : ℝ) ≤ 1)).mp (hs i hi) with h | h
    · rw [ite_eq_left h,h]; ring
    · rw [ite_eq_right (by rw [h]; norm_num : σ i ≠ 1),h]; ring
  have count (c : V × B) : Split.deg R (blockOf x y b) c ≤ m ∧
      Split.deg (F \ R) (blockOf x y b) c ≤ m := by
    let p := fun i => blockOf x y b i = c
    have hh := shift (fun i => if p i then 1 else 0)
    rw [sum_boole,sum_boole] at hh
    simp only [mul_ite,mul_one,mul_zero,← sum_filter] at hh
    have hh' : |2 * (#(R.filter p) : ℝ) - #(F.filter p)| ≤ 1 := by
      rw [← hh]
      exact hb c
    have h₁ : 2 * #(R.filter p) ≤ #(F.filter p) + 1 := by
      exact_mod_cast (show 2 * (#(R.filter p) : ℝ) ≤ #(F.filter p) + 1 by
        linarith only [(abs_le.mp hh').2])
    have h₂ : #(F.filter p) ≤ 2 * #(R.filter p) + 1 := by
      exact_mod_cast (show (#(F.filter p) : ℝ) ≤ 2 * #(R.filter p) + 1 by
        linarith only [(abs_le.mp hh').1])
    have heq : (F \ R).filter p = F.filter p \ R.filter p := by
      ext i
      simp only [mem_filter,mem_sdiff]
      tauto
    have hsum := card_sdiff_add_card_eq_card (filter_subset_filter p hR)
    have hbound : #(F.filter p) ≤ 2*m := hsize c
    change #(R.filter p) ≤ m ∧ #((F \ R).filter p) ≤ m
    rw [heq]
    omega
  refine ⟨R,hR,?_,?_,fun c => (count c).1,fun c => (count c).2⟩
  · intro f
    have ht := he f
    rw [shift] at ht
    exact ht
  · intro S _
    have ht := hf S
    rw [shift] at ht
    exact ht

#print axioms bisect
end Erdos585.Common
