/- Apache-2.0. Greedy booster insertion has a vertex-sized budget. -/
import Opposite
namespace Erdos585.Posa
open Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V] [Nonempty V]
  {R U : Finset (Sym2 V)}

def Stuck (E U : Finset (Sym2 V)) : Prop :=
  ¬ (Split.sub E).IsHamiltonian ∧
    ∀ i j, Boost (Split.sub E) i j → ¬ (Split.sub U).Adj i j

theorem saturate (hu : R ⊆ U) :
    ∃ E ⊆ U, R ⊆ E ∧ E.card ≤ R.card + Fintype.card V ∧
      ((Split.sub E).IsHamiltonian ∨ Stuck E U) := by
  classical
  let Q := fun E : Finset (Sym2 V) =>
    R ⊆ E ∧ E.card ≤ R.card + Fintype.card V ∧
    ((Split.sub E).IsHamiltonian ∨ ∃ a b : V, ∃ p : (Split.sub E).Walk a b,
        p.IsPath ∧ E.card ≤ R.card + p.length)
  let F := U.powerset.filter Q
  have hF : F.Nonempty := by
    obtain ⟨z⟩ := ‹Nonempty V›
    exact ⟨R,mem_filter.mpr ⟨mem_powerset.mpr hu,Subset.rfl,Nat.le_add_right _ _,
      .inr ⟨z,z,.nil,Walk.IsPath.nil,Nat.le_add_right _ _⟩⟩⟩
  obtain ⟨E,he,hm⟩ := exists_max_image F Finset.card hF
  obtain ⟨hU,hR,hsize,hh⟩ := mem_filter.mp he
  refine ⟨E,mem_powerset.mp hU,hR,hsize,?_⟩
  by_cases ham : (Split.sub E).IsHamiltonian
  · exact .inl ham
  refine .inr ⟨ham,?_⟩
  intro i j hij ha
  obtain ⟨a,b,p,hp,hl⟩ := hh.resolve_left ham
  have hlen := hp.length_lt
  let D := insert s(i,j) E
  have hd : D.card = E.card + 1 :=
    card_insert_of_notMem fun h => hij.1 ⟨h,ha.2⟩
  have hd' : D ⊆ U := insert_subset ha.1 (mem_powerset.mp hU)
  have he' : E ⊆ D := subset_insert _ _
  have hm' : Split.sub E ≤ Split.sub D := fun _ _ h => ⟨he' h.1,h.2⟩
  have hD : D ∈ F := by
    refine mem_filter.mpr ⟨mem_powerset.mpr hd',hR.trans he',by omega,?_⟩
    rcases hij.2 _ hm' ⟨mem_insert_self _ _,ha.2⟩ with h|⟨u,v,q,hq,ht⟩
    · exact .inl h
    · have := ht _ _ p hp
      exact .inr ⟨u,v,q,hq,by omega⟩
  have := hm D hD
  omega

#print axioms saturate
end Erdos585.Posa
