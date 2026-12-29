/- Apache-2.0. Recovering signed energy and all cut errors from the same word. -/
import Frame
import Transfer

open Finset Matrix
namespace Erdos585.Rademacher
open Erdos585.Energy
noncomputable section
variable {I : Type*} [Fintype I] [DecidableEq I]

lemma atom_eval (P : Matrix I I ℝ) (F : Finset I) (a : I → ℝ) (t : I → I)
    (w : I → Bool) (v : I → ℝ) :
    v ⬝ᵥ ((∑ j, sgn w j • atom P F a t j) *ᵥ v) =
      ∑ i ∈ F, a i * sgn w (t i) * ((P *ᵥ v) i)^2 := by
  rw [Matrix.sum_mulVec, dotProduct_sum, ← sum_fiberwise F t
    (fun i => a i * sgn w (t i) * ((P *ᵥ v) i)^2)]
  apply sum_congr rfl
  intro j _
  rw [smul_mulVec, dotProduct_smul, smul_eq_mul]
  change sgn w j * ∑ r, v r * (atom P F a t j *ᵥ v) r = _
  simp only [atom_mulVec, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i hi
  rw [(mem_filter.mp hi).2, sq]
  change _ = a i * sgn w j * ((∑ r, P i r * v r) * (P *ᵥ v) i)
  rw [sum_mul, mul_sum]
  apply sum_congr rfl
  intro r _
  ring

lemma route_eval (P : Matrix I I ℝ) (F : Finset I) (a : I → ℝ) (t : I → I)
    (w : I → Bool) (v : I → ℝ) :
    (∑ r, (∑ j, sgn w j * route P F a t r j) * v r) =
      ∑ i ∈ F, a i * sgn w (t i) * (P *ᵥ v) i := by
  rw [← sum_fiberwise F t (fun i => a i * sgn w (t i) * (P *ᵥ v) i)]
  simp only [route, mul_sum, sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  rw [sum_comm]
  apply sum_congr rfl
  intro i hi
  rw [(mem_filter.mp hi).2]
  change _ = a i * sgn w j * ∑ r, P i r * v r
  rw [mul_sum]
  apply sum_congr rfl
  intro r _
  ring

variable {V : Type*} [DecidableEq V]
theorem route_cut (P : Matrix I I ℝ) (F : Finset I) (a : I → ℝ) (t : I → I)
    (w : I → Bool) (x y : I → V) (β : ℝ)
    (hp : ∀ f : V → ℝ, ∀ i∈F, (P *ᵥ grad x y f) i = grad x y f i)
    (hr : ∀ r, |∑ j, sgn w j * route P F a t r j| ≤ β) (B : Finset V) :
    |∑ i∈F, a i * sgn w (t i) * grad x y (bit B) i| ≤ β * cut univ x y B := by
  have h := route_eval P F a t w (grad x y (bit B))
  rw [show (∑ i∈F, a i * sgn w (t i) * grad x y (bit B) i) =
          ∑ i∈F, a i * sgn w (t i) * (P *ᵥ grad x y (bit B)) i from
        sum_congr rfl fun i hi => by rw [hp _ i hi],
    ← h, cut, mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro r _
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_right (hr r) (abs_nonneg _)

theorem route_degree (P : Matrix I I ℝ) (F : Finset I) (a : I → ℝ) (t : I → I)
    (w : I → Bool) (x y : I → V) (β : ℝ)
    (hp : ∀ f : V → ℝ, ∀ i∈F, (P *ᵥ grad x y f) i = grad x y f i)
    (hr : ∀ r, |∑ j, sgn w j * route P F a t r j| ≤ β)
    (hs : ∀ v, (∀ i, x i ≠ v) ∨ (∀ i, y i ≠ v)) (v : V) :
    |∑ i ∈ F.filter (fun i => x i = v ∨ y i = v), a i * sgn w (t i)| ≤
      β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ) := by
  have hh := route_cut P F a t w x y β hp hr {v}
  obtain ⟨c,hc,hg⟩ : ∃ c : ℝ, |c| = 1 ∧
      ∀ i, grad x y (bit {v}) i = if x i = v ∨ y i = v then c else 0 := by
    rcases hs v with hx | hy
    · refine ⟨-1, by norm_num, fun i => ?_⟩
      by_cases he : y i = v <;> simp [grad, bit, hx i, he]
    · refine ⟨1, by norm_num, fun i => ?_⟩
      by_cases he : x i = v <;> simp [grad, bit, hy i, he]
  have hcut : cut univ x y {v} = ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ) := by
    change ∑ i, |grad x y (bit {v}) i| = _
    rw [← sum_boole]
    apply sum_congr rfl
    intro i _
    rw [hg]
    split <;> simp [hc]
  have heq : (∑ i∈F, a i * sgn w (t i) * grad x y (bit {v}) i) =
      (∑ i ∈ F.filter (fun i => x i = v ∨ y i = v), a i * sgn w (t i)) * c := by
    rw [sum_mul, sum_filter]
    apply sum_congr rfl
    intro i _
    rw [hg]
    split <;> simp
  rwa [heq, abs_mul, hc, mul_one, hcut] at hh

#print axioms atom_eval
#print axioms route_eval
#print axioms route_cut
#print axioms route_degree
end
end Erdos585.Rademacher
