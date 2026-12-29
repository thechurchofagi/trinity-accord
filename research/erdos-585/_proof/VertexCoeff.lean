/- Apache-2.0. Variance of the walk coefficients of paired vertex signs. -/
import WalkCoeff

namespace Erdos585.Bands
open Energy Rademacher Matrix Finset SimpleGraph
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    [Fintype J] [DecidableEq J]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r D C : ℝ}

def vc (G : SimpleGraph V) [DecidableRel G.Adj] (a : V → ℝ) (tag : V → J)
    (n : ℕ) (v : V) (j : J) :=
  ∑ u ∈ univ.filter (fun u => tag u = j), (W G ^ (n+1)) v u * a u

def vt (G : SimpleGraph V) [DecidableRel G.Adj] (a : V → ℝ) (tag : V → J)
    (n : ℕ) (v : V) (j : J) :=
  ∑ i ∈ range n, vc G a tag i v j

private lemma quarters (n : ℕ) : ∑ i ∈ range n, (3/4 : ℝ)^i ≤ 4 := by
  have h : (∑ i ∈ range n, (3/4 : ℝ)^i) + 4 * (3/4 : ℝ)^n = 4 := by
    induction n with
    | zero => simp
    | succ n ih => rw [sum_range_succ,pow_succ]; linarith only [ih]
  exact le_trans (le_add_of_nonneg_right (by positivity)) h.le

private lemma thirds (n : ℕ) : ∑ i ∈ range n, (2/3 : ℝ)^i ≤ 3 := by
  have h : (∑ i ∈ range n, (2/3 : ℝ)^i) + 3 * (2/3 : ℝ)^n = 3 := by
    induction n with
    | zero => simp
    | succ n ih => rw [sum_range_succ,pow_succ]; linarith only [ih]
  exact le_trans (le_add_of_nonneg_right (by positivity)) h.le

private lemma quarter_cauchy (n : ℕ) (f : ℕ → ℝ) :
    (∑ i∈range n, f i)^2 ≤ 4 * ∑ i∈range n, (f i)^2 / (3/4:ℝ)^i := by
  let h (i : ℕ) := Real.sqrt ((3/4:ℝ)^i)
  have he (i : ℕ) : (h i)^2 = (3/4:ℝ)^i := Real.sq_sqrt (by positivity)
  have hq (i : ℕ) : h i * (f i / h i) = f i :=
    mul_div_cancel₀ _ (by unfold h; positivity)
  have hs := sum_mul_sq_le_sq_mul_sq (range n) h (fun i => f i / h i)
  have hdiv (i : ℕ) : (f i / h i)^2 = (f i)^2 / (3/4:ℝ)^i := by rw [div_pow, he]
  simp only [hq, hdiv, he] at hs
  exact hs.trans (mul_le_mul_of_nonneg_right (quarters n) (sum_nonneg fun _ _ => by positivity))

namespace Host
variable (H : Host G x y right b k r (D/4) (4*D) C)
include H

omit [DecidablePred right] in
private lemma vc_max (a : V → ℝ) (tag : V → J)
    (ha : ∀ u, |a u| ≤ 4) (ht : ∀ j, #(univ.filter fun u => tag u=j) ≤ 2)
    (n : ℕ) (v : V) (q : ℝ) (hq : ∀ u, (W G ^ (n+1)) v u ≤ q) :
    power (vc G a tag n) v ≤ 32*q := by
  let μ := (W G ^ (n+1)) v
  have hμ : ∑ u, (μ u)^2 ≤ q := by
    calc
      _ ≤ ∑ u, μ u * q := sum_le_sum fun u _ => by
        rw [sq]
        exact mul_le_mul_of_nonneg_left (hq u) (walk_nonneg G (n+1) v u)
      _ = q := by rw [← sum_mul,show ∑ u, μ u = 1 from H.walk_sum _ _,one_mul]
  apply le_trans _ (mul_le_mul_of_nonneg_left hμ (by norm_num : (0:ℝ) ≤ 32))
  rw [← sum_fiberwise univ tag (fun i => (μ i)^2),mul_sum]
  apply sum_le_sum
  intro j _
  apply (sum_mul_sq_le_sq_mul_sq _ μ a).trans
  rw [mul_comm]
  apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => sq_nonneg _)
  calc
    _ ≤ ∑ _u ∈ univ.filter (fun u => tag u=j), (4:ℝ)^2 := by
      apply sum_le_sum
      intro u _
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) (ha u) 2
    _ ≤ 32 := by
      rw [sum_const,nsmul_eq_mul]
      have hc : (#(univ.filter fun u => tag u=j):ℝ) ≤ 2 := by exact_mod_cast ht j
      linarith only [hc]

theorem vc_power (a : V → ℝ) (tag : V → J)
    (ha : ∀ u, |a u| ≤ 4) (ht : ∀ j, #(univ.filter fun u => tag u=j) ≤ 2)
    (hbase : (4*r*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2)
    (n : ℕ) (hn : n+1 ≤ k) (v : V) :
    power (vc G a tag n) v ≤ 32*(1/4:ℝ)^n := by
  apply H.vc_max a tag ha ht n v
  intro u
  exact (H.walk_max (1/4) (by norm_num) hbase (n+1) hn v u).trans
    (pow_le_pow_of_le_one (by norm_num) (by norm_num) (Nat.le_succ _))

/-- The last step puts at most 4 / D mass on any vertex. Interpolate with
    the spectral bound so that the estimates can be summed uniformly in k. -/
private lemma last_mass (hbase : (4*r*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2)
    (n : ℕ) (hn : n+1 ≤ k) (v u : V) :
    (W G ^ (n+1)) v u ≤ 2 / Real.sqrt D * (1/2:ℝ)^n := by
  have hd : 0 < D := by linarith only [H.dpos]
  have h₁ : (W G ^ (n+1)) v u ≤ 4/D := by
    rw [pow_succ,Matrix.mul_apply]
    calc
      _ ≤ ∑ t, (W G ^ n) v t * (4/D) := by
        apply sum_le_sum
        intro t _
        apply mul_le_mul_of_nonneg_left _ (walk_nonneg G n v t)
        simp only [W,of_apply]
        split
        · exact (one_div_le_one_div_of_le H.dpos (H.lower t)).trans_eq (by ring)
        · positivity
      _ = _ := by rw [← sum_mul,H.walk_sum,one_mul]
  have h₂ := (H.walk_max (1/4) (by norm_num) hbase (n+1) hn v u).trans
    (pow_le_pow_of_le_one (by norm_num) (by norm_num) (Nat.le_succ _))
  have he : (2 / Real.sqrt D * (1/2:ℝ)^n)^2 = (4/D)*(1/4:ℝ)^n := by
    rw [mul_pow,div_pow,Real.sq_sqrt hd.le,← pow_mul,Nat.mul_comm n 2,pow_mul]
    norm_num
  have hsq := mul_le_mul h₁ h₂ (walk_nonneg G (n+1) v u) (by positivity)
  rw [← he,← sq] at hsq
  exact le_of_sq_le_sq hsq (by positivity)

theorem vt_power (a : V → ℝ) (tag : V → J)
    (ha : ∀ u, |a u| ≤ 4) (ht : ∀ j, #(univ.filter fun u => tag u=j) ≤ 2)
    (hbase : (4*r*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2)
    (n : ℕ) (hn : n ≤ k) (v : V) :
    power (vt G a tag n) v ≤ 4096 / Real.sqrt D := by
  let c (i : ℕ) := vc G a tag i v
  have hd : 0 < D := by linarith only [H.dpos]
  calc
    _ ≤ ∑ j, 4 * ∑ i∈range n, (c i j)^2 / (3/4:ℝ)^i :=
      sum_le_sum fun j _ => quarter_cauchy n (fun i => c i j)
    _ = 4 * ∑ i∈range n, (∑ j, (c i j)^2) / (3/4:ℝ)^i := by
      rw [← mul_sum, sum_comm]
      simp only [sum_div]
    _ ≤ 4 * ∑ i∈range n, (64 / Real.sqrt D) * (2/3:ℝ)^i := by
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      apply sum_le_sum
      intro i hi
      rw [div_le_iff₀ (by positivity)]
      apply (H.vc_max a tag ha ht i v _ (H.last_mass hbase i
        (Nat.succ_le_of_lt (mem_range.mp hi) |>.trans hn) v)).trans
      rw [mul_assoc (64 / Real.sqrt D),← mul_pow,show (2/3:ℝ)*(3/4) = 1/2 by norm_num]
      exact le_of_eq (by ring)
    _ ≤ 4 * ((64 / Real.sqrt D) * 3) := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (thirds n)
        (by positivity)) (by norm_num)
    _ ≤ _ := by field_simp; norm_num

#print axioms vc_power
#print axioms vt_power
end Host
end
end Erdos585.Bands
