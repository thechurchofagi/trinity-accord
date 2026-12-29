/- Apache-2.0. Disjoint Hamiltonian search with two small edge budgets. -/
import Saturate
import FourClasses
namespace Erdos585.Dense
open Finset SimpleGraph Common Energy Router Posa
variable {V : Type} [Fintype V] [DecidableEq V] [Nonempty V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {g : ℕ} {C d : ℝ} {p : V → Prop} [DecidablePred p]
    {x y : Sym2 V → V} {R S : Ed V}

def Exhausted (R U : Ed V) (σ : V → ℝ) (g : ℕ) : Prop :=
  ∃ E ⊆ U, R ⊆ E ∧ E.card ≤ R.card + Fintype.card V ∧
    Stuck E U ∧ Opposite (Split.sub E) σ g

def Duel (R S J : Ed V) (σ : V → ℝ) (g : ℕ) : Prop :=
  Exhausted R (J \ S) σ g ∨
    ∃ E ⊆ J \ S, R ⊆ E ∧ E.card ≤ R.card + Fintype.card V ∧
      (Split.sub E).IsHamiltonian ∧ Exhausted S (J \ E) σ g

theorem duel_or_hamilton
    (hr : Ready G x y (side p) R C d (tau d) g)
    (hs : Ready G x y (side p) S C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (p i ↔ ¬p j))
    (hdis : Disjoint R S) :
    Duel R S G.edgeFinset (side p) g ∨
    ∃ E ⊆ G.edgeFinset, ∃ F ⊆ G.edgeFinset, Disjoint E F ∧
      (Split.sub E).IsHamiltonian ∧ (Split.sub F).IsHamiltonian ∧
      R ⊆ E ∧ S ⊆ F ∧ E.card ≤ R.card + Fintype.card V ∧ F.card ≤ S.card + Fintype.card V := by
  have hr' : R ⊆ G.edgeFinset \ S :=
    fun _ h => mem_sdiff.mpr ⟨hr.1 h,disjoint_left.mp hdis h⟩
  obtain ⟨E,he,hre,hce,hE⟩ := saturate hr'
  have heg := he.trans sdiff_subset
  rcases hE with h|h
  · have hs' : S ⊆ G.edgeFinset \ E := by
      intro i hi
      exact mem_sdiff.mpr ⟨hs.1 hi,fun h' => (mem_sdiff.mp (he h')).2 hi⟩
    obtain ⟨F,hf,hsf,hcf,hF⟩ := saturate hs'
    have hfg := hf.trans sdiff_subset
    rcases hF with h'|h'
    · exact .inr ⟨E,heg,F,hfg,disjoint_right.mpr (fun _ hi => (mem_sdiff.mp (hf hi)).2),
        h,h',hre,hsf,hce,hcf⟩
    · exact .inl (.inr ⟨E,he,hre,hce,h,F,hf,hsf,hcf,h',boosters hs hd hb
        (fun _ _ ha => ⟨hsf ha.1,ha.2⟩) (Split.sub_le hfg) h'.1⟩)
  · exact .inl (.inl ⟨E,he,hre,hce,h,boosters hr hd hb
      (fun _ _ ha => ⟨hre ha.1,ha.2⟩) (Split.sub_le heg) h.1⟩)

#print axioms duel_or_hamilton
end Erdos585.Dense
