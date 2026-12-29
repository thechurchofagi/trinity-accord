/- Apache-2.0. Separate the signed degree and bilinear terms in the edge form. -/
import WeightedRect
import Signing

namespace Erdos585.Bands
open Finset Energy
variable {V I : Type*} [Fintype V] [DecidableEq V] [Fintype I]

private lemma by_vertex (x y : I → V) (σ : I → ℝ) (hloop : ∀ i, x i ≠ y i)
    (f : V → ℝ) :
    (∑ i, σ i * ((f (x i))^2 + (f (y i))^2)) =
      ∑ v, (∑ i ∈ univ.filter (fun i => x i = v ∨ y i = v), σ i) * (f v)^2 := by
  simp_rw [sum_mul, sum_filter]
  rw [sum_comm (γ := V)]
  apply sum_congr rfl
  intro i _
  have he (v : V) : (if x i = v ∨ y i = v then σ i * (f v)^2 else 0) =
      (if x i = v then σ i * (f v)^2 else 0) + (if y i = v then σ i * (f v)^2 else 0) := by
    by_cases hx : x i = v
    · have hy : y i ≠ v := fun h => hloop i (hx.trans h.symm)
      simp [hx,hy]
    · simp [hx]
  simp_rw [he]
  rw [sum_add_distrib,sum_ite_eq,sum_ite_eq]
  simp [mul_add]

/-- The diagonal term is controlled by the signed degree at each vertex. -/
lemma diagonal_bound (x y : I → V) (σ : I → ℝ) (β : ℝ)
    (hloop : ∀ i, x i ≠ y i)
    (hd : ∀ v, |∑ i ∈ univ.filter (fun i => x i = v ∨ y i = v), σ i| ≤
      β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (f : V → ℝ) :
    |Sign.Q univ σ (grad x y f) + 2 * bil x y σ f f| ≤ β * vol univ x y f := by
  have he : Sign.Q univ σ (grad x y f) + 2 * bil x y σ f f =
      ∑ i, σ i * ((f (x i))^2 + (f (y i))^2) := by
    unfold Sign.Q grad bil
    rw [mul_sum, ← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    ring
  rw [he,by_vertex x y σ hloop,vol,mul_sum,by_vertex x y (fun _ => β) hloop]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro v _
  rw [abs_mul,abs_of_nonneg (sq_nonneg (f v)),sum_const,nsmul_eq_mul,mul_comm _ β]
  exact mul_le_mul_of_nonneg_right (hd v) (sq_nonneg _)

/-- Combine the signed degree and bilinear estimates on a difference of potentials. -/
theorem signed_high (x y : I → V) (σ : I → ℝ) (β : ℝ)
    (hloop : ∀ i, x i ≠ y i)
    (hd : ∀ v, |∑ i ∈ univ.filter (fun i => x i = v ∨ y i = v), σ i| ≤
      β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (ξ : ℝ) (hrect : ∀ f : V → ℝ, |bil x y σ f f| ≤ 2*ξ*vol univ x y f)
    (f g : V → ℝ) :
    |Sign.Q univ σ (grad x y f - grad x y g)| ≤
      (β + 4*ξ) * vol univ x y (fun v => g v - f v) := by
  let h (v : V) := g v - f v
  have he : Sign.Q univ σ (grad x y f - grad x y g) = Sign.Q univ σ (grad x y h) := by
    apply sum_congr rfl
    intro i _
    simp only [Pi.sub_apply,grad,h]
    ring
  rw [he]
  have hd' := abs_le.mp (diagonal_bound x y σ β hloop hd h)
  have hr := abs_le.mp (hrect h)
  change _ ≤ (β + 4*ξ) * vol univ x y h
  rw [abs_le]
  constructor <;> linarith only [hd'.1,hd'.2,hr.1,hr.2]

#print axioms diagonal_bound
#print axioms signed_high
end Erdos585.Bands
