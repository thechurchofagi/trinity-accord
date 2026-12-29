/- Apache-2.0. Balance a row band with the column side by sampling
   columns, clipping each retained row independently. -/
import MildSample
import Incidence
open Finset SimpleGraph
namespace Erdos585.Dense.Mild

variable {V : Type} [DecidableEq V] {s b d : ℕ} {X Y : Finset V}
    {N : V → Finset V}

private lemma balanced_pick (hs : 2 ≤ s) (hd : 0 < d)
    (hb : ∀ x ∈ X, d ≤ load Y N x ∧ load Y N x ≤ 2*d)
    (hw : (X.card+Y.card)*s ≤ 4*(b+1)* ∑ x ∈ X, load Y N x) :
    ∃ S ⊆ Y, s*(X.card+S.card) ≤
      16*(b+1)*∑ x ∈ X, min (load S N x) (2*s) := by
  let p := min (1:ℝ) ((s:ℝ)/(2*d))
  have hpos : (0:ℝ) < 2*d := by positivity
  have hp : 0 ≤ p := by unfold p;positivity
  have hp1 : p ≤ 1 := min_le_left _ _
  apply pick hp hp1 hs
  · intro x hx
    have hu : (load Y N x:ℝ) ≤ 2*d := by exact_mod_cast (hb x hx).2
    exact (mul_le_mul_of_nonneg_left hu hp).trans
      ((le_div_iff₀ hpos).mp (min_le_right _ _))
  let m := (↑(∑ x ∈ X, load Y N x) : ℝ)
  have hE : (X.card+Y.card:ℝ)*s ≤ 4*(b+1:ℝ)*m := by unfold m;exact_mod_cast hw
  have hY : (s:ℝ)*(p*Y.card) ≤ 4*(b+1:ℝ)*(p*m) := by
    linarith only [mul_le_mul_of_nonneg_left hE hp,
      show 0 ≤ p*(X.card:ℝ)*s by positivity]
  have hX : (s:ℝ)*X.card ≤ 4*(b+1:ℝ)*(p*m) := by
    by_cases hl : (1:ℝ) ≤ (s:ℝ)/(2*d)
    · rw [show p = 1 from min_eq_left hl,one_mul]
      linarith only [hE,show (0:ℝ) ≤ (Y.card:ℝ)*s by positivity]
    have hp' : p*(2*d) = (s:ℝ) := by
      rw [show p = (s:ℝ)/(2*d) from min_eq_right (le_of_not_ge hl)]
      exact div_mul_cancel₀ _ hpos.ne'
    have hlo : (X.card:ℝ)*d ≤ m := by
      have he := sum_le_sum (s:=X) (fun x hx => (hb x hx).1)
      rw [sum_const,smul_eq_mul] at he
      unfold m
      exact_mod_cast he
    have hlow := mul_le_mul_of_nonneg_left hlo hp
    have hm : 0 ≤ p*m := by unfold m; positivity
    linarith only [hlow,congrArg (fun t : ℝ => t * X.card) hp',hm,
      mul_nonneg (Nat.cast_nonneg b) hm]
  change (s:ℝ)*(X.card+p*Y.card) ≤ 8*(b+1:ℝ)*(p*m)
  linarith only [hX,hY]

theorem balanced {G : SimpleGraph V} (hl : Low G s (2^b)) (hs : 2 ≤ s) :
    ∃ (W : Type) (_ : Fintype W) (_ : DecidableEq W) (_ : Nonempty W)
      (J : SimpleGraph W) (_ : DecidableRel J.Adj) (r : W → Prop),
      J ⊑ G ∧ (∀ i j, J.Adj i j → (r i ↔ ¬r j)) ∧ (∀ w, J.degree w ≤ 2*s) ∧
      s * Fintype.card W ≤ 16*(b+1)*J.edgeFinset.card := by
  classical
  obtain ⟨X,Y,N,hxy,hx,_,hN,hd,he⟩ := hl
  have hsum : ∑ x ∈ X, load Y N x = ∑ y ∈ Y, (N y).card := by
    rw [load_sum]
    exact sum_congr rfl fun y hy => congrArg card (inter_eq_left.mpr (hN y hy).1)
  rw [← hsum] at he
  obtain ⟨A,hA,d,hd',hb,ha⟩ := band _ hd
  have hw : (X.card+Y.card)*s ≤ 4*(b+1)*∑ x ∈ A, load Y N x := by
    rw [mul_assoc 4]
    exact he.trans (Nat.mul_le_mul_left 4 ha)
  have non : A.Nonempty := by
    by_contra h
    have hem := not_nonempty_iff_eq_empty.mp h
    rw [hem,sum_empty,mul_zero] at hw
    exact (Nat.mul_pos (Nat.add_pos_left (card_pos.mpr hx) Y.card)
      (by omega : 0 < s)).not_ge hw
  have hw' : (A.card+Y.card)*s ≤ 4*(b+1)*∑ x ∈ A, load Y N x :=
    (Nat.mul_le_mul_right _ (Nat.add_le_add_right (card_le_card hA) _)).trans hw
  obtain ⟨S,hS,hcost⟩ := balanced_pick hs hd' hb hw'
  have select (x : V) : ∃ M ⊆ S.filter (fun y => x ∈ N y), M.card = min (load S N x) (2*s) :=
    exists_subset_card_eq (min_le_left _ _)
  choose M hM hcap using select
  let J := incidence A S M
  have hmem (x) (y) (hy : y ∈ M x) := mem_filter.mp (hM x hy)
  obtain ⟨hj,hr,hleft,hright,htot⟩ := incidence_info G (hxy.mono hA hS)
    (fun x _ y hy => (hmem x y hy).1)
    (fun x _ y hy => (hN y (hS (hmem x y hy).1)).2.2 x (hmem x y hy).2)
  have hne : Nonempty (↥A ⊕ ↥S) := ⟨.inl (Classical.choice non.to_subtype)⟩
  refine ⟨_,inferInstance,inferInstance,hne,J,inferInstance,isRight A S,hj,hr,?_,?_⟩
  · rintro (x|y)
    · rw [show J.degree _ = _ from hleft x,hcap]
      exact min_le_right _ _
    · have hu : A.filter (fun x => y.val ∈ M x) ⊆ N y.val := by
        intro x hx'
        exact (hmem x _ (mem_filter.mp hx').2).2
      rw [show J.degree _ = _ from hright y]
      exact (card_le_card hu).trans ((hN _ (hS y.property)).2.1.trans (by omega))
  · rw [Fintype.card_sum,Fintype.card_coe,Fintype.card_coe,
      show J.edgeFinset.card = _ from htot]
    simp_rw [hcap]
    exact hcost

#print axioms balanced
end Erdos585.Dense.Mild
