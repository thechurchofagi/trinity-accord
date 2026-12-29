/- Apache-2.0. Symmetric normalized adjacency in edge coordinates. -/
import EigenSplit
import Transfer
open SimpleGraph Matrix Finset
namespace Erdos585.Bands
open Erdos585.Energy
noncomputable section
variable {V I : Type*} [Fintype V] [DecidableEq V] [Fintype I]
    (G : SimpleGraph V) [DecidableRel G.Adj]

def scale (f : V → ℝ) : V → ℝ := fun v => Real.sqrt (G.degree v : ℝ) * f v

def normAdj : Matrix V V ℝ := Matrix.of fun v u =>
  if G.Adj v u then (Real.sqrt (G.degree v : ℝ) * Real.sqrt (G.degree u : ℝ))⁻¹ else 0

omit [DecidableEq V] in
theorem norm_adj_bounded (d : ℝ) (hd : 0 < d) (hmin : ∀v, d ≤ (G.degree v:ℝ)) :
    (normAdj G)ᵀ = normAdj G ∧ (∀v u, ¬ G.Adj v u → normAdj G v u = 0) ∧
    (∀v u, |normAdj G v u| ≤ 1 / d) := by
  refine ⟨?_, ?_, ?_⟩
  · ext v u
    simp only [normAdj, transpose_apply, of_apply]
    simp only [G.adj_comm u v]
    rw [mul_comm]
  · intro v u h
    simp [normAdj, h]
  · intro v u
    simp only [normAdj, of_apply]
    split
    · rw [abs_of_nonneg (by positivity), ← one_div]
      apply one_div_le_one_div_of_le hd
      calc
        d = Real.sqrt d * Real.sqrt d := (Real.mul_self_sqrt hd.le).symm
        _ ≤ _ := mul_le_mul (Real.sqrt_le_sqrt (hmin v)) (Real.sqrt_le_sqrt (hmin u))
          (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    · rw [abs_zero]
      positivity

lemma sum_oriented (x y : I → V)
    (hE : ∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i) = s(v,u))
    (hinj : Function.Injective (fun i => s(x i,y i))) (hloop : ∀ i, x i ≠ y i)
    (p : V → V → ℝ) :
    (∑ v, ∑ u, if G.Adj v u then p v u else 0) =
      ∑ i, (p (x i) (y i) + p (y i) (x i)) := by
  let e (i : I) (v u : V) := if s(x i,y i) = s(v,u) then p v u else 0
  have ha (v u : V) : (if G.Adj v u then p v u else 0) = ∑ i, e i v u := by
    by_cases huv : G.Adj v u
    · obtain ⟨i,hi⟩ := (hE _ _).mp huv
      rw [sum_eq_single i]
      · simp only [e, ite_eq_left hi, ite_eq_left huv]
      · intro j _ hji
        have hne : s(x j,y j) ≠ s(v,u) := fun h => hji (hinj (h.trans hi.symm))
        simp only [e, ite_eq_right hne]
      · simp
    · rw [ite_eq_right huv]
      symm
      exact sum_eq_zero fun i _ => ite_eq_right (fun he => huv ((hE _ _).mpr ⟨i,he⟩))
  have hb (i : I) (v u : V) :
      e i v u = (if x i = v then (if y i = u then p v u else 0) else 0) +
        (if y i = v then (if x i = u then p v u else 0) else 0) := by
    have hh := hloop i
    simp only [e, Sym2.eq_iff]
    split_ifs <;> grind
  simp_rw [ha]
  calc
    _ = ∑ v, ∑ i, ∑ u, e i v u := by
      apply sum_congr rfl
      intro v _
      rw [sum_comm]
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl
      intro i _
      rw [sum_comm]
      simp only [hb, sum_add_distrib, sum_ite_eq, mem_univ, ite_true]

theorem graph_norm (x y : I → V)
    (hE : ∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i) = s(v,u))
    (hinj : Function.Injective (fun i => s(x i,y i))) (hloop : ∀ i, x i ≠ y i)
    (hd : ∀ v, 0 < G.degree v) (f : V→ℝ) :
    vol univ x y f = scale G f ⬝ᵥ scale G f ∧
    en univ x y f = quad (normAdj G) (scale G f) := by
  have hv : vol univ x y f = scale G f ⬝ᵥ scale G f := by
    unfold vol
    rw [← sum_oriented G x y hE hinj hloop (fun v _ => (f v)^2)]
    apply sum_congr rfl
    intro v _
    have hv' : (univ.filter fun u => G.Adj v u) = G.neighborFinset v := by
      ext u
      simp [mem_neighborFinset]
    rw [← sum_filter, hv', sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree]
    unfold scale
    rw [← sq, mul_pow, Real.sq_sqrt (by positivity)]
  refine ⟨hv, ?_⟩
  have hs (v : V) : 0 < Real.sqrt (G.degree v : ℝ) := Real.sqrt_pos.mpr (by exact_mod_cast hd v)
  have hprod : scale G f ⬝ᵥ (normAdj G *ᵥ scale G f) =
      ∑ i, (f (x i) * f (y i) + f (y i) * f (x i)) := by
    rw [← sum_oriented G x y hE hinj hloop (fun v u => f v * f u)]
    apply sum_congr rfl
    intro v _
    change scale G f v * ∑ u, normAdj G v u * scale G f u = _
    rw [mul_sum]
    apply sum_congr rfl
    intro u _
    simp only [scale, normAdj, of_apply]
    split
    · have hv' := hs v
      have hu' := hs u
      field_simp
    · ring
  rw [quad, ← hv, hprod, vol, en, ← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  ring

#print axioms graph_norm
#print axioms norm_adj_bounded
end
end Erdos585.Bands
