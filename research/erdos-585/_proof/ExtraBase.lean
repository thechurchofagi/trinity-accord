/- Apache-2.0. A common repair neighborhood for all row constraints,
   including rows indexed by vertices discarded at earlier stages. -/
import SampleInitial

namespace Erdos585.Extra
open Common Energy Finset
noncomputable section
variable {V R : Type*} [Fintype V] [DecidableEq V] [Fintype R] [DecidableEq R]

def badRows (N : R → Finset V) (q : V → ℝ) (X : Finset V) (δ : ℝ) :=
  univ.filter fun v => δ/4 * ((N v).card:ℝ) <
    |∑ i ∈ N v, (bit X i * q i - 1)|

def zone (N : R → Finset V) (bad : Finset R) : ℕ → Finset V
  | 0 => bad.biUnion N
  | k + 1 =>
    let A := zone N bad k
    A ∪ (univ.filter (fun v => ∃ i ∈ N v, i ∈ A)).biUnion N

def patch (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ) (N : R → Finset V)
    (X : Finset V) :=
  let δ := D^(-(1:ℝ)/16)
  zone N (badRows N (invRate G D) X δ) ⌈16/δ⌉₊

def coGraph (G : SimpleGraph V) (N : R → Finset V) : SimpleGraph V where
  Adj i j := G.Adj i j ∨ (i ≠ j ∧ ∃ r, i ∈ N r ∧ j ∈ N r)
  symm := by
    constructor
    intro i j h
    rcases h with h | ⟨hne,r,hi,hj⟩
    · exact .inl h.symm
    · exact .inr ⟨hne.symm,r,hj,hi⟩
  loopless := by
    constructor
    intro v h
    exact h.elim (fun h => h.ne rfl) (fun h => h.1 rfl)

instance (G : SimpleGraph V) [DecidableRel G.Adj] (N : R → Finset V) :
    DecidableRel (coGraph G N).Adj := fun i j =>
  inferInstanceAs (Decidable (G.Adj i j ∨ (i ≠ j ∧ ∃ r, i ∈ N r ∧ j ∈ N r)))
end
end Erdos585.Extra
