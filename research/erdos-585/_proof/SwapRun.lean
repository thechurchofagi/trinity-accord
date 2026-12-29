/- Apache-2.0. Section 8.2. A run of the permutation cover loses at
   most one matching edge. Each remaining piece retains a cut end. -/
import TurnStage
namespace Erdos585.Weave
open SimpleGraph Finset Switching Wiring Router
variable {V I : Type} {H : SimpleGraph V} {l r : I ↪ V}
    {σ : Equiv.Perm I} {Z A : Finset I} {m : ↥Z → ℕ}

theorem run_color (hsep : ∀ i j, l i ≠ r j) (hm : CutRuns σ Z m) :
    ∃ color : I → ↥Z, ∀ i (z : ↥Z),
      (l i ∈ runList l r σ z (m z) ↔ color i = z) ∧
      (r i ∈ runList l r σ z (m z) ↔ color i = z) := by
  choose color hl hr using hm.all_pairs l r
  refine ⟨color,fun i z => ?_⟩
  have unique (v : V) (hv : v ∈ runList l r σ (color i) (m (color i))) :
      v ∈ runList l r σ z (m z) ↔ color i = z :=
    ⟨fun hz => Classical.byContradiction fun hn => hm.disjoint hsep hn hv hz,fun e => e ▸ hv⟩
  exact ⟨unique _ (hl i),unique _ (hr i)⟩

#print axioms run_color
end Erdos585.Weave
