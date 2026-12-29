/- Apache-2.0. Signing property on an arbitrary subcollection of undirected edges. -/
import Lemma54

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
variable {V B : Type*} [DecidableEq V] [DecidableEq B]

def Available (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (b : V → V → B) (ε δ : ℝ) : Prop :=
  ∀ U ⊆ F, ∃ σ : Sym2 V → ℝ,
    (∀ i∈U, |σ i|=1) ∧ (∀ i, i∉U → σ i=0) ∧
    (∀ c, |∑ i∈F.filter (fun i => blockOf x y b i=c), σ i|≤1) ∧
    (∀ f, |∑ i∈F, σ i * (grad x y f i)^2|≤ ε * en F x y f) ∧
    (∀ S, |∑ i∈F, σ i * grad x y (bit S) i| ≤ δ * cut F x y S)

end Erdos585.Common
