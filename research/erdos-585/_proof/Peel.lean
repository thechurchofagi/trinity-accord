/- Apache-2.0. A rectangular discrepancy bound yields a graph-size-independent
   quadratic-form bound, by recursively peeling the largest amplitudes. -/
import Layers
import WeightedRect
namespace Erdos585.Bands
open Energy Finset
noncomputable section
variable {I V : Type*} [Fintype I] [Fintype V] [DecidableEq V]

private lemma near (x y : I → V) (σ : I → ℝ) (α R C : ℝ)
    (hα : 0 ≤ α) (hr : Rect x y σ α)
    (hcap : ∀ f : V → ℝ, 4*α*R^2 * mass univ f ≤ C * vol univ x y f)
    {f g : V → ℝ} (L : Layer R f) (K : Layer R g) :
    |bil x y σ L.top K.top| ≤ C * vol univ x y L.top + C * vol univ x y K.top := by
  apply (weighted_rect x y σ α hα hr L.S K.S _ _ _ _ L.ha K.ha L.bound K.bound).trans
  apply (mul_le_mul_of_nonneg_left (add_le_add L.count K.count)
    (show 0 ≤ 4*α by positivity)).trans
  linarith only [hcap L.top,hcap K.top]

omit [Fintype V] in
private lemma far (x y : I → V) (σ : I → ℝ) (R : ℝ)
    (hs : ∀i, |σ i| ≤ 1) (hR : 1 ≤ R)
    {f : V → ℝ} (L : Layer R f) (K : Layer R L.rest) :
    |bil x y σ L.top K.rest + bil x y σ K.rest L.top| ≤ (1/R)*vol univ x y L.top := by
  unfold bil vol
  rw [← sum_add_distrib,mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro i _
  have ht (a b : V) : |σ i * L.top a * K.rest b| ≤ 1/R * L.top a ^ 2 := by
    rw [mul_assoc,abs_mul]
    exact (mul_le_of_le_one_left (abs_nonneg _) (hs i)).trans (L.far hR K a b)
  rw [mul_add,mul_right_comm (σ i) (K.rest (x i))]
  exact (abs_add_le _ _).trans (add_le_add (ht _ _) (ht _ _))

omit [Fintype V] in
private lemma expand (x y : I → V) (σ : I → ℝ)
    {f : V → ℝ} {R : ℝ} (L : Layer R f) (K : Layer R L.rest) :
    bil x y σ f f = bil x y σ L.rest L.rest + bil x y σ L.top L.top +
    bil x y σ L.top K.top + bil x y σ K.top L.top +
    (bil x y σ L.top K.rest + bil x y σ K.rest L.top) := by
  unfold bil
  simp only [← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  rw [L.split (x i),L.split (y i),K.split (x i),K.split (y i)]
  ring

private lemma peel_rec (x y : I → V) (σ : I → ℝ) (α R C : ℝ)
    (hα : 0 ≤ α) (hR : 1 ≤ R) (hr : Rect x y σ α) (hs : ∀i, |σ i| ≤ 1)
    (hcap : ∀ f : V → ℝ, 4*α*R^2 * mass univ f ≤ C * vol univ x y f)
    (n : ℕ) (f : V → ℝ) (hn : #(nz f) ≤ n) (L : Layer R f) :
    |bil x y σ f f| + 2*C*vol univ x y L.top ≤ (6*C+1/R)*vol univ x y f := by
  induction n generalizing f with
  | zero =>
    have hf : f = 0 := by
      funext v
      by_contra h
      have hi : v ∈ nz f := mem_filter.mpr ⟨mem_univ _,h⟩
      exact (Nat.not_lt.mpr hn) (card_pos.mpr ⟨_,hi⟩)
    subst f
    simp [Layer.top,bil,vol]
  | succ n ih =>
    by_cases hz : f = 0
    · subst f; simp [Layer.top,bil,vol]
    obtain ⟨K⟩ := has_layer R hR L.rest
    have hi := ih L.rest (Nat.le_of_lt_succ (lt_of_lt_of_le (L.smaller hz) hn)) K
    rw [expand x y σ L K,L.split_vol x y]
    have hb := near x y σ α R C hα hr hcap L L
    have hu := near x y σ α R C hα hr hcap L K
    have hv := near x y σ α R C hα hr hcap K L
    have ha := far x y σ R hs hR L K

    have aux (a b c d e : ℝ) : |a+b+c+d+e| ≤ |a|+|b|+|c|+|d|+|e| := by
      apply (abs_add_le _ _).trans
      apply add_le_add_left
      apply (abs_add_le _ _).trans
      apply add_le_add_left
      apply (abs_add_le _ _).trans
      exact add_le_add_left (abs_add_le _ _) _
    apply (add_le_add_left (aux _ _ _ _ _) _).trans
    linarith only [hi,ha,hb,hu,hv]

theorem peel (x y : I → V) (σ : I → ℝ) (α R C : ℝ)
    (hα : 0 ≤ α) (hR : 1 ≤ R) (hC : 0 ≤ C) (hr : Rect x y σ α) (hs : ∀i, |σ i| ≤ 1)
    (hcap : ∀ f : V → ℝ, 4*α*R^2 * mass univ f ≤ C * vol univ x y f)
    (f : V → ℝ) :
    |bil x y σ f f| ≤ (6*C+1/R)*vol univ x y f := by
  obtain ⟨L⟩ := has_layer R hR f
  apply le_trans _ (peel_rec x y σ α R C hα hR hr hs hcap _ f le_rfl L)
  exact le_add_of_nonneg_right (mul_nonneg (by positivity)
    (sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)))

#print axioms peel
end
end Erdos585.Bands
