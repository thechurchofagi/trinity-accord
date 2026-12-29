/- Apache-2.0. Matrix concentration for homogeneous functions on a finite cube. -/
import MatrixMoment

open Finset Matrix
namespace Erdos585.Rademacher
noncomputable section
variable {I J : Type*} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]

def delta (M : (J → Bool) → Matrix I I ℝ) (w : J → Bool) (j : J) :=
  (1/2:ℝ) • (M w - M (flipAt j w))

omit [Fintype I] [DecidableEq I] [Fintype J] in
lemma delta_symm (M : (J → Bool) → Matrix I I ℝ) (hs : ∀ w, (M w)ᵀ = M w)
    (w : J → Bool) (j : J) : (delta M w j)ᵀ = delta M w j := by
  simp only [delta,transpose_smul,transpose_sub,hs]

omit [Fintype I] [DecidableEq I] [Fintype J] in
lemma delta_flip (M : (J → Bool) → Matrix I I ℝ) (w : J → Bool) (j : J) :
    delta M (flipAt j w) j = -delta M w j := by
  have he : flipAt j (flipAt j w) = w := by
    change toggle j (toggle j w) = w
    funext i
    by_cases h : i = j <;> simp [toggle,h]
  rw [delta,delta,he, ← smul_neg,neg_sub]

private lemma delta_pair (M : (J → Bool) → Matrix I I ℝ)
    (hs : ∀ w, (M w)ᵀ = M w) (j : J) (k : ℕ) :
    (∑ w, trace (delta M w j * (M w)^(2*k+1))) ≤
    (2*k+1:ℝ) * ∑ w, trace (delta M w j * delta M w j * (M w)^(2*k)) := by
  rw [Finset.mul_sum]
  apply sum_paired_le (flipAt j)
  intro w
  have hd : M w - M (flipAt j w) = (2:ℝ) • delta M w j := by
    rw [delta,smul_smul]; norm_num
  have h := trace_odd_diff _ _ _ (delta_symm M hs w j) (hs w) (hs (flipAt j w)) hd k
  rw [delta_flip,Matrix.neg_mul,trace_neg, ← sub_eq_add_neg, Matrix.neg_mul, Matrix.mul_neg,
    neg_neg,← mul_add]
  exact h

theorem flip_step (M : (J → Bool) → Matrix I I ℝ)
    (hs : ∀ w, (M w)ᵀ = M w) (d ρ : ℝ) (hd : 1 ≤ d)
    (hM : ∀ w, ∑ j, delta M w j = d • M w)
    (hv : ∀ w, ∀ v : I → ℝ, (∑ j, (delta M w j *ᵥ v) ⬝ᵥ (delta M w j *ᵥ v)) ≤ ρ * (v ⬝ᵥ v))
    (k : ℕ) :
    (∑ w, trace ((M w)^(2*(k+1)))) ≤
    (2*k+1:ℝ) * ρ * ∑ w, trace ((M w)^(2*k)) := by
  calc
    _ ≤ ∑ w, ∑ j, trace (delta M w j * (M w)^(2*k+1)) := by
      apply sum_le_sum
      intro w _
      rw [← trace_sum, ← Matrix.sum_mul,hM,Matrix.smul_mul,trace_smul,smul_eq_mul,
        ← pow_succ',show 2*k+1+1=2*(k+1) by omega]
      exact le_mul_of_one_le_left (trace_even_nn _ (hs w) _) hd
    _ ≤ ∑ j, (2*k+1:ℝ) * ∑ w, trace (delta M w j * delta M w j * (M w)^(2*k)) := by
      rw [sum_comm]
      exact sum_le_sum fun j _ => delta_pair M hs j k
    _ ≤ _ := by
      rw [← Finset.mul_sum, sum_comm, mul_assoc, Finset.mul_sum _ _ ρ]
      exact mul_le_mul_of_nonneg_left
        (sum_le_sum fun w _ => variance_trace _ _ ρ (delta_symm M hs w) (hs w) (hv w) k)
        (by positivity)

theorem flip_moment (M : (J → Bool) → Matrix I I ℝ)
    (hs : ∀ w, (M w)ᵀ = M w) (d ρ : ℝ) (hd : 1 ≤ d) (hρ : 0 ≤ ρ)
    (hM : ∀ w, ∑ j, delta M w j = d • M w)
    (hv : ∀ w, ∀ v : I → ℝ, (∑ j, (delta M w j *ᵥ v) ⬝ᵥ (delta M w j *ᵥ v)) ≤ ρ * (v ⬝ᵥ v))
    (p : ℕ) :
    ∑ w : J → Bool, trace ((M w)^(2*p)) ≤
    (Fintype.card (J → Bool) : ℝ) * Fintype.card I * ((2*p:ℝ)*ρ)^p := by
  suffices H : ∀ k : ℕ, k ≤ p → ∑ w : J → Bool, trace ((M w)^(2*k)) ≤
      (Fintype.card (J → Bool) : ℝ) * Fintype.card I * ((2*p:ℝ)*ρ)^k from H p le_rfl
  intro k
  induction k with
  | zero => intro _; simp [trace_one, nsmul_eq_mul]
  | succ k ih =>
    intro hk
    apply (flip_step M hs d ρ hd hM hv k).trans
    have hp : (2*k+1:ℝ) ≤ 2*p := by exact_mod_cast (show 2*k+1 ≤ 2*p by omega)
    rw [pow_succ',mul_left_comm]
    exact mul_le_mul (mul_le_mul_of_nonneg_right hp hρ) (ih (by omega))
      (sum_nonneg fun w _ => trace_even_nn _ (hs w) k) (by positivity)

#print axioms flip_moment
end
end Erdos585.Rademacher
