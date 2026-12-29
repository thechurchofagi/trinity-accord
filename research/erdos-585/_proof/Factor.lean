/- Apache-2.0. Integral regular factors from the signed cut condition. -/
import UnitFlow
namespace Erdos585.Common
open Energy Finset UnitFlow
variable {V I : Type*} [DecidableEq V] [Fintype V]
    {F : Finset I} {x y : I → V} {right : V → Prop} [DecidablePred right]
    {D γ : ℝ}

theorem factor_of_balance (hs : Sides F x y (side right))
    (hb : Balance F x y univ (side right) D γ)
    (hd : 0 < D) (hγ : γ ≤ 1) (k : ℕ) (hk : (2:ℝ)*k ≤ D) :
    ∃ U ⊆ F, ∀ v, #(U.filter fun i => x i = v ∨ y i = v) = k := by
  let p := fun v => if right v then (-1:ℤ) else 1
  let d := fun A : Finset V => (k:ℤ)*∑ v ∈ A, p v
  have castp (v : V) : (p v:ℝ) = side right v := by
    by_cases h : right v <;> simp [p,side,h]
  have castd (A : Finset V) : (d A:ℝ) = k*∑ v ∈ A, side right v := by
    simp [d,castp]
  have h₁ : d univ = 0 := by
    have hh := hb univ Subset.rfl
    simp only [cut,flow,bit,mem_univ,ite_true,sub_self,abs_zero,sum_const_zero,mul_zero,
      zero_sub,abs_neg] at hh
    have ht := (mul_eq_zero.mp (abs_nonpos_iff.mp hh)).resolve_left hd.ne'
    exact_mod_cast (show (d univ:ℝ) = 0 by rw [castd,ht,mul_zero])
  have hm (A B : Finset V) : d (A ∪ B) + d (A ∩ B) = d A + d B := by
    simp only [d,← mul_add,sum_union_inter]
  have hc (A : Finset V) : d A ≤ ∑ i ∈ F, cap (x i) (y i) A := by
    let u := ∑ i ∈ F, cap (x i) (y i) A
    have he : flow F x y A + cut F x y A = 2*(u:ℝ) := by
      unfold u flow cut
      rw [← sum_add_distrib,Int.cast_sum,mul_sum]
      apply sum_congr rfl
      intro i _
      by_cases h : x i ∈ A <;> by_cases h' : y i ∈ A <;> norm_num [bit,cap,h,h']
    have hu : 0 ≤ (u:ℝ) := by
      suffices 0 ≤ u by exact_mod_cast this
      unfold u
      apply sum_nonneg; intro i _
      unfold cap; split <;> simp
    have hv : D * ∑ v ∈ A, side right v ≤ 2*(u:ℝ) := by
      have h := (abs_le.mp (hb A (subset_univ A))).1
      have h' : 0 ≤ cut F x y A := sum_nonneg fun _ _ => abs_nonneg _
      linarith only [he,h,mul_le_mul_of_nonneg_right hγ h']
    change d A ≤ u
    apply Int.cast_le (R:=ℝ) |>.mp
    rw [castd]
    apply le_of_mul_le_mul_left _ hd
    rw [mul_left_comm]
    calc
      _ ≤ (k:ℝ)*(2*(u:ℝ)) := mul_le_mul_of_nonneg_left hv (Nat.cast_nonneg _)
      _ = 2*(k:ℝ)*(u:ℝ) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hk hu
  obtain ⟨R,hr,he⟩ := integral F x y d (by simp [d]) h₁ hm hc
  refine ⟨R,hr,?_⟩
  intro v
  have hv : p v ≠ 0 := by unfold p; split <;> norm_num
  have hterm (i) (hi : i ∈ R) : UnitFlow.diff (x i) (y i) {v} =
      (if x i = v ∨ y i = v then (1:ℤ) else 0) * p v := by
    obtain ⟨hx,hy⟩ := hs i (hr hi)
    have hl : ¬right (x i) := by intro hh; norm_num [side,hh] at hx
    have hr' : right (y i) := by by_contra hh; norm_num [side,hh] at hy
    have hn : x i ≠ y i := fun eq => hl (eq.symm ▸ hr')
    by_cases h : x i = v
    · subst v; simp [UnitFlow.diff,mark,p,hl,hn.symm]
    · by_cases h' : y i = v
      · subst v; simp [UnitFlow.diff,mark,p,h,hr']
      · simp [UnitFlow.diff,mark,h,h']
  have hh := he {v}
  rw [sum_congr rfl hterm,← sum_mul,sum_boole,show d {v} = k*p v by simp [d]] at hh
  exact_mod_cast mul_right_cancel₀ hv hh

#print axioms factor_of_balance
end Erdos585.Common
