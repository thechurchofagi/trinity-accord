/- Apache-2.0. General common vertex set and all bisections.
   No a priori gap, option for deletion, sign or oracle is assumed. -/
import Balancing
import AfterSample

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {a g₀ : ℕ} {d T : ℝ}

def Full (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    let j := fun v u : ↥S => b v.val u.val
    Context J p j (2^a) g₀ T ∧ Sample J (d*2^a*16) ∧ Gap J p (1080000*T^2) ∧
    ∃ x y F Z, Near J x y p j F (2^a) (d*2^a) ((32*1080000)*T^2) ∧
      (∀ f, (1/32:ℝ)*en J.edgeFinset x y f ≤ en F x y f) ∧
      LocalChoice F x y p Z (d*2^a) ∧
      Finish J p x y F Z d (stretch a (2*(32*1080000))*T^2) a g₀

theorem Full.stuck (h : Full G right b d T a g₀)
    (ha : 1 < (2:ℕ)^a) (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) :
    ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
      Stuck (G.induce (↑S : Set V)) (fun v => right v.val)
        (stretch a (2*(32*1080000))*T^2) d g₀ := by
  obtain ⟨S,hs,hr,_,_,_,_,_,_,_,_,_,_,hf⟩ := h
  exact ⟨S,hs,hr,hf.stuck ha (fun hh => hn
    (transfer_pair hh ⟨SimpleGraph.Copy.induce G (↑S : Set V)⟩))⟩

theorem regular_common :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ,
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    ∀ n : ℕ, (n:ℝ) = d*2^a*16 → G.IsRegularOfDegree n →
    ∃ W : Finset V, W.Nonempty ∧
      let J := G.induce (↑W : Set V)
      let p := fun v : ↥W => right v.val
      let j := fun v u : ↥W => b v.val u.val
      Context J p j (2^a) g₀ T ∧
      (∀ v, (n:ℝ)/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ n) ∧
      Gap J p (5000*T^2) ∧ Full J p j d T a g₀ := by
  obtain ⟨M,hM,hm⟩ := after_sample.{u,w}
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
    hdegmin (one_le_pow₀ (by norm_num)) hbase (32*1080000) (by norm_num)
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H n hn hreg
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  obtain ⟨W,hw,hk,hdeg,hgap,hstage⟩ := ha T hs g₀ hA' G right b H n hn hreg
  obtain ⟨R,hr,hrow,hc,hsm,hgp,x,y,F,K,_,hen,_,hsplit⟩ := hstage
  let _ : Nonempty ↥R := hr.to_subtype
  obtain ⟨Z,hz,_,_,hready⟩ := he T hl g₀ hE' _ _ _ hc x y F K
  exact ⟨W,hw,hk,hdeg,hgap,R,hr,hrow,hc,hsm,hgp,x,y,F,Z,K,hen,hz,
    hsplit Z hz (.inr hready)⟩

#print axioms regular_common
#print axioms Full.stuck
end
end Erdos585.Common
