/- Apache-2.0. A common input for the last stage of both degree regimes. -/
import AltSparse
import Screened

namespace Erdos585.Dense
open Common SimpleGraph Finset
universe u
variable {V : Type u} [Fintype V] [DecidableEq V]
  {G : SimpleGraph V} {X Y : Finset V} {N : V → Finset V}
  {h q g : ℕ} {T : ℝ}

theorem near_screen_to_host {B : Type u} [DecidableEq B] {b : V → V → B}
    {bad : Finset (Finset V)}
    (hs : Screen X Y N b bad g) (hv : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hx : X.Nonempty) (hd : Disjoint X Y) (hh : 256 ≤ h) (hq : h ≤ q)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x)
    (hr : ∀ x ∈ X, load Y N x ≤ q)
    (hl : 1023 * X.card * q ≤ 1024 * Y.card * h)
    (hbad : ∑ A ∈ bad, ((h:ℝ)/q)^A.card ≤ (X.card:ℝ)/32) :
    HostCopy G h T g := by
  classical
  obtain ⟨Z,M,hz,ha,hm,hl⟩ := near_sparse_pick bad hs.valid hh hq
    (fun y hy => ⟨(hn y hy).1,(hn y hy).2.1⟩) hr hl hbad
  let J := incidence X Z M
  have hm' : ∀ x ∈ X, M x ⊆ labels Z N x := fun x hx => (hm x hx).1
  have hsub (x) (hx : x ∈ X) : M x ⊆ Z := (hm' x hx).trans (filter_subset _ _)
  have hmem (x) (hx : x ∈ X) (y) (hy : y ∈ M x) : x ∈ N y :=
    (mem_filter.mp (hm' x hx hy)).2
  obtain ⟨hj,hb,hleft,hright,he⟩ := incidence_info G (hd.mono_right hz) hsub
    (fun x hx y hy => (hn y (hz (hsub x hx hy))).2.2 x (hmem x hx y hy))
  have hnz : Nonempty (↥X ⊕ ↥Z) := ⟨.inl (Classical.choice hx.to_subtype)⟩
  refine ⟨_,inferInstance,inferInstance,hnz,J,inferInstance,isRight X Z,inferInstance,
    B,inferInstance,tag X Z b,hj,⟨?_,hb,?_,hs.cycles hz hm' ha⟩,?_,?_⟩
  · rw [Fintype.card_sum,Fintype.card_coe,Fintype.card_coe,
      ← card_union_of_disjoint (hd.mono_right hz)]
    exact (Nat.cast_le.mpr (card_le_univ _)).trans hv
  · intro y hy j
    exact_mod_cast hs.blocks hz hm' ha y hy j
  · rintro (x|y)
    · rw [show J.degree (.inl x) = _ from hleft x]
      exact (hm x x.property).2
    · have hu : X.filter (fun x => y.val ∈ M x) ⊆ N y.val := by
        intro x hx
        exact hmem _ (mem_filter.mp hx).1 _ (mem_filter.mp hx).2
      have hle := (card_le_card hu).trans_eq (hn y.val (hz y.property)).2.1
      rw [show J.degree (.inr y) = _ from hright y]
      exact (Nat.cast_le.mpr hle).trans (le_mul_of_one_le_left (by positivity) (by norm_num))
  · rw [Fintype.card_sum,Fintype.card_coe,Fintype.card_coe,Nat.cast_add,
      show J.edgeFinset.card = _ from he,Nat.cast_sum]
    exact hl

#print axioms near_screen_to_host
end Erdos585.Dense
