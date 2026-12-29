/- Apache-2.0. A common input for the last stage of both degree regimes. -/
import WideInput
import LabelCycles
import SparsePick

namespace Erdos585.Dense
open Common SimpleGraph Finset
universe u
variable {V : Type u} [Fintype V] [DecidableEq V]
  {G : SimpleGraph V} {X Y : Finset V} {N : V → Finset V}
  {h q g : ℕ} {T : ℝ}

/-- A bounded maximum degree together with a density floor, allowing
    arbitrary deficits at individual vertices. -/
def HostCopy (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ (W : Type u) (_ : Fintype W) (_ : DecidableEq W) (_ : Nonempty W)
    (J : SimpleGraph W) (_ : DecidableRel J.Adj) (r : W → Prop)
    (_ : DecidablePred r) (B : Type u) (_ : DecidableEq B) (b : W → W → B),
    J ⊑ G ∧ Context J r b 4 g T ∧
    (∀ v, (J.degree v:ℝ) ≤ 9/8*h) ∧
    (5/12:ℝ)*(9/8*h)*Fintype.card W ≤ J.edgeFinset.card

theorem screen_to_host {B : Type u} [DecidableEq B] {b : V → V → B}
    {bad : Finset (Finset V)}
    (hs : Screen X Y N b bad g) (hv : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hx : X.Nonempty) (hd : Disjoint X Y) (hh : 128 ≤ h) (hq : h ≤ q)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x)
    (hr : ∀ x ∈ X, load Y N x = q)
    (hbad : ∑ A ∈ bad, ((h:ℝ)/q)^A.card ≤ (X.card:ℝ)/32) :
    HostCopy G h T g := by
  classical
  obtain ⟨Z,M,hz,ha,hm,hl⟩ := sparse_pick bad hs.valid hh hq
    (fun y hy => ⟨(hn y hy).1,(hn y hy).2.1⟩) hr hbad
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

noncomputable def target (h : ℕ) : ℝ := 9/512 * h
noncomputable def gapCost : ℝ := stretch 2 (2*(32*4320000))

/-- The conclusion in the absence of a pair has three simultaneous classes. -/
theorem host_packing :
    ∃ H : ℕ, 128 ≤ H ∧ ∀ h : ℕ, H ≤ h →
    ∃ A L : ℝ, 0 < A ∧ 1 ≤ L ∧ ∀ T : ℝ, L ≤ T →
    ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type u} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj],
    HostCopy G h T g → HasTwoEdgeDisjointCyclesSameVertexSet G ∨
      Packed G (target h) gapCost T 2 g := by
  obtain ⟨M,_,hw⟩ := wide_packing.{u,u}
  obtain ⟨n,hn⟩ := exists_nat_gt (M * 512 / 9)
  refine ⟨max 128 n,le_max_left _ _,?_⟩
  intro h hh
  have hnh : (n:ℝ) ≤ h := Nat.cast_le.mpr ((le_max_right _ _).trans hh)
  have hM : M ≤ target h := by unfold target; linarith
  obtain ⟨A,L,hA,hL,hg⟩ := hw _ hM 2 (by decide)
  refine ⟨A,L,hA,hL,?_⟩
  intro T ht g hh' V _ _ G _ host
  obtain ⟨W,_,_,_,J,_,r,_,B,_,b,hj,hc,hv,he⟩ := host
  have eq : target h*2^2*16 = (9/8:ℝ)*h := by unfold target; ring
  rw [← eq] at hv he
  exact (hg T ht g hh' J r b hc hv he).imp
    (fun pair => transfer_pair pair hj) (fun pack => pack.lift hj)

#print axioms screen_to_host
#print axioms host_packing
end Erdos585.Dense
