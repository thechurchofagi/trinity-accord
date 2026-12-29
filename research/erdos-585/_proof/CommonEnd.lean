/- Apache-2.0. Complete common-set construction and bisection for the
strong-gap case. No sample, balance test or signing is assumed. -/
import StrongCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}


variable {T d : ℝ} {a : ℕ}

def Completed (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ x y F, Near G x y right b F (2^a) (d*2^a) ((32*10)*T^2) ∧
    (∀ f, (1/32:ℝ)*en G.edgeFinset x y f ≤ en F x y f) ∧
    ∃ Z, LocalChoice F x y right Z (d*2^a) ∧
      Finish G right x y F Z d (stretch a (2*(32*10))*T^2) a g₀

theorem Rounds.complete (h : Rounds G right b d 10 T a g₀)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hg : Gap G right 10) (ht : 1 ≤ T) (hd : (2:ℝ)^3000 ≤ d) :
    Completed G right b d T a g₀ := by
  obtain ⟨x,y,F,H,he,hq,⟨Z,hZ⟩,hr⟩ := h
  have hp := (gap_links_iff G right hs x y he).mpr hg
  have hp' : Poincare F x y 320 := by
    intro f
    obtain ⟨a,ha⟩ := hp f
    have hv : vol F x y (fun v => f v - a) ≤ vol G.edgeFinset x y (fun v => f v - a) :=
      sum_le_sum_of_subset_of_nonneg H.sub (fun _ _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _))
    exact ⟨a,(hv.trans ha).trans (by linarith only [hq f])⟩
  have hc : (320:ℝ) ≤ 32*10*T^2 := by linarith only [one_le_pow₀ ht (n:=2)]
  exact ⟨x,y,F,H,hq,Z,hZ,hr Z hZ (.inr
    (H.prepare_small hc hp' (degree_min hd a).1 hZ))⟩

def CommonSet (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d T : ℝ) (a g₀ : ℕ) :=
  ∃ S : Finset V, S.Nonempty ∧ Rows G S (d*2^a*16) ∧
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    let j := fun v u : ↥S => b v.val u.val
    Sample J (d*2^a*16) ∧ Gap J p 10 ∧ Completed J p j d T a g₀

theorem Stage.complete (h : Stage G right b d 10 T a g₀) (ht : 1 ≤ T)
    (hd : (2:ℝ)^3000 ≤ d)
    {S : Finset V} (hS : S.Nonempty) (hr : Rows G S (d*2^a*16))
    (hg : Gap (G.induce (↑S : Set V)) (fun v => right v.val) 10) :
    CommonSet G right b d T a g₀ := by
  obtain ⟨H,hw,hf⟩ := h.2 S hS hr
  refine ⟨S,hS,hr,hw,hg, Rounds.complete (hf ?_) H.sides hg ht hd⟩
  intro f
  obtain ⟨z,hz⟩ := hg f
  have hh : (10:ℝ) ≤ 10*T^2 := by linarith only [one_le_pow₀ ht (n:=2)]
  exact ⟨z,hz.trans (mul_le_mul_of_nonneg_right hh (sum_nonneg fun _ _ => sq_nonneg _))⟩

theorem strong_core :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, 
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    (∀ v, (d*2^a*16)/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ d*2^a*16) →
    Gap G right (7/6) → CommonSet G right b d T a g₀ := by
  obtain ⟨M,hM,hm⟩ := common_stage.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a
  obtain ⟨A,S,hA,hS,ha⟩ := hm d hd a 10 (by norm_num)
  refine ⟨A,S,hA,hS,?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H hdeg hgap
  have hs := ha T ht g₀ hg G right b H hdeg
  obtain ⟨W,hw,hr⟩ := hs.1
  exact hs.complete (hS.trans ht) (hM.trans hd) hw hr
    (sampled_gap hgap H.sides (degree_min (hM.trans hd) a).2 hdeg hr)

#print axioms Rounds.complete
#print axioms Stage.complete
#print axioms strong_core
end
end Erdos585.Common
