/- Apache-2.0. Translation to the original vertex sums and cut cardinality. -/
import DyadicPlan
import DegreeRate

namespace Erdos585.Bands
open Energy Rademacher Finset SimpleGraph
noncomputable section
variable {V I B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {q s N t : ℕ} {r D C β ξ α R : ℝ}

def boundary (x y : I → V) (S : Finset V) : Finset I :=
  univ.filter fun i => (x i ∈ S ∧ y i ∉ S) ∨ (x i ∉ S ∧ y i ∈ S)

/-- The degree and cut tolerances are separate. Signs are attached to
the original edges. The cut uses left sign +1 and right sign -1. -/
def Signing54 (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I → V)
    (right : V → Prop) [DecidablePred right] (b : V → V → B)
    (F : Finset I) (ε δ γ : ℝ) (σ : I → ℝ) : Prop :=
  (∀ i ∈ F, σ i = 1 ∨ σ i = -1) ∧ (∀ i, i ∉ F → σ i = 0) ∧
  (∀ v c, |∑ i ∈ F.filter (fun i => (y i, b (y i) (x i)) = (v,c)), σ i| ≤ 1) ∧
  (∀ v, |∑ i ∈ incident x y v, σ i| ≤ δ * G.degree v) ∧
  (∀ f : V → ℝ, |∑ i ∈ F, σ i * (f (x i) - f (y i))^2| ≤
     ε * ∑ i, (f (x i) - f (y i))^2) ∧
  (∀ S : Finset V, |∑ v ∈ S, (if right v then (-1:ℝ) else 1) *
      ∑ i ∈ incident x y v, σ i| ≤ γ * (boundary x y S).card)

lemma from_degrees (he : ∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i) = s(v,u))
    (hinj : Function.Injective (fun i => s(x i,y i)))
    (hp : ∀ f : V → ℝ, ∃ a : ℝ, (∑ v, (G.degree v:ℝ)*(f v-a)^2) ≤
      C * ∑ i, (f (x i) - f (y i))^2) : Poincare univ x y C := by
  intro f
  obtain ⟨a,ha⟩ := hp f
  have hn (i : I) : x i ≠ y i := ((he _ _).mpr ⟨i,rfl⟩).ne
  refine ⟨a,le_trans (le_of_eq ?_) ha⟩
  unfold vol
  rw [← sum_oriented G x y he hinj hn (fun v _ => (f v-a)^2)]
  apply sum_congr rfl
  intro v _
  have hv : (univ.filter fun u => G.Adj v u) = G.neighborFinset v := by
    ext u; simp [mem_neighborFinset]
  rw [← sum_filter, hv, sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree]

omit [Fintype V] in
lemma cut_card (x y : I → V) (S : Finset V) :
    cut univ x y S = ((boundary x y S).card:ℝ) := by
  rw [cut,boundary,← sum_boole]
  apply sum_congr rfl
  intro i _
  by_cases hx : x i ∈ S <;> by_cases hy : y i ∈ S <;> simp [bit,hx,hy]

omit [Fintype V] in
lemma cut_vertex (hs : ∀ i, ¬right (x i) ∧ right (y i)) (σ : I → ℝ) (S : Finset V) :
    (∑ v ∈ S, (if right v then (-1:ℝ) else 1) * ∑ i ∈ incident x y v, σ i) =
    ∑ i, σ i * grad x y (bit S) i := by
  simp only [incident,sum_filter,Finset.mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  have hi := hs i
  have hn : x i ≠ y i := fun h => hi.1 (h.symm ▸ hi.2)
  have h (v : V) : (if right v then (-1:ℝ) else 1) *
      (if x i = v ∨ y i = v then σ i else 0) =
      (if x i = v then σ i else 0) - (if y i = v then σ i else 0) := by
    by_cases hx : x i = v
    · subst v; simp [hi.1,hn.symm]
    by_cases hy : y i = v
    · subst v; simp [hi.2,hn]
    simp [hx,hy]
  simp only [h,sum_sub_distrib,grad,bit]
  simp [mul_sub,mul_ite]

variable {k : ℕ} {d D' ε δ γ : ℝ} {F : Finset I} {σ : I → ℝ}

lemma Host.translate (H : Host G x y right b k r d D' C)
    (h : Simultaneous x y F (blockOf x y b) (4*β+8*ξ) (100*β) σ)
    (hε : 4*β+8*ξ ≤ ε) (hδ : 100*β ≤ δ) (hγ : 100*β ≤ γ) :
    Signing54 G x y right b F ε δ γ σ := by
  obtain ⟨ho,hz,hb,hv,he,hc⟩ := h
  refine ⟨fun i hi => ?_,hz,fun v c => hb (v,c),?_,?_,?_⟩
  · have h := ho i hi
    rcases _root_.le_total 0 (σ i) with h'|h'
    · left; rwa [abs_of_nonneg h'] at h
    · right; rw [abs_of_nonpos h'] at h; linarith
  · intro v
    have ht : (∑ i∈F.filter (fun i => x i = v ∨ y i = v), σ i) = ∑ i ∈ incident x y v, σ i := by
      apply sum_subset (filter_subset_filter _ (subset_univ F))
      intro i hi hni
      exact hz i fun hi' => hni (mem_filter.mpr ⟨hi',(mem_filter.mp hi).2⟩)
    rw [← ht,← H.degree_eq]
    exact (hv v).trans (mul_le_mul_of_nonneg_right hδ (Nat.cast_nonneg _))
  · intro f
    exact (he f).trans (mul_le_mul_of_nonneg_right hε (en_pos _ _ _ f))
  · intro S
    have ht : (∑ i ∈ F, σ i * grad x y (bit S) i) = ∑ i, σ i * grad x y (bit S) i := by
      apply sum_subset (subset_univ F)
      intro i _ hi; rw [hz i hi,zero_mul]
    rw [cut_vertex H.sides,← ht]
    have h := hc S
    rw [cut_card] at h
    exact h.trans (mul_le_mul_of_nonneg_right hγ (Nat.cast_nonneg _))

#print axioms from_degrees
#print axioms cut_card
#print axioms cut_vertex
#print axioms Host.translate
end
end Erdos585.Bands
