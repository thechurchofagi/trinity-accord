/- Apache-2.0. Initial step of Section 8.2: the endpoints of one forest
   have disjoint regions, even allowing an entire base-path jump. -/
import TurnHost
import TurnPair
import TurnJump
import TurnReach
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

variable {d T : ℝ} {u : ℕ} {P : V → Finset V}

def Spaced (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V)
    (p : V → Prop) [DecidablePred p] (u : ℕ) (P : V → Finset V) :=
  ∃ D ⊆ W, Forest H D (univ \ W) ∧ Outside H D (univ \ W) ∧
    (↑D : Set V).PairwiseDisjoint (region H u P) ∧ Level D p ∧
    ∃ (J : Type) (_ : Fintype J) (l r : J ↪ V), (∀ i, ¬p (l i) ∧ p (r i)) ∧
      ∀ v, v ∈ D ↔ (∃ i, l i = v) ∨ ∃ i, r i = v

set_option maxRecDepth 32000 in
theorem space (hd : 2^400 ≤ d) (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hr : Turns H W (d^u)) (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (hw : Level W p)
    (hp : ∀ i, i ∈ P i) (hs : ∀ i j, i ∈ P j ↔ j ∈ P i)
    (hbound : ∀ i, (#(P i):ℝ) ≤ (d^u)^9) :
    Spaced H W p u P := by
  obtain ⟨he,hsym,hdeg,hdis⟩ := region_estimate hd hmax hp hs hbound
  have hc : Related W (d^u) (conflict H u P) := by
    refine ⟨fun i _ => he i,fun i _ j _ => hsym i j,fun i _ => ?_⟩
    exact (Nat.cast_le.mpr (card_le_card inter_subset_left)).trans (hdeg i)
  obtain ⟨D,hD,ha,hf,ho⟩ := hr _ hc
  have hl := ends_level p hb hw hD hf
  exact ⟨D,hD,hf,ho,fun i hi j hj hn => hdis i j (ha i hi j hj hn),
    hl,pair_sides p hl⟩

variable {I : Type} {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I}

def Staged (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V)
    (p : V → Prop) [DecidablePred p] (u : ℕ) (l r : I ↪ V) (σ : Equiv.Perm I) (Z : Finset I) :=
  ∃ m : ↥Z → ℕ, ∃ q : ∀ i : ↥Z, H.Walk (r (σ i)) (l (slot σ i (m i))),
    (∀ i, (q i).IsPath ∧ (q i).support = runList l r σ i (m i)) ∧
    Spaced H W p u (Jumps q)

theorem prepare (ha : RadiusOK H d T) (hr : Turns H W (d^pairRadius d T))
    (p : V → Prop) [DecidablePred p]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (hw : Level W p)
    (hcov : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T)) :
    Staged H W p (pairRadius d T) l r σ Z := by
  obtain ⟨hd,ht,_,hk,_,_,hmax⟩ := ha
  obtain ⟨m,q,hq,hp,hs,hsize⟩ := jump_cover hcov ((one_le_pow₀ (one_le_two.trans ht)).trans hk)
  exact ⟨m,q,hq,space hd hmax hr p hb hw hp hs hsize⟩

#print axioms space
#print axioms prepare
end
end Erdos585.Separate
