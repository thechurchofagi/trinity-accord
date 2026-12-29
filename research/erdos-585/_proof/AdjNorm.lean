/- Apache-2.0. Polarization converts signed edge forms into an adjacency operator estimate. -/
import Peel
import Frame

namespace Erdos585.Bands
open Energy Matrix Finset
noncomputable section
variable {V I : Type*} [DecidableEq V] [Fintype V] [Fintype I]

def signedAdj (x y : I→V) (σ : I→ℝ) : Matrix V V ℝ :=
  Matrix.of fun v u => ∑ i, σ i *
    (bit {v} (x i) * bit {u} (y i) + bit {v} (y i) * bit {u} (x i))

lemma signed_adj_bil (x y : I → V) (σ : I → ℝ) (f g : V → ℝ) :
    f ⬝ᵥ (signedAdj x y σ *ᵥ g) = bil x y σ f g + bil x y σ g f := by
  have hb (z : V) (u : V → ℝ) : ∑ a, bit {a} z * u a = u z := by
    simp [bit]
  have hrow (a : V) : (signedAdj x y σ *ᵥ g) a = ∑ i, σ i *
      (bit {a} (x i) * g (y i) + bit {a} (y i) * g (x i)) := by
    change ∑ b, signedAdj x y σ a b * g b = _
    simp only [signedAdj, of_apply, sum_mul]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    simp only [mul_assoc, add_mul, ← mul_sum, sum_add_distrib, hb]
  change ∑ a, f a * (signedAdj x y σ *ᵥ g) a = _
  simp only [hrow, mul_sum]
  rw [sum_comm, bil, bil, ← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  calc
    _ = ∑ a, (σ i * (bit {a} (x i) * f a) * g (y i) +
         σ i * (bit {a} (y i) * f a) * g (x i)) := by
      apply sum_congr rfl
      intro a _
      ring
    _ = _ := by rw [sum_add_distrib, ← sum_mul, ← sum_mul, ← mul_sum, ← mul_sum, hb, hb]; ring

theorem signed_adj_norm (x y : I→V) (σ : I→ℝ) (K : ℝ) (hK : 0 ≤ K)
    (hq : ∀ f : V→ℝ, |bil x y σ f f| ≤ K * mass univ f) (v : V→ℝ) :
    (signedAdj x y σ *ᵥ v) ⬝ᵥ (signedAdj x y σ *ᵥ v) ≤ (2*K)^2 * (v ⬝ᵥ v) := by
  let w := signedAdj x y σ *ᵥ v
  have hb (c : ℝ) : c * (w ⬝ᵥ w) ≤ K * ((w ⬝ᵥ w) + c^2 * (v ⬝ᵥ v)) := by
    let p := fun a => w a + c * v a
    let q := fun a => w a - c * v a
    have he : bil x y σ p p - bil x y σ q q = 2*c * (w ⬝ᵥ w) := by
      have hw : w ⬝ᵥ w = bil x y σ w v + bil x y σ v w := signed_adj_bil x y σ w v
      rw [hw]
      unfold bil
      rw [← sum_sub_distrib, ← sum_add_distrib, mul_sum]
      apply sum_congr rfl
      intro i _
      unfold p q
      ring
    have hm : mass univ p + mass univ q = 2 * ((w ⬝ᵥ w) + c^2 * (v ⬝ᵥ v)) := by
      unfold mass dotProduct
      rw [← sum_add_distrib, mul_sum _ _ (c^2), ← sum_add_distrib, mul_sum]
      apply sum_congr rfl
      intro i _
      unfold p q
      ring
    have hi := (abs_le.mp (hq p)).2
    have hj := (abs_le.mp (hq q)).1
    linarith only [hi,hj,he,congrArg (K * ·) hm]
  change w ⬝ᵥ w ≤ _
  rcases hK.eq_or_lt with h | h
  · subst K
    simpa using hb 1
  · apply le_of_mul_le_mul_left _ h
    linarith only [hb (2*K)]

theorem signed_operator (x y : I → V) (σ : I → ℝ) (α R C : ℝ)
    (hα : 0 ≤ α) (hR : 1 ≤ R) (hC : 0 ≤ C) (hr : Rect x y σ α) (hs : ∀i, |σ i| ≤ 1)
    (hcap : ∀ f : V → ℝ, 4*α*R^2 * mass univ f ≤ C * vol univ x y f)
    (D : ℝ) (hD : 0 ≤ D) (hd : ∀ f : V→ℝ, vol univ x y f ≤ D * mass univ f)
    (v : V→ℝ) :
    (signedAdj x y σ *ᵥ v) ⬝ᵥ (signedAdj x y σ *ᵥ v) ≤
      (2*((6*C+1/R)*D))^2 * (v ⬝ᵥ v) := by
  have hR' : 0 < R := by linarith only [hR]
  apply signed_adj_norm x y σ ((6*C+1/R)*D) (by positivity) _ v
  intro f
  rw [mul_assoc]
  exact (peel x y σ α R C hα hR hC hr hs hcap f).trans
    (mul_le_mul_of_nonneg_left (hd f) (by positivity))

#print axioms signed_adj_norm
#print axioms signed_operator
end
end Erdos585.Bands
