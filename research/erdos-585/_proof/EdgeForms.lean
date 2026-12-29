/- Apache-2.0. Signed edge energy and the centered mixed-energy test. -/
import ThreeTests

namespace Erdos585.Bands
open Erdos585.Rademacher Energy Finset Matrix
noncomputable section
variable {I V J : Type*}

def signs (a : I → ℝ) (t : I → J) (w : J → Bool) (i : I) : ℝ :=
  a i * sgn w (t i)

def firstForm [DecidableEq I] (a : I → ℝ) (t : I → J) (w : J → Bool) : Matrix I I ℝ :=
  Matrix.diagonal (signs a t w)

def inc [DecidableEq V] (x y : I → V) (v : V) (i : I) : ℝ :=
  Energy.bit {v} (x i) - Energy.bit {v} (y i)

/-- The unsigned kernel is the incidence Gram matrix weighted by inverse degrees. -/
def gram [Fintype V] [DecidableEq V] (x y : I → V) (d : V → ℝ) (i z : I) : ℝ :=
  ∑ v, (1/d v) * inc x y v i * inc x y v z

/-- Remove all pairs driven by the same sign, including distinct paired edges. -/
def secondForm [Fintype V] [DecidableEq V] [DecidableEq J]
    (x y : I → V) (d : V → ℝ) (a : I → ℝ) (t : I → J) (w : J → Bool) :
    Matrix I I ℝ :=
  Matrix.of fun i z => if t i = t z then 0 else signs a t w i * signs a t w z * gram x y d i z

lemma signs_abs (a : I → ℝ) (t : I → J) (w : J → Bool) (i : I) :
    |signs a t w i| = |a i| := by
  unfold signs sgn
  split <;> simp

lemma first_symm [DecidableEq I] (a : I → ℝ) (t : I → J) (w : J → Bool) :
    (firstForm a t w)ᵀ = firstForm a t w := by simp [firstForm]

lemma first_eval [Fintype I] [DecidableEq I] (a : I → ℝ) (t : I → J)
    (w : J → Bool) (l : I → ℝ) :
    Sign.Q univ (signs a t w) l = form (firstForm a t w) l := by
  unfold Sign.Q form firstForm
  apply sum_congr rfl
  intro i _
  rw [mulVec_diagonal]
  ring

lemma first_pure [DecidableEq I] [Fintype J] [DecidableEq J] (a : I → ℝ) (t : I → J) :
    Pure (firstForm a t) := by
  left
  refine ⟨fun j => Matrix.diagonal fun i => if t i = j then a i else 0, ?_⟩
  funext w
  ext i z
  by_cases hi : i = z
  · subst z
    simp [firstForm, series, Matrix.sum_apply, signs, mul_comm]
  · simp [firstForm, series, Matrix.sum_apply, diagonal_apply_ne _ hi]

lemma second_symm [Fintype V] [DecidableEq V] [DecidableEq J] (x y : I → V)
    (d : V → ℝ) (a : I → ℝ) (t : I → J) (w : J → Bool) :
    (secondForm x y d a t w)ᵀ = secondForm x y d a t w := by
  ext i z
  have he : gram x y d z i = gram x y d i z := by
    apply sum_congr rfl
    intro v _
    ring
  simp only [secondForm, transpose_apply, of_apply, he, eq_comm (a := t z),
    mul_comm (signs a t w z)]

lemma second_pure [Fintype V] [DecidableEq V] [Fintype J] [DecidableEq J]
    (x y : I → V) (d : V → ℝ) (a : I → ℝ) (t : I → J) :
    Pure (secondForm x y d a t) := by
  let A (j k : J) : Matrix I I ℝ := Matrix.of fun i z =>
    if t i = j then if t z = k then if t i = t z then 0 else a i * a z * gram x y d i z
    else 0 else 0
  right
  refine ⟨A, ?_, ?_⟩
  · intro j
    ext i z
    by_cases h : t i = j <;> by_cases g : t z = j <;> simp [A, h, g]
  · funext w
    ext i z
    simp only [chaos, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul,
      A, of_apply, mul_ite, mul_zero]
    by_cases h : t i = t z <;> simp [secondForm, signs, h]
    ring

private lemma center_groups [Fintype I] [Fintype J] [DecidableEq J] (t : I → J) (q : I → ℝ) :
    (∑ i, q i)^2 - ∑ j, (∑ i ∈ univ.filter (fun i => t i = j), q i)^2 =
      ∑ i, ∑ z, if t i = t z then 0 else q i * q z := by
  have hg : (∑ j, (∑ i ∈ univ.filter (fun i => t i = j), q i)^2) =
      ∑ i, q i * ∑ z ∈ univ.filter (fun z => t z = t i), q z := by
    rw [← sum_fiberwise univ t (fun i => q i * ∑ z ∈ univ.filter (fun z => t z = t i), q z)]
    apply sum_congr rfl
    intro j _
    rw [sq, Finset.sum_mul]
    apply sum_congr rfl
    intro i hi
    rw [(mem_filter.mp hi).2]
  rw [hg, sq, Finset.sum_mul, ← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  rw [sum_filter, Finset.mul_sum, Finset.mul_sum, ← sum_sub_distrib]
  apply sum_congr rfl
  intro z _
  by_cases h : t i = t z
  · simp [h]
  · simp [h, Ne.symm h]

variable [Fintype I] [Fintype V] [DecidableEq V]

private def edgeTerm (x y : I → V) (s l : I → ℝ) (v : V) (i : I) : ℝ :=
  s i * (inc x y v i * l i)

private lemma mixed_sum (x y : I → V) (s l : I → ℝ) (h : V → ℝ) :
    Sign.M univ s l (grad x y h) = ∑ v, h v * ∑ i, edgeTerm x y s l v i := by
  simp only [Sign.M, Finset.mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  have hi (v : V) : h v * edgeTerm x y s l v i =
      s i * l i * (h v * Energy.bit {v} (x i) - h v * Energy.bit {v} (y i)) := by
    unfold edgeTerm inc
    ring
  simp_rw [hi]
  rw [← Finset.mul_sum, sum_sub_distrib]
  simp [Energy.bit, grad, mul_ite]

omit [Fintype I] in
private lemma inc_energy (x y : I → V) (i : I) : ∑ v, (inc x y v i)^2 ≤ 2 := by
  calc
    _ ≤ ∑ v, (Energy.bit {v} (x i) + Energy.bit {v} (y i)) := by
      apply sum_le_sum
      intro v _
      by_cases hx : x i = v <;> by_cases hy : y i = v <;> norm_num [inc, Energy.bit, hx, hy]
    _ = 2 := by rw [sum_add_distrib]; norm_num [Energy.bit]

variable [Fintype J] [DecidableEq J]

private lemma centered_eval (x y : I → V) (d : V → ℝ) (a : I → ℝ) (t : I → J)
    (w : J → Bool) (l : I → ℝ) :
    let q := edgeTerm x y (signs a t w) l
    ∑ v, 1/d v * ((∑ i, q v i)^2 -
      ∑ j, (∑ i ∈ univ.filter (fun i => t i = j), q v i)^2) =
      form (secondForm x y d a t w) l := by
  intro q
  simp_rw [center_groups t, Finset.mul_sum]
  rw [sum_comm]
  change _ = ∑ i, l i * ∑ z, secondForm x y d a t w i z * l z
  apply sum_congr rfl
  intro i _
  rw [sum_comm, Finset.mul_sum]
  apply sum_congr rfl
  intro z _
  by_cases h : t i = t z
  · simp [secondForm, h]
  · simp only [secondForm, of_apply, ite_eq_right h, gram, Finset.mul_sum, Finset.sum_mul]
    apply sum_congr rfl
    intro v _
    unfold q edgeTerm
    ring

private lemma mean_bound (x y : I → V) (d : V → ℝ) (s : I → ℝ) (t : I → J)
    (ℓ : ℕ) (dmin β : ℝ) (hd : 0 < dmin) (hv : ∀ v, dmin ≤ d v)
    (ha : ∀ i, |s i| ≤ 1) (ht : ∀ j, #(univ.filter (fun i => t i = j)) ≤ ℓ)
    (hβ : 4*(ℓ : ℝ) ≤ β^2*dmin) (l : I → ℝ) :
    (∑ v, 1/d v * ∑ j, (∑ i ∈ univ.filter (fun i => t i = j), edgeTerm x y s l v i)^2) ≤
      β^2/2 * Sign.Eop univ l := by
  calc
    _ ≤ ∑ v, 1/dmin * ((ℓ : ℝ) * ∑ i, (inc x y v i * l i)^2) := by
      apply sum_le_sum
      intro v _
      exact mul_le_mul (one_div_le_one_div_of_le hd (hv v))
        (grouped_variance univ s t ℓ (fun i _ => ha i) ht (fun i => inc x y v i * l i))
        (sum_nonneg fun _ _ => sq_nonneg _) (by positivity)
    _ ≤ 1/dmin * ((ℓ : ℝ) * (2 * Sign.Eop univ l)) := by
      rw [← Finset.mul_sum, ← Finset.mul_sum, sum_comm]
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      rw [Sign.Eop, Finset.mul_sum]
      apply sum_le_sum
      intro i _
      simp only [mul_pow, ← Finset.sum_mul]
      exact mul_le_mul_of_nonneg_right (inc_energy x y i) (sq_nonneg _)
    _ = (2*(ℓ : ℝ)/dmin) * Sign.Eop univ l := by ring
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_right _ (Sign.Eop_nonneg univ l)
      rw [div_le_iff₀ hd]
      linarith only [hβ]

/-- The mixed energy is bounded by its grouped diagonal contribution plus
the centered second form. No assumption on the signs of the weights is needed. -/
theorem second_eval (x y : I → V) (d : V → ℝ) (a : I → ℝ) (t : I → J)
    (ℓ : ℕ) (dmin β : ℝ) (hd : 0 < dmin) (hv : ∀ v, dmin ≤ d v)
    (hvol : ∀ h : V → ℝ, vol univ x y h = ∑ v, d v * (h v)^2)
    (ha : ∀ i, |a i| ≤ 1) (ht : ∀ j, #(univ.filter (fun i => t i = j)) ≤ ℓ)
    (hβ : 4*(ℓ : ℝ) ≤ β^2*dmin) (w : J → Bool) (l : I → ℝ) (h : V → ℝ) :
    (Sign.M univ (signs a t w) l (grad x y h))^2 ≤
      vol univ x y h * (β^2/2 * Sign.Eop univ l + form (secondForm x y d a t w) l) := by
  let q := edgeTerm x y (signs a t w) l
  have hdv (v : V) := hd.trans_le (hv v)
  have hnn (v : V) (_ : v ∈ (univ : Finset V)) : 0 ≤ d v * (h v)^2 :=
    mul_nonneg (hdv v).le (sq_nonneg _)
  rw [mixed_sum, hvol]
  calc
    _ ≤ (∑ v, d v * (h v)^2) * ∑ v, 1/d v * (∑ i, q v i)^2 := by
      apply sum_sq_le_sum_mul_sum_of_sq_le_mul univ hnn
        (fun v _ => mul_nonneg (one_div_pos.mpr (hdv v)).le (sq_nonneg _))
      intro v _
      apply le_of_eq
      change (h v * ∑ i, q v i)^2 = _
      rw [mul_pow, mul_mul_mul_comm (d v), mul_one_div_cancel (hdv v).ne', one_mul]
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_left _ (sum_nonneg hnn)
      have hc := centered_eval x y d a t w l
      dsimp only at hc
      simp_rw [mul_sub] at hc
      rw [sum_sub_distrib] at hc
      have hm := mean_bound x y d (signs a t w) t ℓ dmin β hd hv
        (fun i => by rw [signs_abs]; exact ha i) ht hβ l
      unfold q
      linarith only [hc, hm]

#print axioms first_eval
#print axioms second_eval
#print axioms first_pure
#print axioms second_pure
#print axioms first_symm
#print axioms second_symm

end
end Erdos585.Bands
