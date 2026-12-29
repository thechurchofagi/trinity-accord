/- Apache-2.0. The remaining analytic obligations concern a single
   protected vertex sample and the cuts after removing routed vertices. -/
import LoomPrice
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]
open Link
variable {d₀ A : ℝ}

def Sampled (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ d₀ A : ℝ) :=
  ∀ F, InvertibleBand H F →
    ∃ (p : V → Prop) (_ : DecidablePred p) (U : Finset V),
      (∀ i j, H.Adj i j → (p i ↔ ¬p j)) ∧ U.Nonempty ∧
      (∀ v ∉ U, ∃ z ∈ U, H.Adj v z) ∧
      (∀ v, load (Bands.W H v) U ≤ η/2) ∧
      (∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) ∧
      Gap (H.induce (↑U : Set V)) (fun i => p i.val) (A*T^2) ∧
      CutOK (H.induce (↑U : Set V)) d₀ ∧
      ∀ B, Leftover H d C T η δ p U B →
        CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d

def Reserved (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∀ F, InvertibleBand H F →
    ∃ (p : V → Prop) (_ : DecidablePred p) (U : Finset V)
      (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I) (l r : I ↪ V)
      (σ : Equiv.Perm I) (Z : Finset I),
      (∀ i j, H.Adj i j → (p i ↔ ¬p j)) ∧ (∀ i, ¬p (l i)) ∧ (∀ i, p (r i)) ∧
      (∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) ∧
      (∀ v, load (Bands.W H v) U ≤ η/2) ∧
      (∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f)) ∧
      WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T) ∧
      Reserve H U p l r σ Z d T ∧ (∀ v ∉ U, ∃ z ∈ U, H.Adj v z) ∧
      ∀ B, Leftover H d C T η δ p U B →
        CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d

theorem construction (a : HamInput H d C T g) (ht : Scales d C T g)
    (h : Reserved H d C T η δ) : Construction H d C T η δ := by
  intro F hF
  obtain ⟨p,_,U,I,_,_,_,l,r,σ,Z,hb,hl,hr,hu,hL,hz,hcov,hj,hreach,hcut⟩ := h F hF
  refine ⟨p,inferInstance,U,I,inferInstance,inferInstance,l,r,σ,Z,hb,hl,hr,hu,hL,hz,hcov,?_⟩
  intro B hB
  exact ⟨hcut B hB,fun _ => weave_left a ht hb hl hr hu hcov hj hreach hB (hcut B hB)⟩

theorem hamilton_of_reserve (a : HamInput H d C T g) (ht : Scales d C T g)
    (hv : Validated H d C T η δ) (h : Reserved H d C T η δ) : H.IsHamiltonian :=
  hv.1.2.2.2.hamilton (attach_of_construction a ht (construction a ht h))

#print axioms construction
#print axioms hamilton_of_reserve

end
end Erdos585.Weave
