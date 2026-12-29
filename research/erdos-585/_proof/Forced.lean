/- Apache-2.0. Arbitrary prescriptions of up to k edges in a k-factor.
   Capacity on very small balanced cuts follows from integrality. -/
import CycleCovers
namespace Erdos585.Common
open Energy Finset UnitFlow
variable {V I : Type*} [DecidableEq V] [Fintype V]
    {F P : Finset I} {x y : I → V} {right : V → Prop} [DecidablePred right]
    {D γ : ℝ}

private lemma pay {a b k m : ℕ} {j : ℤ} (hm : m ≤ k) (hmb : m ≤ b)
    (hd : 4*(k:ℝ) ≤ D) (hg : 0 ≤ γ) (hsmall : γ*(2*k+1:ℝ) < 1)
    (h : |(a:ℝ)-b-D*j| ≤ γ*((a:ℝ)+b)) :
    (k:ℤ)*j + m ≤ a := by
  have hg' : γ ≤ 1 := by
    nlinarith only [hsmall,mul_nonneg hg (Nat.cast_nonneg k : (0:ℝ) ≤ k)]
  rcases lt_trichotomy j 0 with hj|hj|hj
  · have h₁ : j ≤ -1 := by omega
    have h₂ := mul_le_mul_of_nonneg_left h₁ (Int.natCast_nonneg k)
    omega
  · subst j
    simp only [Int.cast_zero,mul_zero,sub_zero] at h
    simp only [mul_zero,zero_add,Int.ofNat_le]
    by_contra! hn
    have h₁ : (a:ℝ)+1 ≤ b := by exact_mod_cast (show a+1 ≤ b by omega)
    have h₂ : (a:ℝ) ≤ k := Nat.cast_le.mpr (by omega)
    have h₃ := mul_le_mul_of_nonneg_left (sub_nonneg.mpr h₁) (sub_nonneg.mpr hg')
    linarith only [(abs_le.mp h).1,hsmall,h₃,mul_le_mul_of_nonneg_left h₂ hg]
  · have hj' : (1:ℝ) ≤ j := by exact_mod_cast (show (1:ℤ) ≤ j by omega)
    have h₁ : (m:ℝ) ≤ (k:ℝ)*j :=
      (Nat.cast_le.mpr hm).trans (le_mul_of_one_le_right (by positivity) hj')
    have h₂ := mul_le_mul_of_nonneg_right hd (zero_le_one.trans hj')
    have h₃ := mul_le_mul_of_nonneg_right hg' (by positivity : (0:ℝ) ≤ a + (b:ℝ))
    apply Int.cast_le (R:=ℝ) |>.mp
    push_cast
    linarith only [(abs_le.mp h).1,h₁,h₂,h₃]

variable [DecidableEq I]
omit [Fintype V] [DecidableEq I] in
private lemma capacities (F : Finset I) (x y : I → V) (A : Finset V) :
    flow F x y A = (↑(#(F.filter fun i => x i ∈ A ∧ y i ∉ A)):ℝ) -
      #(F.filter fun i => y i ∈ A ∧ x i ∉ A) ∧
    cut F x y A = (↑(#(F.filter fun i => x i ∈ A ∧ y i ∉ A)):ℝ) +
      #(F.filter fun i => y i ∈ A ∧ x i ∉ A) := by
  simp only [flow,cut,← sum_boole,← sum_add_distrib,← sum_sub_distrib]
  constructor <;> apply sum_congr rfl <;> intro i _ <;>
    by_cases hx : x i ∈ A <;> by_cases hy : y i ∈ A <;> norm_num [bit,hx,hy]

omit [Fintype V] [DecidableEq I] in
private lemma cap_count (F : Finset I) (x y : I → V) (A : Finset V) :
    (∑ i ∈ F, cap (x i) (y i) A) =
      (↑(#(F.filter fun i => x i ∈ A ∧ y i ∉ A)):ℤ) := by
  simp only [cap,sum_boole]

theorem prescribed_factor (hs : Sides F x y (side right))
    (hb : Balance F x y univ (side right) D γ)
    (hd : 0 < D) (hg : 0 ≤ γ) (k : ℕ) (hk : (4:ℝ)*k ≤ D)
    (hsmall : γ*(2*k+1:ℝ) < 1) (hp : P ⊆ F) (hcard : P.card ≤ k) :
    ∃ U ⊆ F, P ⊆ U ∧ ∀ v, #(U.filter fun i => x i = v ∨ y i = v) = k := by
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
  let c := fun A => ∑ i ∈ P, UnitFlow.diff (x i) (y i) A
  have hc (A : Finset V) : d A - c A ≤ ∑ i ∈ F \ P, cap (x i) (y i) A := by
    let b (U : Finset I) := U.filter fun i => y i ∈ A ∧ x i ∉ A
    have h := hb A (subset_univ A)
    rw [(capacities F x y A).1,(capacities F x y A).2,← show
      (↑(∑ v ∈ A, p v):ℝ) = ∑ v ∈ A, side right v by simp [castp]] at h
    have ha := pay (k:=k) (m:=#(b P)) ((card_filter_le ..).trans hcard)
      (card_le_card (filter_subset_filter _ hp)) hk hg hsmall h
    rw [← cap_count F x y A] at ha
    have he : (∑ i ∈ F, cap (x i) (y i) A) =
        (∑ i ∈ F \ P, cap (x i) (y i) A) + c A + (#(b P):ℤ) := by
      unfold b c
      rw [← cap_count,add_assoc,← sum_add_distrib,← sum_sdiff hp]
      congr 1
      apply sum_congr rfl
      intro i _
      by_cases hx : x i ∈ A <;> by_cases hy : y i ∈ A <;>
        simp [UnitFlow.diff,cap,mark,hx,hy]
    rw [he] at ha
    unfold d
    linarith only [ha]
  have hc' (A B : Finset V) : c (A ∪ B) + c (A ∩ B) = c A + c B := by
    unfold c
    rw [← sum_add_distrib,← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    have he (v : V) : mark (A ∪ B) v + mark (A ∩ B) v = mark A v + mark B v := by
      by_cases ha : v ∈ A <;> by_cases hb : v ∈ B <;> simp [mark,ha,hb]
    unfold UnitFlow.diff
    linarith only [he (x i),he (y i)]
  obtain ⟨R,hr,he⟩ := integral (F \ P) x y (fun A => d A - c A)
    (by simp [d,c,UnitFlow.diff,mark]) (by simp [h₁,c,UnitFlow.diff,mark])
    (fun A B => by linarith only [hm A B,hc' A B]) hc
  have hr' : R ∪ P ⊆ F := union_subset (hr.trans sdiff_subset) hp
  refine ⟨R ∪ P,hr',subset_union_right,?_⟩
  have hd' : Disjoint R P := disjoint_left.mpr fun i hi => (mem_sdiff.mp (hr hi)).2
  have he' (A) : ∑ i ∈ R ∪ P, UnitFlow.diff (x i) (y i) A = d A := by
    rw [sum_union hd',he]
    exact sub_add_cancel _ _
  intro v
  have hv : p v ≠ 0 := by unfold p; split <;> norm_num
  have hterm (i) (hi : i ∈ R ∪ P) : UnitFlow.diff (x i) (y i) {v} =
      (if x i = v ∨ y i = v then (1:ℤ) else 0) * p v := by
    obtain ⟨hx,hy⟩ := hs i (hr' hi)
    have hl : ¬right (x i) := by intro hh; norm_num [side,hh] at hx
    have hr' : right (y i) := by by_contra hh; norm_num [side,hh] at hy
    have hn : x i ≠ y i := fun eq => hl (eq.symm ▸ hr')
    by_cases h : x i = v
    · subst v; simp [UnitFlow.diff,mark,p,hl,hn.symm]
    · by_cases h' : y i = v
      · subst v; simp [UnitFlow.diff,mark,p,h,hr']
      · simp [UnitFlow.diff,mark,h,h']
  have hh := he' {v}
  rw [sum_congr rfl hterm,← sum_mul,sum_boole,show d {v} = k*p v by simp [d]] at hh
  exact_mod_cast mul_right_cancel₀ hv hh
#print axioms prescribed_factor
end Erdos585.Common
