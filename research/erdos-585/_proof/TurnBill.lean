/- Apache-2.0. The same account covers both depth classes of the
   endpoints from Lemma 6.2(ii). -/
import TurnIterate
import TurnScale
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

variable {X Z : Finset V} {k a c : ℝ} {t₁ t₂ : ℕ}

lemma class_budget (hsym : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (hr : ∀ z, (#(R z):ℝ) ≤ q) (hq : 0 ≤ q)
    (i : V) (hi : (#(Energy.ball H i (2*s)):ℝ) ≤ k)
    (hx : ∀ v, (#(X ∩ Energy.ball H v (2*t)):ℝ) ≤ a) (ha : 0 ≤ a) (b : ℕ) :
    (∑ x ∈ X, budget H R b s t x i) ≤ a / (b:ℝ)^t * q * k := by
  unfold budget charge
  rw [← sum_div,div_mul_eq_mul_div,div_mul_eq_mul_div]
  exact div_le_div_of_nonneg_right
    (total_charge R hsym hr (Energy.ball H i (2*s)) hi hx ha hq) (by positivity)

def depth (X : Finset V) (t₁ t₂ : ℕ) (v : V) := if v ∈ X then t₁ else t₂

theorem both_classes (hsym : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (hr : ∀ z, (#(R z):ℝ) ≤ q) (hq : 0 ≤ q)
    (hi : ∀ i, (#(Energy.ball H i (2*s)):ℝ) ≤ k)
    (hx : ∀ v, (#(X ∩ Energy.ball H v (2*t₁)):ℝ) ≤ a) (ha : 0 ≤ a)
    (hz : ∀ v, (#(Z ∩ Energy.ball H v (2*t₂)):ℝ) ≤ c) (hc : 0 ≤ c)
    (hd : Disjoint X Z)
    (hcost : 2 * (a/(b:ℝ)^t₁ + c/(b:ℝ)^t₂) * q * k ≤ 1/16) (i : V) :
    (∑ x ∈ X ∪ Z, budget H R b s (depth X t₁ t₂ x) x i) ≤ 1/16 := by
  have h₁ := class_budget hsym hr hq i (hi i) hx ha b
  have h₂ := class_budget hsym hr hq i (hi i) hz hc b
  rw [sum_union hd]
  have e₁ : (∑ x ∈ X, budget H R b s (depth X t₁ t₂ x) x i) =
      ∑ x ∈ X, budget H R b s t₁ x i := by
    apply sum_congr rfl
    intro x he
    simp [depth,he]
  have e₂ : (∑ x ∈ Z, budget H R b s (depth X t₁ t₂ x) x i) =
      ∑ x ∈ Z, budget H R b s t₂ x i := by
    apply sum_congr rfl
    intro x he
    simp [depth,disjoint_right.mp hd he]
  rw [e₁,e₂]
  linarith only [h₁,h₂,hcost]

#print axioms class_budget
#print axioms both_classes
end
end Erdos585.Separate
