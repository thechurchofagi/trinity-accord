/- Apache-2.0. Tests on an extra forbidden set and the union. -/
import Lemma71
namespace Erdos585.Link
open Energy Bands Common Matrix Finset
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U R : Finset V} {η : ℝ} {k : ℕ}

def massEn (H : SimpleGraph V) [DecidableRel H.Adj] (f : V → ℝ) :=
  (∑ v, ∑ w ∈ H.neighborFinset v, (f v - f w)^2)/2

def InvertibleBand (H : SimpleGraph V) [DecidableRel H.Adj] (L : (V → ℝ) → V → ℝ) :=
  Band H L ∧ ∀ k : ℕ, ∀ f, ∀ a : ℝ, ∃ w, (normAdj H ^ k) *ᵥ w = scale H (fun v => L f v - a) ∧
    w ⬝ᵥ w ≤ (144:ℝ)^k * (scale H (fun v => L f v - a) ⬝ᵥ scale H (fun v => L f v - a))

theorem zone_sub (H : SimpleGraph V) [DecidableRel H.Adj] (U R : Finset V) (f : V → ℝ) :
    zoneMass H (U ∪ R) f ≤ zoneMass H U f + zoneMass H R f := by
  unfold zoneMass
  rw [← sum_add_distrib]
  refine sum_le_sum fun v _ => ?_
  rw [← sum_add_distrib]
  refine sum_le_sum fun i _ => ?_
  rw [← add_mul]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  by_cases hu : i ∈ U <;> by_cases hr : i ∈ R <;> norm_num [bit,hu,hr]

omit [Fintype V] in
theorem load_sub (U R : Finset V) {w : V → ℝ} (h : ∀ i, 0 ≤ w i) :
    load w (U ∪ R) ≤ load w U + load w R :=
  (le_add_of_nonneg_right (sum_nonneg (s:=U ∩ R) (f:=w) fun i _ => h i)).trans_eq
    (sum_union_inter (s₁:=U) (s₂:=R) (f:=w))

theorem combine_test {L : (V → ℝ) → V → ℝ} (hb : Band H L)
    (hu : ∀ i, load (W H i) U ≤ η/2) (hr : ∀ i, load (W H i) R ≤ η/2)
    (hU : ∀ f, zoneMass H U (L f) ≤ η/2 * massEn H (L f))
    (hR : ∀ f, zoneMass H R (L f) ≤ η/2 * massEn H (L f)) :
    Avoid H (U ∪ R) η := by
  refine ⟨fun i => ?_,L,hb,fun f => ?_⟩
  · have hw (j) : 0 ≤ W H i j := by
      simp only [W,of_apply]
      split <;> positivity
    exact (load_sub U R hw).trans ((add_le_add (hu i) (hr i)).trans_eq (by ring))
  · exact (zone_sub H U R (L f)).trans ((add_le_add (hU f) (hR f)).trans_eq
      (by unfold massEn;ring))

theorem center {p : V → Prop} [DecidablePred p] {c : ℝ}
    (hs : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (hp : Gap H p c) (f : V → ℝ) :
    ∃ a, let x := fun v => f v - a
         scale H x ⬝ᵥ scale H x ≤ c * massEn H f := by
  obtain ⟨a,ha⟩ := hp f
  refine ⟨a,?_⟩
  simp only [massEn,energy_twice H p hs,mul_div_cancel_left₀ _ (by norm_num : (2:ℝ) ≠ 0),
    dotProduct,scale,←sq,mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)]
  exact ha

#print axioms combine_test
#print axioms center
end
end Erdos585.Link
