/- Apache-2.0. The switch construction and the remaining forest problem. -/
import WireUniversal
namespace Erdos585.Wiring
open Finset Link Common Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {η d T C δ : ℝ}

def Available (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  Equipped H d T η δ ∧ Universal H d T η δ ∧ ResidualGap H d C T η δ ∧
    Assembly H d C T η δ

theorem switch_supply (hδ : 0 < δ) (hδ' : δ ≤ 1/40000) :
    ∃ η D : ℝ, 0 < η ∧ η ≤ δ ∧ 2^400 ≤ D ∧
      ∀ d : ℝ, D ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 4 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj], HamInput H d C T g →
          Available H d C T η δ := by
  have hd₀ : δ ≤ 1/4 := hδ'.trans (by norm_num)
  obtain ⟨η,D,he,hle,hD,h⟩ := switches hδ hd₀
  refine ⟨η,max D (144^1000000),he,hle,hD.trans (le_max_left ..),?_⟩
  intro d hd C
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  obtain ⟨A,T₀,hA,hT,hj⟩ := h d hd₁ C
  refine ⟨A,max T₀ (max d (16*max 1 C/η)),hA,hT.trans (le_max_left ..),?_⟩
  intro T ht g hg V _ _ _ H _ a
  rw [max_le_iff,max_le_iff] at ht
  have hx := hj T ht.1 g hg H a
  have hr := residual_gap a (hD.trans hd₁) hd₂ he hle hδ' ht.2.1 ht.2.2
  exact ⟨hx,universal hx.2.2,hr,assembly a (hD.trans hd₁) hle hd₀ hx.2.1 hr⟩

/-- This predicate asks for an actual protected cover and an exterior
    linear forest. No paths connecting the fixed pairs are requested here. -/
def Attachment (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∀ F, InvertibleBand H F →
    ∃ (p : V → Prop) (_ : DecidablePred p) (U S : Finset V),
      Eligible H d T η F p U S ∧ ∀ B, Leftover H d C T η δ p U B → Forest H S B

theorem Assembly.hamilton (h : Assembly H d C T η δ) (ha : Attachment H d C T η δ) :
    H.IsHamiltonian := by
  obtain ⟨F,hF,hf⟩ := h
  obtain ⟨p,inst,U,S,he,hb⟩ := ha F hF
  obtain ⟨B,hB,hc⟩ := hf p U S he
  exact hc (hb B hB)

/-- A non-Hamiltonian graph forces a single band to work against every choice.
    It exhibits a bad remainder for every eligible base, for one fixed band. -/
def Obstruction (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∃ F, InvertibleBand H F ∧ ∀ (p : V → Prop) [DecidablePred p] (U S : Finset V),
    Eligible H d T η F p U S →
    ∃ B, Leftover H d C T η δ p U B ∧ ¬Forest H S B

theorem Assembly.obstruction (h : Assembly H d C T η δ) (hn : ¬H.IsHamiltonian) :
    Obstruction H d C T η δ := by
  obtain ⟨F,hF,hf⟩ := h
  refine ⟨F,hF,?_⟩
  intro p inst U S he
  obtain ⟨B,hB,hc⟩ := hf p U S he
  exact ⟨B,hB,fun hY => hn (hc hY)⟩

#print axioms switch_supply
#print axioms Assembly.hamilton
#print axioms Assembly.obstruction
end
end Erdos585.Wiring
