/- Apache-2.0. Transfer the original weighted-degree and Poincare
   hypotheses to matching coordinates, with a loss of only a factor four. -/
import MixWalkGraph
namespace Erdos585.Switching
open Finset SimpleGraph Common Bands
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
    {p : V → Prop} [DecidablePred p] {w : Sym2 V → ℝ} {d C T : ℝ}

section
variable [Fintype I] [Nonempty I]
    (l r : I ↪ V) (hl : ∀ v, (∃ i, l i = v) ↔ ¬p v) (hr : ∀ v, (∃ i, r i = v) ↔ p v)
    (hd : 0 < d) (hw : ∀ e∈G.edgeFinset, |w e - 1| ≤ 1/2)
    (hs : ∀ v, ∑ u ∈ G.neighborFinset v, w s(v,u) = d)

omit [DecidableEq V] [Nonempty I] in
include hl hr hd hw in
private lemma pair_energy (f : V → ℝ) :
    (∑ e : Links G p, (f (leftEnd e)-f (rightEnd e))^2) ≤
      2*d * ∑ i, ∑ j, edgeP G w d (l i) (r j) * (f (l i)-f (r j))^2 := by
  classical
  choose x hx using (fun e : Links G p => (hl _).mpr e.property.2.1)
  choose y hy using (fun e : Links G p => (hr _).mpr e.property.2.2)
  let φ : Links G p → I × I := fun e => (x e,y e)
  have hi : Function.Injective φ := by
    intro e e' he
    obtain ⟨hx',hy'⟩ := Prod.mk.inj he
    exact Subtype.ext (Prod.ext ((hx e).symm.trans ((congrArg l hx').trans (hx e')))
      ((hy e).symm.trans ((congrArg r hy').trans (hy e'))))
  let b : I × I → ℝ := fun z => edgeP G w d (l z.1) (r z.2)*(f (l z.1)-f (r z.2))^2
  have he : ∑ z, b z = ∑ i, ∑ j, edgeP G w d (l i) (r j) * (f (l i)-f (r j))^2 :=
    Fintype.sum_prod_type b
  rw [← he,mul_sum]
  apply sum_le_sum_of_injOn φ hi.injOn (fun _ _ => mem_univ _)
  · intro e _
    simp only [φ,b,hx,hy,leftEnd,rightEnd]
    rw [← mul_assoc]
    exact le_mul_of_one_le_left (sq_nonneg _) ((edgeP_bounds hd hw _ _).2.2 e.property.1)
  · intro z _ _
    exact mul_nonneg (by positivity)
      (mul_nonneg (edgeP_bounds hd hw _ _).2.1.1 (sq_nonneg _))

omit [Nonempty I] in
include hd hw hs in
private lemma pair_variance (f : V → ℝ) (z : ℝ) :
    d/2 * (∑ i, (f (l i)-z)^2) ≤ ∑ v, (G.degree v:ℝ)*(f v-z)^2 := by
  rw [mul_sum]
  apply sum_le_sum_of_injOn l l.injective.injOn (fun _ _ => mem_univ _)
  · exact fun i _ => mul_le_mul_of_nonneg_right (edgeP_degree hd hw hs _) (sq_nonneg _)
  · exact fun i _ _ => by positivity

include hl hr hd hw hs in
theorem bip_gap (hg : Gap G p C) (hc : 0 ≤ C) (f g : I → ℝ) :
    ∃ z : ℝ, (∑ i, (f i-z)^2) ≤ 4*C * ∑ i, ∑ j, edgeP G w d (l i) (r j)*(f i-g j)^2 := by
  let F : V → ℝ := fun v => if p v then g (Function.invFun r v) else f (Function.invFun l v)
  have hF (i : I) : F (l i) = f i := by
    unfold F
    rw [ite_eq_right ((hl _).mp ⟨i,rfl⟩),Function.leftInverse_invFun l.injective i]
  have hR (j : I) : F (r j) = g j := by
    unfold F
    rw [ite_eq_left ((hr _).mp ⟨j,rfl⟩),Function.leftInverse_invFun r.injective j]
  obtain ⟨z,hz⟩ := hg F
  have he := ((pair_variance l hd hw hs F z).trans hz).trans
    (mul_le_mul_of_nonneg_left (pair_energy l r hl hr hd hw F) hc)
  simp only [hF,hR] at he
  refine ⟨z,le_of_mul_le_mul_left ?_ (by positivity : 0 < d/2)⟩
  exact he.trans_eq (by ring)
end

variable [Nonempty V]

theorem weighted_matrix (hb : ∀ i j, G.Adj i j → (p i ↔ ¬p j))
    (hg : Gap G p (C*T^2)) (hw : ∀ e∈G.edgeFinset, |w e - 1| ≤ 1/2)
    (hs : ∀ v, ∑ u ∈ G.neighborFinset v, w s(v,u) = d)
    (hd : 0 < d) (hc : 0 < C) :
    ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I)
      (l r : I ↪ V) (P : Matrix I I ℝ),
      (∀ i j, l i ≠ r j) ∧ (∀ x, (∃ i, l i = x) ∨ ∃ i, r i = x) ∧
      (∀ i j, 0 < P i j ↔ G.Adj (l i) (r j)) ∧
      (∀ i j, 0 ≤ P i j ∧ P i j ≤ (4/d)/2) ∧
      (∀ i, ∑ j, P i j = 1) ∧ (∀ j, ∑ i, P i j = 1) ∧
      ∀ f h : I → ℝ, ∃ z : ℝ,
        (∑ i, (f i-z)^2) ≤ (4*(C*T^2)) * ∑ i, ∑ j, P i j*(f i-h j)^2 := by
  obtain ⟨I,_,_,l,r,hl,hr⟩ := bip_labels hb (edgeP_rows hd hs)
  have he (v : V) : (∃ i, l i = v) ∨ ∃ i, r i = v := by
    rw [hl,hr]
    exact or_iff_not_imp_left.mpr not_not.mp
  have hI : Nonempty I := by
    obtain ⟨v⟩ := ‹Nonempty V›
    rcases he v with ⟨i,_⟩|⟨i,_⟩ <;> exact ⟨i⟩
  obtain ⟨h₁,h₂⟩ := bip_sums l r hl hr hb (edgeP_rows hd hs)
  refine ⟨I,inferInstance,inferInstance,hI,l,r,Matrix.of (fun i j => edgeP G w d (l i) (r j)),
    ?_,he,fun i j => (edgeP_bounds hd hw _ _).1,fun i j => (edgeP_bounds hd hw _ _).2.1,
    h₁,h₂,bip_gap l r hl hr hd hw hs hg (by positivity)⟩
  intro i j hij
  exact (hl _).mp ⟨i,hij⟩ ((hr _).mp ⟨j,rfl⟩)

#print axioms bip_gap
#print axioms weighted_matrix
end
end Erdos585.Switching

