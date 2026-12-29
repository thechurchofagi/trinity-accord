/- Apache-2.0. On a subset of the ambient graph, the paired host
   supplies its own initial cover; balls are always taken in H. -/
import TurnGeneral
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

open Common
variable {d C T B D : ℝ} {g : ℕ}

theorem turns_from_host (a : HamInput H d C T g)
    (host : PairedHost (H.induce (↑W : Set V)) D B T) (hb : 0 < B)
    (hd : 2^400 ≤ d) (hD : 4000000 ≤ D) (hdT : d ≤ T)
    (hcomp : 640^2*d ≤ D^2)
    (hT : max (10^16) (max (160*B+1) (1/B)) ≤ T)
    (hg : 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ))
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ)) :
    Turns H W (d^pairRadius d T) := by
  obtain ⟨I,_,_,_,l,r,J,_,p,_,w,hle,hl,hr,hm,hx,hbip,hgap,hw,hs⟩ := host
  let e : ↥W ↪ V := ⟨Subtype.val,Subtype.val_injective⟩
  have hp := lemma62 (Link.enlarge_cost a) (zero_lt_one.trans_le (le_max_left ..))
    e (fun i j h => hle h) hl hr hm hx hbip hgap hw hs hd hD hdT hcomp hb hT hg
  obtain ⟨σ,Z,_,hcov⟩ := hp.2
  refine turns_of_ball (radius_ok a hd hdT hg) hmin hcov ?_ ?_
  · intro i j hij
    exact ((hl _).mp ⟨i,e.injective hij⟩) ((hr _).mp ⟨j,rfl⟩)
  intro v
  constructor
  · intro h
    let z : ↥W := ⟨v,h⟩
    by_cases h' : p z
    · obtain ⟨i,hi⟩ := (hr z).mpr h'
      exact .inr ⟨i,congrArg e hi⟩
    · obtain ⟨i,hi⟩ := (hl z).mpr h'
      exact .inl ⟨i,congrArg e hi⟩
  · rintro (⟨i,rfl⟩|⟨i,rfl⟩)
    · exact (l i).property
    · exact (r i).property

#print axioms turns_from_host
end
end Erdos585.Separate
