/- Apache-2.0. Lifting signed rectangle estimates to bounded real weights. -/
import Transfer

open Finset
namespace Erdos585.Bands
noncomputable section

variable {I V : Type*} [Fintype I] [DecidableEq V]

/-- The signed bilinear form, with the two endpoints kept in order. -/
def bil (x y : I → V) (σ : I → ℝ) (f g : V → ℝ) : ℝ :=
  ∑ i, σ i * f (x i) * g (y i)

/-- Rectangle testing with two independent nonnegative scales. -/
def Rect (x y : I → V) (σ : I → ℝ) (α : ℝ) : Prop :=
  ∀ S T : Finset V, ∀ a b : ℝ, 0 ≤ a → 0 ≤ b →
    |bil x y σ (Energy.bit S) (Energy.bit T)| * a * b ≤
      α * (a^2 * (S.card : ℝ) + b^2 * (T.card : ℝ))

theorem rect_of_sq (x y : I → V) (σ : I → ℝ) (α : ℝ) (hα : 0 ≤ α)
    (h : ∀ S T : Finset V, (bil x y σ (Energy.bit S) (Energy.bit T))^2 ≤
      α^2 * S.card * T.card) : Rect x y σ α := by
  intro S T a b _ _
  apply le_of_sq_le_sq _ (by positivity)
  rw [mul_pow, mul_pow, sq_abs]
  apply (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_right (h S T) (sq_nonneg a)) (sq_nonneg b)).trans
  have h₁ : 0 ≤ α^2 * (a^2 * (S.card : ℝ))^2 := by positivity
  have h₂ : 0 ≤ α^2 * (b^2 * (T.card : ℝ))^2 := by positivity
  have h₃ : 0 ≤ α^2 * a^2 * b^2 * (S.card : ℝ) * T.card := by positivity
  linarith only [h₁, h₂, h₃]

omit [DecidableEq V] in
lemma bil_swap (x y : I → V) (σ : I → ℝ) (f g : V → ℝ) :
    bil x y σ f g = bil y x σ g f := by
  apply sum_congr rfl
  intro i _
  ring

private def row (x y : I → V) (σ : I → ℝ) (g : V → ℝ) (v : V) : ℝ :=
  ∑ i, if x i = v then σ i * g (y i) else 0

private lemma by_rows (x y : I → V) (σ : I → ℝ) (S : Finset V) (f g : V → ℝ)
    (hf : ∀ v, v ∉ S → f v = 0) :
    bil x y σ f g = ∑ v ∈ S, row x y σ g v * f v := by
  unfold bil row
  simp_rw [sum_mul]
  rw [sum_comm (s := S)]
  apply sum_congr rfl
  intro i _
  simp_rw [ite_mul, zero_mul]
  rw [sum_ite_eq]
  by_cases h : x i ∈ S
  · rw [ite_eq_left h]; ring
  · rw [ite_eq_right h, hf _ h, mul_zero, zero_mul]

private lemma by_bits (x y : I → V) (σ : I → ℝ) (S : Finset V) (g : V → ℝ)
    {U : Finset V} (hU : U ⊆ S) :
    bil x y σ (Energy.bit U) g = ∑ v ∈ S, row x y σ g v * Energy.bit U v := by
  apply by_rows
  intro v hv
  exact ite_eq_right (fun h => hv (hU h))

/-- Separate positive and negative row sums, preserving cancellation
among all the edges incident to the same row. -/
private lemma one_side (x y : I → V) (σ : I → ℝ) (S : Finset V) (f g : V → ℝ)
    (a t C : ℝ) (ha : 0 ≤ a) (ht : 0 ≤ t)
    (hf : ∀ v, |f v| ≤ a * Energy.bit S v)
    (h : ∀ U ⊆ S, |bil x y σ (Energy.bit U) g| * a * t ≤ C) :
    |bil x y σ f g| * t ≤ 2 * C := by
  let P := S.filter fun v => 0 ≤ row x y σ g v
  let N := S.filter fun v => ¬0 ≤ row x y σ g v
  have hP : P ⊆ S := filter_subset _ _
  have hN : N ⊆ S := filter_subset _ _
  have he : (∑ v ∈ S, |row x y σ g v|) =
      bil x y σ (Energy.bit P) g - bil x y σ (Energy.bit N) g := by
    rw [by_bits x y σ S g hP, by_bits x y σ S g hN, ← sum_sub_distrib]
    apply sum_congr rfl
    intro v hv
    by_cases hv' : 0 ≤ row x y σ g v
    · simp [P, N, Energy.bit, hv, hv', not_lt.mpr hv', abs_of_nonneg hv']
    · simp [P, N, Energy.bit, hv, hv', abs_of_neg (lt_of_not_ge hv')]
  have hz (v : V) (hv : v ∉ S) : f v = 0 := by
    have hh := hf v
    simp [Energy.bit, hv] at hh
    exact hh
  have hrow : |bil x y σ f g| ≤ (∑ v ∈ S, |row x y σ g v|) * a := by
    rw [by_rows x y σ S f g hz, sum_mul]
    refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum ?_)
    intro v hv
    rw [abs_mul]
    apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
    simpa [Energy.bit, hv] using hf v
  rw [he] at hrow
  have hu := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right
    (le_abs_self (bil x y σ (Energy.bit P) g)) ha) ht
  have hl := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right
    (neg_le_abs (bil x y σ (Energy.bit N) g)) ha) ht
  linarith only [h P hP, h N hN, hu, hl, mul_le_mul_of_nonneg_right hrow ht]

/-- Bounded signed weights on two prescribed supports cost at most four
times the rectangle bound, by separating signs once on each side. -/
theorem weighted_rect (x y : I → V) (σ : I → ℝ) (α : ℝ) (hα : 0 ≤ α)
    (h : Rect x y σ α) (S T : Finset V) (f g : V → ℝ)
    (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hf : ∀ v, |f v| ≤ a * Energy.bit S v)
    (hg : ∀ v, |g v| ≤ b * Energy.bit T v) :
    |bil x y σ f g| ≤ 4*α*(a^2 * (S.card : ℝ) + b^2 * (T.card : ℝ)) := by
  let C := α * (a^2 * (S.card : ℝ) + b^2 * (T.card : ℝ))
  have H (U : Finset V) (hU : U ⊆ S) : |bil x y σ (Energy.bit U) g| * a ≤ 2 * C := by
    rw [bil_swap]
    apply one_side y x σ T g (Energy.bit U) b a C hb ha hg
    intro W hW
    rw [bil_swap, mul_right_comm]
    apply (h U W a b ha hb).trans
    exact mul_le_mul_of_nonneg_left (add_le_add
      (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr (card_le_card hU)) (sq_nonneg a))
      (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr (card_le_card hW)) (sq_nonneg b))) hα
  have hfg := one_side x y σ S f g a 1 (2*C) ha zero_le_one hf
    (fun U hU => by rw [mul_one]; exact H U hU)
  rw [mul_one] at hfg
  unfold C at hfg
  linarith only [hfg]

#print axioms rect_of_sq
#print axioms weighted_rect

end
end Erdos585.Bands
