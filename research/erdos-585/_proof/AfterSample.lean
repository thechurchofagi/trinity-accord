/- Apache-2.0. Select a single sample with the required gap on the extracted core. -/
import DegreeSample
import Alternatives

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {a g₀ : ℕ} {d T : ℝ}

def After (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    let j := fun v u : ↥S => b v.val u.val
    Context J p j (2^a) g₀ T ∧ Sample J (d*2^a*16) ∧
    Gap J p (1080000*T^2) ∧ Rounds J p j d 1080000 T a g₀

theorem after_sample :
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
      Gap J p (5000*T^2) ∧ After J p j d T a g₀ := by
  obtain ⟨M,hM,hm⟩ := selection.{u,w}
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
  obtain ⟨A,S,hA,hS,ha⟩ := hm d hd a 1080000 (by norm_num)
  obtain ⟨E,L,_,_,he⟩ := degree_sample.{u,w} (d*2^a*16) (2^a)
    (degree_min (hM.trans hd) a).2 (one_le_pow₀ (by norm_num)) hbase 5000 (by norm_num)
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H n hn hreg
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  obtain ⟨W,hw,hk,hdeg,hgap,hstage⟩ := ha T hs g₀ hA' G right b H n hn hreg
  let _ : Nonempty ↥W := hw.to_subtype
  refine ⟨W,hw,hk,hdeg,hgap,?_⟩
  rw [hn] at hdeg
  obtain ⟨_,_,U,_,_,hu,hgU⟩ := he T hl g₀ hE' _ _ _ hk hdeg hgap
  rw [show (216:ℝ)*5000 = 1080000 by norm_num] at hgU
  obtain ⟨hc,hm',hr⟩ := hstage.2 U hu.nonempty hu.rows
  exact ⟨U,hu.nonempty,hu.rows,hc,hm',hgU,hr hgU⟩

theorem After.alternatives (h : After G right b d T a g₀)
    (ha : 1 < (2:ℕ)^a) (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) :
    ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
      let J := G.induce (↑S : Set V)
      let p := fun v : ↥S => right v.val
      let j := fun v u : ↥S => b v.val u.val
      Gap J p (1080000*T^2) ∧ (Blocked J p j d 1080000 T a ∨
        Stuck J p (stretch a (2*(32*1080000))*T^2) d g₀) := by
  obtain ⟨S,hS,hrow,_,_,hg,u,v,E,H,_,he,hz,hf⟩ := h
  refine ⟨S,hS,hrow,?_⟩
  intro J p j
  refine ⟨hg,?_⟩
  have hn' : ¬HasTwoEdgeDisjointCyclesSameVertexSet J :=
    fun hh => hn (transfer_pair hh ⟨SimpleGraph.Copy.induce G (↑S : Set V)⟩)
  by_cases hs : Stuck J p (stretch a (2*(32*1080000))*T^2) d g₀
  · exact .inr hs
  · left
    refine ⟨u,v,E,H,he,hz,?_⟩
    intro Z hZ
    exact ⟨fun ht => hs ((hf Z hZ (.inl ht)).stuck ha hn'),
      fun ht => hs ((hf Z hZ (.inr ht)).stuck ha hn')⟩

#print axioms after_sample
#print axioms After.alternatives
end
end Erdos585.Common
