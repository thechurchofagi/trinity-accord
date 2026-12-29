/- Apache-2.0. Coefficients of the smoothed signed edge divergence. -/
import SmoothWalk
import ThirdForm
import WalkVariance

namespace Erdos585.Bands
open Energy Rademacher Matrix Finset SimpleGraph
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    [Fintype J] [DecidableEq J]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

def stepCoeff (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I→V) (a : I→ℝ) (tag : I→J)
    (n : ℕ) (v : V) (j : J) :=
  ∑ i ∈ univ.filter (fun i => tag i=j), a i *
    ((W G^n) v (x i)/(G.degree (x i):ℝ) - (W G^n) v (y i)/(G.degree (y i):ℝ))

def totalCoeff (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I→V) (a : I→ℝ) (tag : I→J)
    (n : ℕ) (v : V) (j : J) :=
  ∑ i∈range n, stepCoeff G x y a tag i v j

private lemma halves (n : ℕ) : ∑ i ∈ range n, (1/2 : ℝ)^i ≤ 2 := by
  have h : (∑ i ∈ range n, (1/2 : ℝ)^i) + 2 * (1/2 : ℝ)^n = 2 := by
    induction n with
    | zero => simp
    | succ n ih => rw [sum_range_succ,pow_succ]; linarith only [ih]
  exact le_trans (le_add_of_nonneg_right (by positivity)) h.le

private lemma half_cauchy (n : ℕ) (f : ℕ → ℝ) :
    (∑ i∈range n, f i)^2 ≤ 2 * ∑ i∈range n, (f i)^2 / (1/2:ℝ)^i := by
  let h (i : ℕ) := Real.sqrt ((1/2:ℝ)^i)
  have he (i : ℕ) : (h i)^2 = (1/2:ℝ)^i := Real.sq_sqrt (by positivity)
  have hq (i : ℕ) : h i * (f i / h i) = f i :=
    mul_div_cancel₀ _ (by unfold h; positivity)
  have hs := sum_mul_sq_le_sq_mul_sq (range n) h (fun i => f i / h i)
  have hdiv (i : ℕ) : (f i / h i)^2 = (f i)^2 / (1/2:ℝ)^i := by rw [div_pow, he]
  simp only [hq, hdiv, he] at hs
  apply hs.trans
  exact mul_le_mul_of_nonneg_right (halves n) (sum_nonneg fun _ _ => by positivity)

namespace Host
variable (H : Host G x y right b k r d D C)
include H

theorem step_power (a : I → ℝ) (tag : I → J) (ℓ : ℕ)
    (ha : ∀ i, |a i| ≤ 1) (ht : ∀ j, #(univ.filter fun i => tag i=j) ≤ ℓ)
    (hbase : (4*r*D*(1/d)^2) * (D/d) ≤ (1/4:ℝ)^2)
    (n : ℕ) (hn : n ≤ k) (v : V) :
    power (stepCoeff G x y a tag n) v ≤ 2*ℓ*(1/4:ℝ)^n/d := by
  apply walk_variance univ x y a tag (fun t => (G.degree t:ℝ)) ((W G ^ n) v) ℓ d
    ((1/4:ℝ)^n) H.dpos H.lower (fun i _ => ha i) ht (walk_nonneg G n v)
    (H.walk_max (1/4) (by norm_num) hbase n hn v) (H.walk_sum n v)
  intro u
  have hu := H.load_degree u u
  simp only [load, ← sq] at hu
  exact hu.le

theorem total_power (a : I → ℝ) (tag : I → J) (ℓ : ℕ)
    (ha : ∀ i, |a i| ≤ 1) (ht : ∀ j, #(univ.filter fun i => tag i=j) ≤ ℓ)
    (hbase : (4*r*D*(1/d)^2) * (D/d) ≤ (1/4:ℝ)^2)
    (n : ℕ) (hn : n ≤ k) (v : V) :
    power (totalCoeff G x y a tag n) v ≤ 8*ℓ/d := by
  let c (i : ℕ) := stepCoeff G x y a tag i v
  have hd := H.dpos
  calc
    _ ≤ ∑ j, 2 * ∑ i∈range n, (c i j)^2 / (1/2:ℝ)^i :=
      sum_le_sum fun j _ => half_cauchy n (fun i => c i j)
    _ = 2 * ∑ i∈range n, (∑ j, (c i j)^2) / (1/2:ℝ)^i := by
      rw [← mul_sum, sum_comm]
      simp only [sum_div]
    _ ≤ 2 * ∑ i∈range n, (2 * ℓ / d) * (1/2:ℝ)^i := by
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      apply sum_le_sum
      intro i hi
      rw [div_le_iff₀ (by positivity)]
      apply (H.step_power a tag ℓ ha ht hbase i ((mem_range.mp hi).le.trans hn) v).trans
      rw [show (1/4:ℝ) = (1/2:ℝ)^2 by norm_num, ← pow_mul, Nat.mul_comm 2 i, pow_mul]
      exact le_of_eq (by ring)
    _ ≤ 2 * ((2 * ℓ / d) * 2) := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (halves n)
        (by positivity)) (by norm_num)
    _ = _ := by ring

omit [DecidablePred right] in
theorem step_run (a : I → ℝ) (tag : I → J) (w : J → Bool) (z : V → ℝ)
    (hdiv : ∀ f, (∑ i, a i * sgn w (tag i) * grad x y f i) = load univ x y z f)
    (n : ℕ) : run (stepCoeff G x y a tag n) w = (W G^n) *ᵥ z := by
  funext v
  let f (u : V) := (W G ^ n) v u / (G.degree u:ℝ)
  calc
    _ = ∑ i, a i * sgn w (tag i) * grad x y f i := by
      rw [← sum_fiberwise univ tag (fun i => a i * sgn w (tag i) * grad x y f i)]
      apply sum_congr rfl
      intro j _
      rw [stepCoeff,mul_sum]
      apply sum_congr rfl
      intro i hi
      rw [(mem_filter.mp hi).2]
      unfold grad f
      ring
    _ = _ := by
      rw [hdiv, H.load_degree]
      change _ = ∑ t, (W G ^ n) v t * z t
      apply sum_congr rfl
      intro t _
      have ht : 0 < (G.degree t : ℝ) := Nat.cast_pos.mpr (H.positive t)
      unfold f
      field_simp

omit [DecidablePred right] in
theorem total_run (a : I → ℝ) (tag : I → J) (w : J → Bool) (z : V → ℝ)
    (hdiv : ∀ f, (∑ i, a i * sgn w (tag i) * grad x y f i) = load univ x y z f)
    (n : ℕ) : run (totalCoeff G x y a tag n) w = (∑ i∈range n, W G^i) *ᵥ z := by
  funext v
  simp only [run, totalCoeff, mul_sum, Matrix.sum_mulVec, Finset.sum_apply]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  exact congrFun (H.step_run a tag w z hdiv i) v

omit [DecidablePred right] in
theorem total_abs (a : I → ℝ) (tag : I → J) (w : J → Bool) (z : V → ℝ)
    (hdiv : ∀ f, (∑ i, a i * sgn w (tag i) * grad x y f i) = load univ x y z f)
    (hz : ∀ v, |z v| ≤ 1) (n : ℕ) (v : V) :
    |run (totalCoeff G x y a tag n) w v| ≤ n := by
  rw [H.total_run a tag w z hdiv, Matrix.sum_mulVec, Finset.sum_apply]
  apply (abs_sum_le_sum_abs _ _).trans
  calc
    _ ≤ ∑ _i∈range n, (1:ℝ) := by
      apply sum_le_sum
      intro i _
      change |∑ t, (W G^i) v t * z t| ≤ 1
      apply (abs_sum_le_sum_abs _ _).trans
      apply le_trans _ (H.walk_sum i v).le
      apply sum_le_sum
      intro t _
      rw [abs_mul, abs_of_nonneg (walk_nonneg G i v t)]
      exact mul_le_of_le_one_right (walk_nonneg G i v t) (hz t)
    _ = _ := by simp

#print axioms step_power
#print axioms total_power
#print axioms step_run
#print axioms total_run
#print axioms total_abs
end Host
end
end Erdos585.Bands
