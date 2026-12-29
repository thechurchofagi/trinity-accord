/- Apache-2.0. Obtaining the signing variance inputs from a gradient projection. -/
import Transfer
import Frame

open Finset Matrix
namespace Erdos585.Rademacher
open Erdos585.Energy
noncomputable section
variable {V I : Type*} [Fintype I]

/-- A bound on one gradient coordinate relative to full graph energy
controls both the projected column lengths and the projected row lengths. -/
theorem frame_bounds (P : Matrix I I ℝ) (x y : I → V) (ρ : ℝ) (hρ : 0 ≤ ρ)
    (hs : Pᵀ=P) (hg : ∀ i, ∃ f : V→ℝ, P i = grad x y f)
    (hp : ∀ f : V→ℝ, P *ᵥ grad x y f = grad x y f)
    (hle : ∀ (f : V → ℝ) i, (grad x y f i)^2 ≤ ρ * en univ x y f)
    (F : Finset I) :
    (∀ i∈F, ∑ r, (P i r)^2 ≤ ρ) ∧ (∀ r, ∑ i∈F, (P i r)^2 ≤ ρ) ∧
    (∀ v : I→ℝ, ∑ i∈F, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) := by
  have hfix : ∀ i, P *ᵥ P i = P i := by
    intro i
    obtain ⟨f,hf⟩ := hg i
    rw [hf,hp]
  have hrow : ∀ i, ∑ r, (P i r)^2 ≤ ρ := by
    intro i
    have hh : ∑ r, (P i r)^2 = P i i := by
      rw [show (∑ r, (P i r)^2) = (P *ᵥ P i) i from
        sum_congr rfl fun r _ => sq (P i r), hfix]
    obtain ⟨f,hf⟩ := hg i
    have hl := hle f i
    change (grad x y f i)^2 ≤ ρ * ∑ r, (grad x y f r)^2 at hl
    rw [← hf, hh] at hl
    rw [hh]
    by_contra! h
    exact (not_lt.mpr hl) (by rw [sq]; exact mul_lt_mul_of_pos_right h (lt_of_le_of_lt hρ h))
  refine ⟨fun i _ => hrow i, ?_, ?_⟩
  · intro r
    have hsymm (i : I) : P i r = P r i := by
      rw [← transpose_apply P r i, hs]
    simp_rw [hsymm]
    exact (sum_le_sum_of_subset_of_nonneg (subset_univ F) (fun _ _ _ => sq_nonneg _)).trans
      (hrow r)
  · intro v
    have hid : P *ᵥ (P *ᵥ v) = P *ᵥ v := by
      funext i
      change P i ⬝ᵥ (P *ᵥ v) = P i ⬝ᵥ v
      rw [dotProduct_mulVec, ← mulVec_transpose, hs, hfix]
    have hprod := dotProduct_transpose_mulVec P (P *ᵥ v) v
    rw [hs, hid] at hprod
    have hn : 0 ≤ (v - P *ᵥ v) ⬝ᵥ (v - P *ᵥ v) :=
      sum_nonneg fun _ _ => mul_self_nonneg _
    rw [sub_dotProduct, dotProduct_sub, dotProduct_sub, dotProduct_comm (P *ᵥ v) v] at hn
    apply (sum_le_sum_of_subset_of_nonneg (subset_univ F) (fun _ _ _ => sq_nonneg _)).trans
    simp only [sq]
    change (P *ᵥ v) ⬝ᵥ (P *ᵥ v) ≤ v ⬝ᵥ v
    linarith only [hn, hprod]

theorem leverage_of_poincare [DecidableEq V] (x y : I → V) (C d : ℝ)
    (hd : 0 < d)
    (hdeg : ∀ v, d ≤ ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (hp : Poincare univ x y C) (f : V → ℝ) (i : I) :
    (grad x y f i)^2 ≤ (4*C/d) * en univ x y f := by
  obtain ⟨a,ha⟩ := hp f
  have hb (v : V) : d * (f v - a)^2 ≤ C * en univ x y f := by
    apply (mul_le_mul_of_nonneg_right (hdeg v) (sq_nonneg _)).trans
    apply le_trans _ ha
    rw [← nsmul_eq_mul, ← sum_const, sum_filter]
    apply sum_le_sum
    intro j _
    dsimp only
    split
    · next hv =>
      rcases hv with hv | hv
      · rw [hv]; exact le_add_of_nonneg_right (sq_nonneg _)
      · rw [hv]; exact le_add_of_nonneg_left (sq_nonneg _)
    · exact add_nonneg (sq_nonneg _) (sq_nonneg _)
  rw [div_mul_eq_mul_div, le_div_iff₀ hd]
  unfold grad
  linarith only [hb (x i), hb (y i),
    mul_nonneg hd.le (sq_nonneg (f (x i) - a + (f (y i) - a)))]

#print axioms frame_bounds
#print axioms leverage_of_poincare
end
end Erdos585.Rademacher
