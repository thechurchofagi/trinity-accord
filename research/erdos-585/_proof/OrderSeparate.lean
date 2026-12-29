/- Apache-2.0. Conditional extremal implication. Construction and its
   eventual supply are open inputs, not conclusions of this file. -/
import TurnDerive
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585.Separate
open Erdos585.Dense Common Switching Link Wiring
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T η δ : ℝ} {g : ℕ}

/-- Outstanding tasks: reserve the base, control the cut imbalance on the
    remainder, and implement the alternating connections after separation. -/
def Construction (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∀ F, InvertibleBand H F →
    ∃ (p : V → Prop) (_ : DecidablePred p) (U : Finset V)
      (I : Type) (_ : Fintype I) (_ : Nonempty I) (l r : I ↪ V)
      (σ : Equiv.Perm I) (Z : Finset I),
      (∀ i j, H.Adj i j → (p i ↔ ¬p j)) ∧ (∀ i, ¬p (l i)) ∧ (∀ i, p (r i)) ∧
      (∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) ∧
      (∀ v, load (Bands.W H v) U ≤ η/2) ∧
      (∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) ∧
      WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T) ∧
      ∀ B, Leftover H d C T η δ p U B →
        CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d ∧
        (Staged H (univ \ (U ∪ B)) p (pairRadius d T) l r σ Z →
          Forest H (ExpCut.ends l (σ.toEmbedding.trans r) Z) B)

theorem attach_of_construction (a : HamInput H d C T g) (hs : Scales d C T g)
    (h : Construction H d C T η δ) : Attachment H d C T η δ := by
  intro F hF
  obtain ⟨p,_,U,I,_,_,l,r,σ,Z,hb,hl,hr,hu,hL,hz,hcov,hbld⟩ := h F hF
  refine ⟨p,inferInstance,U,_,eligible_of_cover hcov p hb hl hr hu hL hz,?_⟩
  intro B hB
  obtain ⟨hc,hf⟩ := hbld B hB
  exact hf (stage_of_cut a hs p hb hB hc hcov)

def BuildAt (k : ℕ) (η δ : ℝ) : Prop :=
  ∃ A : ℝ, ∀ᶠ T : ℝ in atTop, ∀ g : ℕ, A*Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
      (G : SimpleGraph V) [DecidableRel G.Adj],
      HamInput G (9*k) gapCost T g → WalkGap G (gapCost⁻¹/T^2) → Covered G (9*k) T →
      Validated G (9*k) gapCost T η δ → Construction G (9*k) gapCost T η δ

theorem order_of_construction (hδ : 0 < δ) (hδ' : δ ≤ 1/40000)
    (build : ∀ η : ℝ, 0 < η → η ≤ δ → ∃ᶠ k : ℕ in atTop, BuildAt k η δ) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  apply order_of_attachment hδ hδ'
  intro η he hle
  obtain ⟨M,hM⟩ := scales_large
  obtain ⟨N,hN⟩ := exists_nat_gt M
  apply ((build η he hle).and_eventually (eventually_ge_atTop N)).mono
  rintro k ⟨⟨A,hA⟩,hk⟩
  have hd : M ≤ 9*(k:ℝ) := by
    have hn : (N:ℝ) ≤ k := by exact_mod_cast hk
    linarith only [hn,hN,Nat.cast_nonneg (α:=ℝ) k]
  obtain ⟨L,T₀,_,ht,hs⟩ := hM _ hd gapCost
  refine ⟨max A L,?_⟩
  filter_upwards [hA,eventually_ge_atTop T₀] with T hb hT
  intro g hg V _ _ _ G _ a hw hc hv
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (ht.trans hT)),max_le_iff] at hg
  exact attach_of_construction a (hs T hT g hg.2) (hb g hg.1 G a hw hc hv)

#print axioms attach_of_construction
#print axioms order_of_construction
end
end Erdos585.Separate
