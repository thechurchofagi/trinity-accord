/- Apache-2.0. Separate the three possible failures in a graph without a twin pair. -/
import RepairJoint

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V]
variable {B : Type*} [DecidableEq B] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {a g₀ : ℕ} {d c C T : ℝ} {F : Finset (Sym2 V)} {Z : Finset V}

def Stuck (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (C d : ℝ) (g₀ : ℕ) :=
  ∃ A : Finset V, A.Nonempty ∧
    let J := G.induce (↑A : Set V)
    ∃ x' y' : Sym2 ↥A → ↥A, ∃ U : Finset (Sym2 ↥A), U.Nonempty ∧
      Ready J x' y' (side (fun v => right v.val)) U C d (tau d) g₀ ∧
      (∃ w : Sym2 ↥A → ℝ, (∀ i ∈ U, |w i - 1| ≤ tau d) ∧
        ∀ v, (∑ i ∈ U.filter (fun i => x' i = v ∨ y' i = v), w i) = d) ∧
      ¬ (Split.sub U).IsHamiltonian

theorem Finish.stuck (h : Finish G right x y F Z d C a g₀)
    (ha : 1 < (2:ℕ)^a) (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) :
    Stuck G right C d g₀ := by
  let A := univ \ Z
  let J := G.induce (↑A : Set V)
  obtain ⟨u,v,U,L,_,hp⟩ := h
  obtain ⟨R,hr,W,hw,hne⟩ := Finset.one_lt_card.mp (ha.trans_eq hp.card.symm)
  obtain ⟨hneR,hR,hf⟩ := hp.good R hr
  obtain ⟨hneW,hW,hh⟩ := hp.good W hw
  obtain ⟨i,hi⟩ := (hp.good R hr).1
  have had : J.Adj (u i) (v i) := by
    rw [← J.mem_edgeSet,hR.2.1 i hi]
    exact mem_edgeFinset.mp (hR.1 hi)
  let _ : Nontrivial ↥A := ⟨_,_,had.ne⟩
  refine ⟨A,⟨(u i).val,(u i).property⟩,u,v,?_⟩
  by_cases he : (Split.sub R).IsHamiltonian
  · refine ⟨W,hneW,hW,hh,?_⟩
    intro ht
    have hc : HasTwoEdgeDisjointCyclesSameVertexSet J :=
      Split.finish_of_hamiltonian hR.1 hW.1 (hp.sep R hr W hw hne) he ht
    exact hn (transfer_pair hc ⟨SimpleGraph.Copy.induce G (↑A : Set V)⟩)
  · exact ⟨R,hneR,hR,hf,he⟩

def Blocked (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (b : V → V → B) (d c T : ℝ) (a : ℕ) :=
  ∃ x y F, Near G x y right b F (2^a) (d*2^a) ((32*c)*T^2) ∧
    (∀ f, (1/32:ℝ)*en G.edgeFinset x y f ≤ en F x y f) ∧
    (∃ Z, LocalChoice F x y right Z (d*2^a)) ∧
    ∀ Z, LocalChoice F x y right Z (d*2^a) →
      ¬Tests F x y right Z (d*2^a) ((32*c)*T^2) ∧
      ¬Prepared G right b x y F Z (2^a) (d*2^a) ((32*c)*T^2)

theorem Stage.alternatives [Nonempty V] (h : Stage G right b d c T a g₀)
    (ha : 1 < (2:ℕ)^a) (hd : (2:ℝ)^3000 ≤ d)
    (hdeg : ∀ v, (d*2^a*16)/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ d*2^a*16)
    (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) (X : Finset V) :
    ∃ S, Repaired G (d*2^a*16) X S ∧
      let J := G.induce (↑S : Set V)
      let p := fun v : ↥S => right v.val
      let j := fun v u : ↥S => b v.val u.val
      ((¬Gap J p (c*T^2)) ∨ Blocked J p j d c T a ∨
        Stuck J p (stretch a (2*(32*c))*T^2) d g₀) := by
  obtain ⟨S,hS⟩ := repair_joint G (degree_min hd a).2 hdeg X
  refine ⟨S,hS,?_⟩
  intro J p j
  by_cases hg : Gap J p (c*T^2)
  · right
    have hn' : ¬HasTwoEdgeDisjointCyclesSameVertexSet J :=
      fun hh => hn (transfer_pair hh ⟨SimpleGraph.Copy.induce G (↑S : Set V)⟩)
    obtain ⟨u,v,E,H,_,he,hz,hf⟩ := (h.2 S hS.nonempty hS.rows).2.2 hg
    by_cases hs : Stuck J p (stretch a (2*(32*c))*T^2) d g₀
    · exact .inr hs
    · left
      refine ⟨u,v,E,H,he,hz,?_⟩
      intro W hW
      exact ⟨fun ht => hs ((hf W hW (.inl ht)).stuck ha hn'),
        fun ht => hs ((hf W hW (.inr ht)).stuck ha hn')⟩
  · exact .inl hg

theorem CommonSet.stuck (h : CommonSet G right b d T a g₀)
    (ha : 1 < (2:ℕ)^a) (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) :
    ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
      Stuck (G.induce (↑S : Set V)) (fun v => right v.val) (stretch a (2*(32*10))*T^2) d g₀ := by
  obtain ⟨S,hs,hr,_,_,_,_,_,_,_,_,_,hf⟩ := h
  exact ⟨S,hs,hr,hf.stuck ha (fun hh => hn
    (transfer_pair hh ⟨SimpleGraph.Copy.induce G (↑S : Set V)⟩))⟩

#print axioms Finish.stuck
#print axioms Stage.alternatives
#print axioms CommonSet.stuck
end
end Erdos585.Common
