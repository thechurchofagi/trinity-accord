/- Apache-2.0. Keep all four classes. Allow redistributing the other
   edges in any manner, without asserting high girth of a union. -/
import ThreeClasses
import Holes
namespace Erdos585.Dense
open Finset SimpleGraph Common Energy Router Posa
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {h g : ℕ} {T : ℝ}

def Blocked (L : Finset (Ed V)) (U : Ed V) (g : ℕ) : Prop :=
  ¬ (Split.sub U).IsHamiltonian ∧ ¬ Wired U ∧
  ∀ R ∈ L, R ⊆ U → Conflict R ∧ Holes (Split.sub U) g

def Standoff (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ (W : Type) (_ : Fintype W) (_ : DecidableEq W) (_ : Nontrivial W)
    (J : SimpleGraph W) (_ : DecidableRel J.Adj), J ⊑ G ∧
    (Fintype.card W : ℝ) ≤ Real.exp T ∧
    ∃ (p : W → Prop) (_ : DecidablePred p) (x y : Sym2 W → W)
      (L : Finset (Ed W)),
      (∀ i j, J.Adj i j → (p i ↔ ¬p j)) ∧
      L.card = 4 ∧ (∀ R ∈ L, ∀ S ∈ L, R ≠ S → Disjoint R S) ∧
      (∀ R ∈ L,
        Ready J x y (side p) R (gapCost*T^2) (target h) (tau (target h)) g ∧
        (∃ w : Sym2 W → ℝ, (∀ i ∈ R, |w i - 1| ≤ tau (target h)) ∧
          ∀ z, (∑ i ∈ R.filter (fun i => x i = z ∨ y i = z), w i) = target h) ∧
        (∀ P ⊆ R, P.card ≤ 2 → ∃ E ⊆ R, P ⊆ E ∧ RegularEdges E 2) ∧
        (∀ f, Flat R f → ∀ u v, f u = f v)) ∧
      ∀ U ⊆ J.edgeFinset, ∀ B ⊆ J.edgeFinset, Disjoint U B →
        Blocked L U g ∨ Blocked L B g

theorem finish_four {right : V → Prop} [DecidablePred right] {x y : Sym2 V → V}
    {F : Ed V} {Z : Finset V} {V' : Type} [Fintype V'] [DecidableEq V']
    {G' : SimpleGraph V'} (hsub : G ⊑ G')
    (hf : Finish G right x y F Z (target h) (gapCost*T^2) 2 g)
    (hs : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    (hd : 2^3000 ≤ target h) (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G') :
    Standoff G' h T g := by
  classical
  let A := univ \ Z
  let J := G.induce (↑A : Set V)
  let p := fun v : ↥A => right v.val
  obtain ⟨u,v,U,L,_,hp⟩ := hf
  obtain ⟨R,hr⟩ := card_pos.mp (show 0 < #L by rw [hp.card]; positivity)
  obtain ⟨hneR,hR,_⟩ := hp.good R hr
  obtain ⟨i,hi⟩ := hneR
  have had : J.Adj (u i) (v i) := by
    rw [← J.mem_edgeSet,hR.2.1 i hi]
    exact mem_edgeFinset.mp (hR.1 hi)
  let _ : Nontrivial ↥A := ⟨_,_,had.ne⟩
  have hJ : J ⊑ G' :=
    (show J ⊑ G from ⟨SimpleGraph.Copy.induce G (↑A : Set V)⟩).trans hsub
  have hbp (i j : ↥A) (ha : J.Adj i j) : p i ↔ ¬p j := hb _ _ ha
  refine ⟨↥A,inferInstance,inferInstance,inferInstance,J,inferInstance,hJ,?_,
    p,inferInstance,u,v,L,hbp,hp.card,hp.sep,?_,?_⟩
  · apply le_trans _ hs
    exact_mod_cast Fintype.card_le_of_injective (fun i : ↥A => i.val) Subtype.val_injective
  · intro S hS
    obtain ⟨_,hgood,hw⟩ := hp.good S hS
    exact ⟨hgood,hw,extend_two hgood hd,fun _ ht => no_flat hgood hd ht⟩
  have hblock (B : Ed ↥A) (hB : B ⊆ J.edgeFinset) (hnB : ¬ (Split.sub B).IsHamiltonian) :
      Blocked L B g := by
    refine ⟨hnB,fun hw => hnB (hw.hamilton hB),?_⟩
    intro S hS hsb
    have hm : Split.sub S ≤ Split.sub B := fun _ _ he => ⟨hsb he.1,he.2⟩
    have hg := (hp.good S hS).2.1
    exact ⟨conflict hg hd (fun hh => hnB (IsHamiltonian.mono hm hh)),
      holes hg hd hbp hm hnB⟩
  intro B hB D hD hBD
  by_cases hh : (Split.sub B).IsHamiltonian
  · exact .inr (hblock D hD (fun hh' => hn (transfer_pair
      (Split.finish_of_hamiltonian hB hD hBD hh hh') hJ)))
  · exact .inl (hblock B hB hh)

/-- A single choice of four classes constrains every disjoint pair of
    edge sets, including pairs that use different portions of a spare class. -/
theorem host_four :
    ∃ H : ℕ, 256 ≤ H ∧ ∀ h : ℕ, H ≤ h →
    ∃ A L : ℝ, 0 < A ∧ 1 ≤ L ∧ ∀ T : ℝ, L ≤ T →
    ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj],
    HostCopy G h T g → ¬HasTwoEdgeDisjointCyclesSameVertexSet G → Standoff G h T g := by
  obtain ⟨M,hM,hw⟩ := wide_common.{0,0}
  obtain ⟨n,hn⟩ := exists_nat_gt (M * 512 / 9)
  refine ⟨max 256 n,le_max_left _ _,?_⟩
  intro h hh
  have hnh : (n:ℝ) ≤ h := Nat.cast_le.mpr ((le_max_right _ _).trans hh)
  have hD : M ≤ target h := by unfold target; linarith
  obtain ⟨A,L,hA,hL,hg⟩ := hw _ hD 2
  refine ⟨A,L,hA,hL,?_⟩
  intro T ht g hg' V _ _ G _ host hnG
  obtain ⟨Y,_,_,_,J,_,r,_,B,_,b,hj,hc,hv,he⟩ := host
  have eq : target h*2^2*16 = (9/8:ℝ)*h := by unfold target; ring
  rw [← eq] at hv he
  obtain ⟨W,_,_,_,_,S,_,_,hs,_,_,_,_,_,_,_,_,_,hf⟩ := hg T ht g hg' J r b hc hv he
  have hW := SimpleGraph.Copy.induce J (↑W : Set Y)
  have hS := SimpleGraph.Copy.induce (J.induce (↑W : Set Y)) (↑S : Set ↥W)
  have hsub : (J.induce (↑W : Set Y)).induce (↑S : Set ↥W) ⊑ J := ⟨hW.comp hS⟩
  exact finish_four (hsub.trans hj) hf hs.size hs.sides (hM.trans hD) hnG

#print axioms finish_four
#print axioms host_four
end
end Erdos585.Dense
