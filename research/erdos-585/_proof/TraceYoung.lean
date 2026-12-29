/- Apache-2.0. A finite trace inequality without diagonalization. -/
import Rademacher
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.DotProduct
open Matrix Finset
namespace Erdos585.Rademacher
noncomputable section
variable {I : Type*} [Fintype I] [DecidableEq I]

private lemma slope (z : ℕ → ℝ) (n : ℕ)
    (h : ∀ r s : ℕ, r+s+2 = n → 2*z (r+1) ≤ z r + z (r+2))
    (a b : ℕ) (hab : a ≤ b) (hb : b < n) :
    z (a+1) - z a ≤ z (b+1) - z b := by
  induction b, hab using Nat.le_induction with
  | base => exact le_rfl
  | succ b _ ih =>
    have hx := h b (n-(b+2)) (by omega)
    linarith only [ih (by omega),hx]

private lemma reflected (z : ℕ → ℝ) (n : ℕ)
    (h : ∀ r s : ℕ, r+s+2 = n → 2*z (r+1) ≤ z r + z (r+2))
    (a b : ℕ) (hab : a + b = n) : z a + z b ≤ z 0 + z n := by
  have hs := Finset.sum_le_sum (s := range a) (f := fun i => z (i+1) - z i)
    (g := fun i => z (b+i+1) - z (b+i)) (fun i hi => by
      have := mem_range.mp hi
      exact slope z n h i (b+i) (by omega) (by omega))
  simp only [add_assoc b _ 1] at hs
  rw [sum_range_sub z, sum_range_sub (fun i => z (b+i)), Nat.add_zero,
      Nat.add_comm b a,hab] at hs
  linarith only [hs]

omit [DecidableEq I] in
lemma hs_nonneg (U : Matrix I I ℝ) : 0 ≤ trace (Uᵀ * U) := by
  simp only [trace, diag_apply, Matrix.mul_apply, transpose_apply]
  exact sum_nonneg fun i _ => sum_nonneg fun j _ => mul_self_nonneg _

omit [DecidableEq I] in
private lemma hs_avg (U V : Matrix I I ℝ) :
    2 * trace (Uᵀ * V) ≤ trace (Uᵀ * U) + trace (Vᵀ * V) := by
  have h := hs_nonneg (U-V)
  rw [transpose_sub,Matrix.sub_mul,Matrix.mul_sub,Matrix.mul_sub,
      trace_sub,trace_sub,trace_sub, ← trace_transpose (Vᵀ * U),
      transpose_mul, transpose_transpose] at h
  linarith only [h]

private def zt (A X Y : Matrix I I ℝ) (a b : ℕ) :=
  trace (A * X^a * A * Y^b)

private lemma hs_id (A X Y : Matrix I I ℝ) (hA : Aᵀ = A) (hX : Xᵀ = X) (hY : Yᵀ = Y)
    (a b c d : ℕ) :
    trace ((X^a * A * Y^b)ᵀ * (X^c * A * Y^d)) = zt A X Y (a+c) (d+b) := by
  rw [transpose_mul, transpose_mul, transpose_pow,transpose_pow,hX,hY,hA]
  unfold zt
  rw [pow_add,pow_add]
  simp only [Matrix.mul_assoc]
  rw [trace_mul_comm (Y^b)]
  simp only [Matrix.mul_assoc]

private lemma trace_mid (A X Y : Matrix I I ℝ) (hA : Aᵀ = A) (hX : Xᵀ = X) (hY : Yᵀ = Y)
    (a b c d : ℕ) :
    2 * zt A X Y (a+c) (d+b) ≤ zt A X Y (a+a) (b+b) + zt A X Y (c+c) (d+d) := by
  have h := hs_avg (X^a * A * Y^b) (X^c * A * Y^d)
  simp only [hs_id A X Y hA hX hY] at h
  exact h

private lemma refl_even (A X Y : Matrix I I ℝ) (hA : Aᵀ = A) (hX : Xᵀ = X) (hY : Yᵀ = Y)
    (a b : ℕ) :
    zt A X Y (a+a) (b+b) + zt A X Y (b+b) (a+a) ≤
    zt A X Y 0 (2*(a+b)) + zt A X Y (2*(a+b)) 0 := by
  let n := a+b
  let z (r : ℕ) := zt A X Y (r+r) (n-r+(n-r))
  have hc : ∀ r s : ℕ, r+s+2 = n → 2*z (r+1) ≤ z r + z (r+2) := by
    intro r s he
    have hm := trace_mid A X Y hA hX hY r (s+2) (r+2) s
    unfold z
    rwa [show n-(r+1) = s+1 by omega, show n-r=s+2 by omega,
      show n-(r+2)=s by omega, show r+1+(r+1)=r+(r+2) by omega,
      show s+1+(s+1)=s+(s+2) by omega]
  have hh := reflected z n hc a b rfl
  unfold z at hh
  rw [show n-a=b by unfold n; omega, show n-b=a by unfold n; omega,
      Nat.zero_add,Nat.sub_zero,Nat.sub_self,Nat.zero_add,← two_mul n] at hh
  exact hh

private lemma refl_all (A X Y : Matrix I I ℝ) (hA : Aᵀ = A) (hX : Xᵀ = X) (hY : Yᵀ = Y)
    (a b k : ℕ) (hab : a+b=2*k) :
    zt A X Y a b + zt A X Y b a ≤ zt A X Y 0 (2*k) + zt A X Y (2*k) 0 := by
  let x := a/2
  let y := b/2
  by_cases hh : a%2 = 0
  · have h := refl_even A X Y hA hX hY x y
    rw [show x+x=a by omega, show y+y=b by omega,show x+y=k by omega] at h
    exact h
  · have h₁ := refl_even A X Y hA hX hY x (y+1)
    have h₂ := refl_even A X Y hA hX hY (x+1) y
    rw [show x+(y+1)=k by omega] at h₁
    rw [show x+1+y=k by omega] at h₂
    have h₃ := trace_mid A X Y hA hX hY x (y+1) (x+1) y
    have h₄ := trace_mid A X Y hA hX hY y (x+1) (y+1) x
    rw [show x+(x+1)=a by omega, show y+(y+1)=b by omega] at h₃ h₄
    linarith only [h₁,h₂,h₃,h₄]

private lemma diff_expand (A X Y : Matrix I I ℝ) (h : X-Y = (2:ℝ) • A) (n : ℕ) :
    trace (A * (X^(n+1) - Y^(n+1))) =
    2 * ∑ i ∈ range (n+1), zt A X Y i (n-i) := by
  let f (i : ℕ) := X^i * Y^(n+1-i)
  rw [show X^(n+1) - Y^(n+1) = f (n+1) - f 0 by simp [f],
      ← sum_range_sub,Matrix.mul_sum,trace_sum,Finset.mul_sum]
  apply sum_congr rfl
  intro i hi
  have := mem_range.mp hi
  have hx : f (i+1) - f i = X^i * (X-Y) * Y^(n-i) := by
    unfold f
    rw [show n+1-(i+1)=n-i by omega, show n+1-i=n-i+1 by omega,
      pow_succ X,pow_succ' Y, Matrix.mul_sub,Matrix.sub_mul,Matrix.mul_assoc (X^i) Y]
  rw [hx,h,Matrix.mul_smul,Matrix.smul_mul,Matrix.mul_smul, trace_smul,smul_eq_mul]
  simp only [zt,Matrix.mul_assoc]

theorem trace_odd_diff (A X Y : Matrix I I ℝ) (hA : Aᵀ = A) (hX : Xᵀ = X) (hY : Yᵀ = Y)
    (h : X-Y = (2:ℝ) • A) (k : ℕ) :
    trace (A * X^(2*k+1)) - trace (A * Y^(2*k+1)) ≤
    (2*k+1 : ℝ) * (trace (A * A * X^(2*k)) + trace (A * A * Y^(2*k))) := by
  have h₁ := diff_expand A X Y h (2*k)
  rw [Matrix.mul_sub,trace_sub] at h₁
  have hr : (∑ i ∈ range (2*k+1), zt A X Y i (2*k-i)) =
      ∑ i ∈ range (2*k+1), zt A X Y (2*k-i) i := by
    apply sum_nbij' (fun i => 2*k-i) (fun i => 2*k-i) <;>
      simp only [mem_range] <;>
      intro i hi <;> first | omega | rw [show 2*k-(2*k-i)=i by omega]
  rw [h₁,two_mul,show ∀ x : ℝ, (∑ i ∈ range (2*k+1), zt A X Y i (2*k-i)) + x =
        (∑ i ∈ range (2*k+1), zt A X Y (2*k-i) i) + x from fun x => congrArg (· + x) hr,
       ← sum_add_distrib]
  let c := trace (A * A * X^(2*k)) + trace (A * A * Y^(2*k))
  calc
    _ ≤ ∑ _i ∈ range (2*k+1), c := by
      apply sum_le_sum
      intro i hi
      have hi' := mem_range.mp hi
      have hm := refl_all A X Y hA hX hY (2*k-i) i k (by omega)
      unfold zt at hm
      rw [pow_zero,Matrix.mul_one,pow_zero,Matrix.mul_one,trace_mul_cycle A (X^(2*k)) A,
        add_comm (trace (A * A * Y^(2*k)))] at hm
      exact hm
    _ = _ := by simp [c,nsmul_eq_mul, mul_add]

#print axioms trace_odd_diff
end
end Erdos585.Rademacher
