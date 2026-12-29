/- Apache-2.0. The signed fractional total and the exact discrepancy after rounding. -/
import Fractional

namespace Erdos585.Common
open Energy Rademacher Finset
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V}
    {right : V → Prop} [DecidablePred right] {U : Finset V} {D : ℝ} {a : V → ℝ}

def vertexTest (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (D : ℝ) (T : Finset V) (i : V) :=
  side right i * D * step F x y (bit T) i

private lemma step_load (hp : ∀ v, 0 < degAt F x y v) (g f : V → ℝ) :
    load F x y (step F x y g) f = ∑ i, degAt F x y i * g i * step F x y f i := by
  have he (p q : V → ℝ) : load F x y (step F x y p) q =
      ∑ i ∈ F, (p (y i) * q (x i) + p (x i) * q (y i)) := by
    rw [load,← degree_sum F x y (fun i => step F x y p i * q i)]
    have ht (i : V) : degAt F x y i * (step F x y p i * q i) =
        neighborSum F x y p i * q i := by
      rw [step,← mul_assoc,mul_div_cancel₀ _ (hp i).ne']
    simp_rw [ht,neighborSum,sum_mul]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    simp only [add_mul,ite_mul,zero_mul,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]
  calc
    _ = load F x y (step F x y f) g := by
      rw [he,he]
      exact sum_congr rfl fun _ _ => by ring
    _ = _ := by
      rw [load,← degree_sum F x y (fun i => step F x y f i * g i)]
      exact sum_congr rfl fun _ _ => by ring

private lemma erase_test (hp : ∀ v, 0 < degAt F x y v) (Z T : Finset V) :
    load F x y (eraseSource F x y right Z D) (bit T) =
      (∑ i, degAt F x y i * side right i * step F x y (bit T) i) -
      ∑ i ∈ univ \ Z, vertexTest F x y right D T i := by
  change load F x y (step F x y (erasePotential F x y right Z D)) (bit T) = _
  have hz : univ \ Z = univ.filter (fun i => i ∉ Z) := by ext; simp
  rw [step_load hp,hz,sum_filter,← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  by_cases hi : i ∈ Z
  · simp [erasePotential,hi]
  · simp only [erasePotential,hi,ite_false,not_false_eq_true,ite_true,vertexTest]
    have := hp i
    field_simp

private lemma corrected_test (h : Fraction F x y right U D a)
    (hp : ∀ v, 0 < degAt F x y v) (T : Finset V) :
    load F x y (corrected F x y right U D a) (bit T) =
      (∑ i, degAt F x y i * side right i * step F x y (bit T) i) -
      (∑ i ∈ univ \ U, vertexTest F x y right D T i) -
      ∑ i ∈ U, a i * vertexTest F x y right D T i := by
  have he (g f : V → ℝ) : load F x y (g - f) (bit T) =
      load F x y g (bit T) - load F x y f (bit T) := by
    rw [load,load,load,← sum_sub_distrib]
    exact sum_congr rfl fun _ _ => by simp only [Pi.sub_apply]; ring
  rw [corrected,he,erase_test hp,step_load hp]
  congr 1
  have ha : (∑ i ∈ U, a i * vertexTest F x y right D T i) =
      ∑ i, a i * vertexTest F x y right D T i := by
    apply sum_subset (subset_univ _)
    intro i _ hi
    have hz := le_antisymm ((h.1 i).2.trans (by simp [bit, hi])) (h.1 i).1
    rw [hz,zero_mul]
  rw [ha]
  apply sum_congr rfl
  intro i _
  unfold restore vertexTest
  rw [mul_div_cancel₀ _ (hp i).ne']
  ring

theorem Fraction.difference (h : Fraction F x y right U D a)
    (hp : ∀ v, 0 < degAt F x y v) {R : Finset V} (hr : R ⊆ U) (T : Finset V) :
    load F x y (corrected F x y right U D a) (bit T) -
        load F x y (eraseSource F x y right (U \ R) D) (bit T) =
      (∑ i ∈ R, vertexTest F x y right D T i) - ∑ i ∈ U, a i * vertexTest F x y right D T i := by
  rw [corrected_test h hp,erase_test hp]
  let f := vertexTest F x y right D T
  linarith only [sum_sdiff (f := f) hr, sum_sdiff (f := f) (subset_univ U),
    sum_sdiff (f := f) (subset_univ (U \ R))]

theorem Fraction.total (h : Fraction F x y right U D a)
    (hp : ∀ v, 0 < degAt F x y v) (hd : 0 < D) (hs : Sides F x y (side right)) :
    ∃ k : ℤ, (∑ i ∈ U, a i * side right i) = (k : ℝ) ∧
      ∀ R ⊆ U, (∑ i ∈ R, side right i) = (k : ℝ) → ∑ i ∈ univ \ (U \ R), side right i = 0 := by
  have hstep (i : V) : step F x y (bit univ) i = 1 := by
    rw [step,div_eq_iff (hp i).ne',one_mul]
    unfold neighborSum degAt vol
    apply sum_congr rfl
    intro e _
    by_cases hx : x e = i <;> by_cases hy : y e = i <;> simp [bit,hx,hy]
  have hsum : ∑ i, degAt F x y i * side right i = 0 := by
    rw [degree_sum]
    apply sum_eq_zero
    intro e he
    rw [(hs e he).1,(hs e he).2,add_neg_cancel]
  have hzero : load F x y (corrected F x y right U D a) (bit univ) = 0 := by
    apply abs_nonpos_iff.mp
    simpa [cut,bit] using h.2 univ
  rw [corrected_test h hp] at hzero
  simp only [vertexTest,hstep,mul_one,hsum,← mul_assoc,← sum_mul] at hzero
  let k : ℤ := -∑ i ∈ univ \ U, (if right i then (-1 : ℤ) else 1)
  have hk : (k : ℝ) = -∑ i ∈ univ \ U, side right i := by
    simp [k,Int.cast_sum,side,apply_ite]
  refine ⟨k,?_,?_⟩
  · rw [hk]
    apply mul_right_cancel₀ hd.ne'
    linarith only [hzero]
  · intro R hr he
    rw [hk] at he
    linarith only [he,sum_sdiff (f := side right) hr,sum_sdiff (f := side right) (subset_univ U),
      sum_sdiff (f := side right) (subset_univ (U \ R))]

#print axioms Fraction.total
#print axioms Fraction.difference
end
end Erdos585.Common
