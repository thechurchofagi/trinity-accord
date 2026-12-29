/- Apache-2.0. Detection bound for random subsets of a finite ground set. -/
import Miss

open Finset
namespace Erdos585.Dense

def Detection : Prop :=
  ∀ {V I : Type} [DecidableEq V] [DecidableEq I]
    (U : Finset V) (J : Finset I) (F : I → Finset V) (d t : ℕ) (s : ℝ),
    J.Nonempty → 2 ≤ d → (t:ℝ)/d ≤ s → s ≤ 1 →
    Diffuse J F ((4*d^2)^2) → (∀ i ∈ J, F i ⊆ U ∧ (F i).card < 2^t) →
    (∑ X ∈ U.powerset, law U s X * miss J F X) ≤ (t:ℝ)/d

end Erdos585.Dense
