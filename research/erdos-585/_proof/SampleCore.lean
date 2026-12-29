/- Apache-2.0. Degree-proportional sampling on an actual expanding core. -/
import Present
import RowSign
import RowRound
import SampleRows
import RoundCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}

structure Context (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) (b : V → V → B)
    (m g₀ : ℕ) (T : ℝ) : Prop where
  size : (Fintype.card V:ℝ) ≤ Real.exp T
  sides : ∀ v u, G.Adj v u → (right v ↔ ¬right u)
  blocks : ∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ m
  cycle : Cycles G right b g₀

def Gap (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (C : ℝ) := ∀ f : V → ℝ, ∃ a : ℝ, (∑ v, (G.degree v:ℝ)*(f v-a)^2) ≤
    C * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2

def Rows (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) (D : ℝ) :=
  let p := fun v => (G.degree v:ℝ)/D
  ∀ v, |(∑ i∈(G.neighborFinset v).filter (· ∈ S), 1/p i) - (G.degree v:ℝ)| ≤
    D^(-(1:ℝ)/16) * (G.degree v:ℝ)

def Sample (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ) :=
  (∀ v, D/12 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D) ∧
  ∃ w : Sym2 V → ℝ, (∀ i ∈ G.edgeFinset, 1/16 ≤ w i ∧ w i ≤ 9/16) ∧
    ∀ v, |(∑ u ∈ G.neighborFinset v, w s(v,u)) - D/16| ≤ D^(-(1:ℝ)/16) * (D/16)

variable {T : ℝ}
omit [DecidablePred right] [DecidableEq V] in
theorem Context.restrict (H : Context G right b m g₀ T) (A : Finset V) :
    Context (G.induce (↑A : Set V)) (fun v => right v.val)
      (fun v u => b v.val u.val) m g₀ T := by
  obtain ⟨h₁,h₂,h₃,h₄⟩ := induce_structure G right b H.size H.sides H.cycle H.blocks A
  exact ⟨h₁,h₂,h₃,h₄⟩

/-- The expanding core, followed by a nonempty sample with every
inverse-degree row and the weighted degree targets. -/
theorem core_rows [Nonempty V] {d : ℕ} (H : Context G right b m g₀ T)
    (hT : 1 ≤ T) (hd : (2:ℝ)^2000 ≤ (d:ℝ)) (hreg : G.IsRegularOfDegree d) :
    ∃ A : Finset V, A.Nonempty ∧
    let J := G.induce (↑A : Set V)
    let p := fun v : ↥A => right v.val
    let j := fun v u : ↥A => b v.val u.val
    Context J p j m g₀ T ∧
    (∀ v, (d:ℝ)/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ d) ∧
    Gap J p (5000*T^2) ∧
    (∃ S : Finset ↥A, S.Nonempty ∧ Rows J S d) ∧
    ∀ S : Finset ↥A, Rows J S d →
      Context (J.induce (↑S : Set ↥A)) (fun v => p v.val) (fun v u => j v.val u.val) m g₀ T ∧
      Sample (J.induce (↑S : Set ↥A)) d := by
  have hpos : 0 < d := by exact_mod_cast (lt_of_lt_of_le (by positivity) hd : (0:ℝ)<d)
  obtain ⟨A,hA,hn,hbip,hsize,hcycle,hdeg,hgap⟩ :=
    induce_core G right b hpos hreg hT H.size H.sides H.cycle H.blocks
  refine ⟨A,hA,?_⟩
  intro J p j
  have hj : Context J p j m g₀ T := ⟨hn,hbip,hsize,hcycle⟩
  let _ : Nonempty ↥A := hA.to_subtype
  exact ⟨hj,hdeg,hgap,row_round J hd hdeg (row_sign J hd hdeg),
    fun S hr => ⟨hj.restrict S,sample_rows J S hd hdeg hr⟩⟩

structure Near (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    (right : V → Prop) (b : V → V → B)
    (F : Finset (Sym2 V)) (m : ℕ) (D C : ℝ) : Prop where
  sub : F ⊆ G.edgeFinset
  ends : ∀ i∈F, s(x i,y i) = i
  sides : ∀ i∈F, ¬right (x i) ∧ right (y i)
  size : ∀ j, Split.deg F (blockOf x y b) j ≤ m
  gap : Poincare F x y C
  almost : ∀ v, |vol F x y (bit {v}) - D| ≤ (D^(-(1:ℝ)/24)/2)*D

theorem sample_to_near :
    ∃ M : ℝ, (2:ℝ)^2000 ≤ M ∧ ∀ D : ℝ, ∀ m : ℕ, 1 ≤ m → M*m ≤ D →
    ∀ c : ℝ, 0 ≤ c → ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
      (b : V → V → B), Context G right b m g₀ T → Sample G D → Gap G right (c*T^2) →
    ∃ x y F, Near G x y right b F m (D/16) ((32*c)*T^2) ∧
      (∀ i∈G.edgeFinset, s(x i,y i)=i) ∧ ∀ f, (1/32:ℝ)*en G.edgeFinset x y f ≤ en F x y f := by
  obtain ⟨M,hM,h⟩ := round_core.{u,w}
  refine ⟨M,hM,?_⟩
  intro D m hm hd c hc
  obtain ⟨A,T₀,hA,hT₀,ht⟩ := h D m (by exact_mod_cast hm) hd c hc
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V B _ _ _ G _ right _ b H hsample hgap
  obtain ⟨hdeg,w,hw,hv⟩ := hsample
  obtain ⟨x,y,he,hs,hb,hp,hl,hi⟩ := present_edges G right b H.sides (by positivity) H.blocks hgap
  obtain ⟨R,hR,hP,hD,hq⟩ := ht T hT g₀ hg G x y right b G.edgeFinset H.size Subset.rfl he hs
    (fun v => by rw [hl]; exact hdeg v) hb H.cycle hp w hw (fun v => by rw [hi]; exact hv v)
  exact ⟨x,y,R,⟨hR,fun i h' => he i (hR h'),fun i h' => hs i (hR h'),
    fun j => (Split.mono_deg hR _ _).trans (by exact_mod_cast hb j),hP,hD⟩,he,hq⟩

#print axioms Context.restrict
#print axioms core_rows
#print axioms sample_to_near
end
end Erdos585.Common
