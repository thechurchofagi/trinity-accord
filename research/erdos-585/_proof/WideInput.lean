/- Apache-2.0. Density version of the common-set construction. -/
import JointPacking
import WideCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {a g₀ : ℕ} {d T : ℝ}

def WideAfter (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    let j := fun v u : ↥S => b v.val u.val
    Context J p j (2^a) g₀ T ∧ Sample J (d*2^a*16) ∧
    Gap J p (4320000*T^2) ∧ Rounds J p j d 4320000 T a g₀

theorem wide_sample :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ,
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    (∀ v, (G.degree v:ℝ) ≤ d*2^a*16) →
    (5/12:ℝ)*(d*2^a*16)*Fintype.card V ≤ G.edgeFinset.card →
    ∃ W : Finset V, W.Nonempty ∧
      let J := G.induce (↑W : Set V)
      let p := fun v : ↥W => right v.val
      let j := fun v u : ↥W => b v.val u.val
      Context J p j (2^a) g₀ T ∧
      (∀ v, (d*2^a*16)/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ d*2^a*16) ∧
      Gap J p (20000*T^2) ∧ WideAfter J p j d T a g₀ := by
  obtain ⟨M,hM,hm⟩ := common_stage.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a
  have hh : 20000 ≤ d := (show (20000:ℝ) ≤ 2^3000 from
    (show (20000:ℝ) ≤ 2^16 by norm_num).trans
      (pow_le_pow_right₀ (by norm_num) (by decide))).trans (hM.trans hd)
  have hd' : 0 ≤ d := le_trans (by norm_num) hh
  have hbase : 20000*(↑(2^a:ℕ):ℝ) ≤ d*2^a*16 := by
    push_cast
    exact (mul_le_mul_of_nonneg_right hh (by positivity)).trans
      (le_mul_of_one_le_right (by positivity) (by norm_num))
  obtain ⟨A,S,hA,hS,ha⟩ := hm d hd a 4320000 (by norm_num)
  obtain ⟨E,L,_,_,he⟩ := degree_sample.{u,w} (d*2^a*16) (2^a)
    (degree_min (hM.trans hd) a).2 (one_le_pow₀ (by norm_num)) hbase 20000 (by norm_num)
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H cap dens
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  have hdpos : 0 < d := lt_of_lt_of_le (by norm_num) hh
  obtain ⟨W,hw,hk,hdeg,hgap⟩ := wide_core H (hS.trans hs) (by positivity : 0 < d*2^a*16) cap dens
  let _ : Nonempty ↥W := hw.to_subtype
  have hstage := ha T hs g₀ hA' _ _ _ hk hdeg
  refine ⟨W,hw,hk,hdeg,hgap,?_⟩
  obtain ⟨_,_,U,_,_,hu,hgU⟩ := he T hl g₀ hE' _ _ _ hk hdeg hgap
  rw [show (216:ℝ)*20000 = 4320000 by norm_num] at hgU
  obtain ⟨hc,hm',hr⟩ := hstage.2 U hu.nonempty hu.rows
  exact ⟨U,hu.nonempty,hu.rows,hc,hm',hgU,hr hgU⟩

def WideFull (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    let j := fun v u : ↥S => b v.val u.val
    Context J p j (2^a) g₀ T ∧ Sample J (d*2^a*16) ∧ Gap J p (4320000*T^2) ∧
    ∃ x y F Z, Near J x y p j F (2^a) (d*2^a) ((32*4320000)*T^2) ∧
      (∀ f, (1/32:ℝ)*en J.edgeFinset x y f ≤ en F x y f) ∧
      LocalChoice F x y p Z (d*2^a) ∧
      Finish J p x y F Z d (stretch a (2*(32*4320000))*T^2) a g₀

theorem wide_common :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ,
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    (∀ v, (G.degree v:ℝ) ≤ d*2^a*16) →
    (5/12:ℝ)*(d*2^a*16)*Fintype.card V ≤ G.edgeFinset.card →
    ∃ W : Finset V, W.Nonempty ∧
      let J := G.induce (↑W : Set V)
      let p := fun v : ↥W => right v.val
      let j := fun v u : ↥W => b v.val u.val
      Context J p j (2^a) g₀ T ∧
      (∀ v, (d*2^a*16)/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ d*2^a*16) ∧
      Gap J p (20000*T^2) ∧ WideFull J p j d T a g₀ := by
  obtain ⟨M,hM,hm⟩ := wide_sample.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a
  have hh : 65536 ≤ d := (show (65536:ℝ) ≤ 2^3000 from
    (show (65536:ℝ) ≤ 2^16 by norm_num).trans
      (pow_le_pow_right₀ (by norm_num) (by decide))).trans (hM.trans hd)
  have hd' : 0 ≤ d := le_trans (by norm_num) hh
  have hbase : 65536*(↑(2^a:ℕ):ℝ) ≤ d*2^a := by
    push_cast
    exact mul_le_mul_of_nonneg_right hh (by positivity)
  have hdegmin := (degree_min (hM.trans hd) a).1
  obtain ⟨A,S,hA,hS,ha⟩ := hm d hd a
  obtain ⟨E,L,_,_,he⟩ := balancing.{u,w} (d*2^a) (2^a)
    hdegmin (one_le_pow₀ (by norm_num)) hbase (32*4320000) (by norm_num)
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H cap dens
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  obtain ⟨W,hw,hk,hdeg,hgap,hstage⟩ := ha T hs g₀ hA' G right b H cap dens
  obtain ⟨R,hr,hrow,hc,hsm,hgp,x,y,F,K,_,hen,_,hsplit⟩ := hstage
  let _ : Nonempty ↥R := hr.to_subtype
  obtain ⟨Z,hz,_,_,hready⟩ := he T hl g₀ hE' _ _ _ hc x y F K
  exact ⟨W,hw,hk,hdeg,hgap,R,hr,hrow,hc,hsm,hgp,x,y,F,Z,K,hen,hz,
    hsplit Z hz (.inr hready)⟩

theorem wide_packing :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, 1 < (2:ℕ)^a →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    (∀ v, (G.degree v:ℝ) ≤ d*2^a*16) →
    (5/12:ℝ)*(d*2^a*16)*Fintype.card V ≤ G.edgeFinset.card →
    HasTwoEdgeDisjointCyclesSameVertexSet G ∨
      Packed G d (stretch a (2*(32*4320000))) T a g₀ := by
  obtain ⟨M,hM,hm⟩ := wide_common.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a _
  obtain ⟨A,L,hA,hL,h⟩ := hm d hd a
  refine ⟨A,L,hA,hL,?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H cap dens
  by_cases hp : HasTwoEdgeDisjointCyclesSameVertexSet G
  · exact .inl hp
  obtain ⟨W,_,_,_,_,S,_,_,hs,_,_,_,_,_,_,_,_,_,hf⟩ := h T ht g₀ hg G right b H cap dens
  have hW := SimpleGraph.Copy.induce G (↑W : Set V)
  have hS := SimpleGraph.Copy.induce (G.induce (↑W : Set V)) (↑S : Set ↥W)
  have hsub : (G.induce (↑W : Set V)).induce (↑S : Set ↥W) ⊑ G := ⟨hW.comp hS⟩
  exact .inr ((hf.packed hs.size hs.sides (hM.trans hd)
    (fun hh => hp (transfer_pair hh hsub))).lift hsub)


#print axioms wide_sample
#print axioms wide_common
#print axioms wide_packing
end
end Erdos585.Common
