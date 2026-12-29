/- Apache-2.0. Variance of grouped signs after smoothing by a probability mass. -/
import Frame

open Finset
namespace Erdos585.Rademacher
variable {V I J : Type*}

lemma grouped_variance [Fintype J] [DecidableEq J] (F : Finset I)
    (s : I → ℝ) (t : I → J) (L : ℕ) (hs : ∀ i ∈ F, |s i| ≤ 1)
    (ht : ∀ j, #(F.filter (fun i => t i = j)) ≤ L) (g : I → ℝ) :
    (∑ j, (∑ i ∈ F.filter (fun i => t i = j), s i * g i)^2) ≤
      (L : ℝ) * ∑ i ∈ F, (g i)^2 := by
  rw [← sum_fiberwise F t (fun i => (g i)^2), mul_sum]
  apply sum_le_sum
  intro j _
  apply (sum_mul_sq_le_sq_mul_sq _ s g).trans
  apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => sq_nonneg _)
  calc
    _ ≤ ∑ _i ∈ F.filter (fun i => t i = j), (1 : ℝ) := by
      apply sum_le_sum
      intro i hi
      rw [← sq_abs]
      exact (pow_le_pow_left₀ (abs_nonneg _) (hs i (mem_filter.mp hi).1) 2).trans
        (one_pow _).le
    _ ≤ L := by
      rw [sum_const,nsmul_eq_mul,mul_one]
      exact_mod_cast ht j

variable [Fintype V]

/-- Counting both endpoint incidences on a host bounds the contribution
    of any subset of its edges, including multiplicities. -/
theorem endpoint_square_bound [DecidableEq V] (F H : Finset I) (hF : F ⊆ H)
    (x y : I → V) (a : V → ℝ) :
    (∑ i ∈ F, ((a (x i))^2 + (a (y i))^2)) ≤
      ∑ v, ((#(H.filter (fun i => x i = v)) : ℝ) + #(H.filter (fun i => y i = v))) *
        (a v)^2 := by
  have he (z : I → V) : (∑ i ∈ H, (a (z i))^2) =
      ∑ v, (#(H.filter (fun i => z i = v)) : ℝ) * (a v)^2 := by
    rw [← sum_fiberwise H z (fun i => (a (z i))^2)]
    apply sum_congr rfl
    intro v _
    have hv : ∀ i ∈ H.filter (fun i => z i = v), (a (z i))^2 = (a v)^2 :=
      fun _ hi => congrArg (fun b => (a b)^2) (mem_filter.mp hi).2
    rw [sum_eq_card_nsmul hv,nsmul_eq_mul]
  apply (sum_le_sum_of_subset_of_nonneg hF (fun i _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _))).trans_eq
  simp only [sum_add_distrib,he,add_mul]

/-- If each independent sign occurs at most L times, a probability mass
    bounded by q gives variance at most 2Lq divided by the minimum degree. -/
theorem walk_variance [Fintype J] [DecidableEq J] (F : Finset I) (x y : I → V)
    (s : I → ℝ) (t : I → J) (d μ : V → ℝ) (L : ℕ) (d₀ q : ℝ)
    (hd : 0 < d₀) (hv : ∀ v, d₀ ≤ d v) (hs : ∀ i ∈ F, |s i| ≤ 1)
    (ht : ∀ j, #(F.filter (fun i => t i = j)) ≤ L)
    (hm : ∀ v, 0 ≤ μ v) (hq : ∀ v, μ v ≤ q) (hp : ∑ v, μ v = 1)
    (hw : ∀ a : V → ℝ, (∑ i ∈ F, ((a (x i))^2 + (a (y i))^2)) ≤
      ∑ v, d v * (a v)^2) :
    ∑ j, (∑ i ∈ F.filter (fun i => t i = j),
      s i * (μ (x i) / d (x i) - μ (y i) / d (y i)))^2 ≤ 2 * L * q / d₀ := by
  let a (v : V) := μ v / d v
  have hw' : (∑ v, d v * (a v)^2) ≤ q / d₀ := by
    calc
      _ ≤ ∑ v, μ v * (q / d₀) := by
        apply sum_le_sum
        intro v _
        have hpos := hd.trans_le (hv v)
        have he : d v * a v = μ v := by
          rw [mul_comm,show a v = μ v / d v from rfl,div_mul_cancel₀ _ hpos.ne']
        rw [sq,← mul_assoc,he]
        exact mul_le_mul_of_nonneg_left
          (div_le_div₀ ((hm v).trans (hq v)) (hq v) hd (hv v)) (hm v)
      _ = q / d₀ := by rw [← sum_mul,hp,one_mul]
  apply (grouped_variance F s t L hs ht (fun i => a (x i) - a (y i))).trans
  calc
    _ ≤ (L : ℝ) * (2 * ∑ i ∈ F, ((a (x i))^2 + (a (y i))^2)) := by
      apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
      rw [mul_sum]
      apply sum_le_sum
      intro i _
      linarith only [sq_nonneg (a (x i) + a (y i))]
    _ ≤ (L : ℝ) * (2 * (q / d₀)) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left ((hw a).trans hw') (by norm_num))
        (Nat.cast_nonneg _)
    _ = _ := by ring

#print axioms endpoint_square_bound
#print axioms walk_variance
end Erdos585.Rademacher
