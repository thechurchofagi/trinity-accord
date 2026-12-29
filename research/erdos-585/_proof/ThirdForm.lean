/- Apache-2.0. The centered, smoothed cut form on the full edge space. -/
import ThreeTests
namespace Erdos585.Bands
open Erdos585.Rademacher Energy Matrix Finset
noncomputable section
variable {I V J : Type*} [Fintype J] [DecidableEq J] [DecidableEq I]

def run (U : V → J → ℝ) (w : J → Bool) (v : V) := ∑ j, sgn w j * U v j
def power (U : V → J → ℝ) (v : V) := ∑ j, (U v j)^2
def centered (U : V → J → ℝ) (w : J → Bool) (v : V) :=
  (run U w v)^2 - power U v

def thirdForm (x y : I → V) (U : V → J → ℝ) (w : J → Bool) : Matrix I I ℝ :=
  Matrix.diagonal fun i => centered U w (x i) + centered U w (y i)

omit [DecidableEq J] in
lemma third_symm (x y : I → V) (U : V → J → ℝ) (w : J → Bool) :
    (thirdForm x y U w)ᵀ = thirdForm x y U w := by
  simp [thirdForm]

theorem third_pure (x y : I → V) (U : V → J → ℝ) : Pure (thirdForm x y U) := by
  let Z (v : V) (a b : J) := if a=b then 0 else U v a * U v b
  refine Or.inr ⟨fun a b => Matrix.diagonal (fun i => Z (x i) a b + Z (y i) a b),?_,?_⟩
  · intro j
    simp [Z]
  · funext w
    ext i t
    by_cases h : i=t
    · subst t
      simp only [thirdForm,chaos,Matrix.sum_apply,Matrix.smul_apply,smul_eq_mul,
        diagonal_apply_eq,centered,run,power,square_centered,Z,mul_add,sum_add_distrib]
    · simp [thirdForm,chaos,Matrix.sum_apply,h]

omit [DecidableEq J] in
theorem third_eval [Fintype I] (x y : I → V) (U : V → J → ℝ) (β : ℝ)
    (hv : ∀ v, power U v ≤ β^2/4) (w : J → Bool) (g : V → ℝ) :
    weighted univ x y (run U w) g ≤ β^2/2 * en univ x y g +
      form (thirdForm x y U w) (grad x y g) := by
  unfold weighted en form dotProduct
  rw [Finset.mul_sum,← sum_add_distrib]
  apply sum_le_sum
  intro i _
  rw [thirdForm,mulVec_diagonal]
  change _ ≤ β^2/2 * (grad x y g i)^2 + _
  unfold centered
  linarith only [mul_le_mul_of_nonneg_right (hv (x i)) (sq_nonneg (grad x y g i)),
    mul_le_mul_of_nonneg_right (hv (y i)) (sq_nonneg (grad x y g i))]

theorem third_columns [Fintype I] (x y : I → V) (U : V → J → ℝ) (K : ℝ)
    (hb : ∀ w v, |run U w v| ≤ K) (w : J → Bool) (j : J) (z : I) :
    ∑ i, |delta (thirdForm x y U) w j i z| ≤ K^2 := by
  rw [sum_eq_single z]
  · simp only [delta,thirdForm,Matrix.smul_apply,Matrix.sub_apply,smul_eq_mul,
       Matrix.diagonal_apply_eq,centered]
    have hh (a : J → Bool) (v : V) : (run U a v)^2 ≤ K^2 := by
      simpa only [sq_abs] using pow_le_pow_left₀ (abs_nonneg _) (hb a v) 2
    apply abs_le.mpr
    constructor
    · linarith only [hh (flipAt j w) (x z),hh (flipAt j w) (y z),
        sq_nonneg (run U w (x z)),sq_nonneg (run U w (y z))]
    · linarith only [hh w (x z),hh w (y z),sq_nonneg (run U (flipAt j w) (x z)),
        sq_nonneg (run U (flipAt j w) (y z))]
  · intro i _ hi
    simp [delta,thirdForm,hi]
  · simp

theorem third_zero (x y : I → V) (U : V → J → ℝ) (w : J → Bool) (j : J) (i z : I)
    (hx : U (x z) j = 0) (hy : U (y z) j = 0) :
    delta (thirdForm x y U) w j i z = 0 := by
  have hv (v : V) (hz : U v j = 0) : run U w v = run U (flipAt j w) v := by
    exact sub_eq_zero.mp (by unfold run; rw [Rademacher.sum_flip,hz,mul_zero,mul_zero])
  by_cases h : i = z
  · subst i
    simp [delta,thirdForm,centered,hv _ hx,hv _ hy]
  · simp [delta,thirdForm,h]

#print axioms third_pure
#print axioms third_eval
#print axioms third_columns
#print axioms third_zero
end
end Erdos585.Bands
