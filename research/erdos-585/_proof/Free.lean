/- Apache-2.0. Free endpoints of two-path rotations on a specified side. -/
import SplitPath

namespace Erdos585.Posa
open Finset SimpleGraph
variable {V : Type*} [Fintype V] {H : SimpleGraph V} {x y : V}

noncomputable def free (p : H.Walk x y) (σ : V → ℝ) : Finset V := by
  classical
  exact univ.filter fun w => σ w = -σ x ∧
    ∃ a b : V, ∃ q : H.Walk x a, ∃ r : H.Walk b w, Move p q r

lemma mem_free {p : H.Walk x y} {σ : V → ℝ} {w : V} :
    w ∈ free p σ ↔ σ w = -σ x ∧
      ∃ a b : V, ∃ q : H.Walk x a, ∃ r : H.Walk b w, Move p q r := by
  classical
  simp [free]

end Erdos585.Posa
