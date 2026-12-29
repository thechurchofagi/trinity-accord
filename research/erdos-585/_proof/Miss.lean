/- Apache-2.0. Indicator of missing all members of an indexed family. -/
import LawUnion
import Diffuse
namespace Erdos585.Dense
open Finset
noncomputable def miss {V I : Type*} [DecidableEq V]
    (J : Finset I) (F : I → Finset V) (X : Finset V) : ℝ := by
  classical
  exact if ∃ i ∈ J, F i ⊆ X then 0 else 1
end Erdos585.Dense
