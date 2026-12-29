/- Apache-2.0. Apply separation on the actual remainder left by the switches. -/
import TurnStage
import OrderSwitch
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section


open Common
variable {d C T η δ : ℝ} {g : ℕ} {U B : Finset V}
variable {I : Type} {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I}

def Supply (H : SimpleGraph V) (W : Finset V) (d T : ℝ) :=
  ∃ D B : ℝ, PairedHost (H.induce (↑W : Set V)) D B T ∧ 0 < B ∧ 4000000 ≤ D ∧
    640^2*d ≤ D^2 ∧ max (10^16) (max (160*B+1) (1/B)) ≤ T

theorem stage_left (a : HamInput H d C T g) (hd : 2^400 ≤ d) (ht : d ≤ T)
    (hg : 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ))
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hleft : Leftover H d C T η δ p U B) (hs : Supply H (univ \ (U ∪ B)) d T)
    (hcov : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T)) :
    Staged H (univ \ (U ∪ B)) p (pairRadius d T) l r σ Z := by
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hmin : ∀ i ∈ univ \ (U ∪ B), d/2 ≤ (#(H.neighborFinset i ∩ (univ \ (U ∪ B))):ℝ) := by
    intro i _
    linarith only [hd₀, (hleft.2.2.1.2.1 i).1]
  obtain ⟨D,E,host,he,hD,hcomp,hT⟩ := hs
  have hr := turns_from_host a host he hd hD ht hcomp hT hg hmin
  exact prepare (radius_ok a hd ht hg) hr p hb hleft.1.2.2.2.1 hcov

#print axioms stage_left
end
end Erdos585.Separate
