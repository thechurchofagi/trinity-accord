/- Apache-2.0. Bounded relative frequencies of all prescribed subsets. -/
import Bernoulli

open Finset
namespace Erdos585.Dense

def Diffuse {V I : Type*} [DecidableEq V] (J : Finset I) (F : I → Finset V) (r : ℕ) : Prop :=
  ∀ B : Finset V, (J.filter (fun i => B ⊆ F i)).card * r^B.card ≤ J.card

end Erdos585.Dense
