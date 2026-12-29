/- Apache-2.0. Cycle switches on a weighted family of bipartite matchings. -/
import WalkSequence
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I]

def Q (p : Matrix I I ℝ) (σ : Equiv.Perm I) : Matrix I I ℝ :=
  Matrix.of fun i j => if i = j then 0 else p i (σ j) / (1 - p i (σ i))

def weight (p : Matrix I I ℝ) (σ : Equiv.Perm I) :=
  ∏ i, p i (σ i) * (1 - p i (σ i))

def pathWt (A : Matrix I I ℝ) : I → List I → I → ℝ
  | x, [], y => A x y
  | x, i::l, y => A x i * pathWt A i l y

def completions (p : Matrix I I ℝ) (S : Finset I) (a : I → I) :=
  univ.filter (fun σ : Equiv.Perm I => (∀ i ∈ S, σ i = a i) ∧ ∀ i, 0 < p i (σ i))

omit [Fintype I] [DecidableEq I] in
theorem pathWt_nonneg {A : Matrix I I ℝ} (ha : ∀ i j, 0 ≤ A i j) (x : I)
    (l : List I) (y : I) : 0 ≤ pathWt A x l y := by
  induction l generalizing x with
  | nil => exact ha _ _
  | cons i l ih => exact mul_nonneg (ha _ _) (ih i)

omit [Fintype I] in
theorem Q_nonneg {p : Matrix I I ℝ} (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (σ : Equiv.Perm I) (i j : I) : 0 ≤ Q p σ i j := by
  simp only [Q,Matrix.of_apply]
  split
  · exact le_rfl
  · exact div_nonneg (hp _ _) (sub_nonneg.mpr (hm _ _).le)

omit [DecidableEq I] in
theorem weight_nonneg {p : Matrix I I ℝ} (hp : ∀ i j, 0 ≤ p i j) (hm : ∀ i j, p i j < 1)
    (σ : Equiv.Perm I) : 0 ≤ weight p σ :=
  prod_nonneg fun _ _ => mul_nonneg (hp _ _) (sub_nonneg.mpr (hm _ _).le)

#print axioms pathWt_nonneg
#print axioms Q_nonneg
#print axioms weight_nonneg
end
end Erdos585.Switching
