/- Apache-2.0. Two splits suffice for k = 2. This is the deterministic step,
   conditional on the existence of two jointly suitable signings. -/
import Transfer

open Finset SimpleGraph
namespace Erdos585.Energy
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
  {G : SimpleGraph V} [DecidableRel G.Adj]
  {C D γ η θ : ℝ} {p : V → ℝ}
  {x y : Sym2 V → V} {R U : Finset (Sym2 V)} {l : ℕ}

/-- Inputs to a Hamiltonicity test. No claim of Hamiltonicity is built in. -/
def Ready (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V) (p : V → ℝ)
    (T : Finset (Sym2 V)) (C D γ : ℝ) (l : ℕ) : Prop :=
  T ⊆ G.edgeFinset ∧ (∀ i ∈ T, s(x i,y i) = i) ∧ Sides T x y p ∧
  Poincare T x y C ∧ Balance T x y univ p D γ ∧ Split.NoShort (Split.sub T) l

/-- The two children of one good half suffice. No split of its sibling is used.
    D, γ are the initial reference degree and cut error. -/
theorem joint {B : Type*} [DecidableEq B] (b : Sym2 V → B)
    (hends : ∀ i ∈ G.edgeFinset, s(x i,y i) = i)
    (hside : Sides G.edgeFinset x y p)
    (hC : 0 ≤ C) (hp : Poincare G.edgeFinset x y C)
    (hb : Balance G.edgeFinset x y univ p D γ)
    (hr : Split.Repeats G b l)
    (hR : R ⊆ G.edgeFinset) (hU : U ⊆ R)
    (eR : Spectral G.edgeFinset R x y) (eU : Spectral R U x y)
    (fR : FlowError G.edgeFinset R x y univ η) (fU : FlowError R U x y univ θ)
    (hp₁ : 0 ≤ γ+η) (hp₂ : 0 ≤ 1000/999 * (γ+η) + θ)
    (single₁ : ∀ c, Split.deg U b c ≤ 1) (single₂ : ∀ c, Split.deg (R \ U) b c ≤ 1) :
    Disjoint U (R \ U) ∧
      ∀ T ∈ ({U, R \ U} : Finset (Finset (Sym2 V))),
        Ready G x y p T ((1001/999)^2*C) (D/4)
          (1000/999 * (1000/999 * (γ+η) + θ)) l := by
  have pR := eR.transfer hR hside hC hp
  have bR := eR.balance fR hb hp₁
  have sR : Sides R x y p := fun _ hi => hside _ (hR hi)
  refine ⟨Finset.disjoint_left.mpr fun _ hi hj => (mem_sdiff.mp hj).2 hi,?_⟩
  intro T hT
  have hh : T ⊆ R ∧ Spectral R T x y ∧ FlowError R T x y univ θ ∧
      (∀ c, Split.deg T b c ≤ 1) := by
    simp only [mem_insert,mem_singleton] at hT
    rcases hT with rfl|rfl
    · exact ⟨hU,eU,fU,single₁⟩
    · exact ⟨sdiff_subset,eU.other hU,fU.other hU,single₂⟩
  obtain ⟨hs,he,hf,hb'⟩ := hh
  have hsub := hs.trans hR
  refine ⟨hsub,fun i hi => hends i (hsub hi),fun i hi => hside i (hsub hi),?_,?_,
    Split.no_short_of_blocks hsub hr hb'⟩
  · rw [sq,mul_assoc]
    exact he.transfer hs sR (by positivity) pR
  · rw [show D/4 = D/2/2 by ring]
    exact he.balance hf bR hp₂

/-- A failure to find the pair implies a non-Hamiltonian output whenever
    the two deterministic tests hold. -/
theorem at_most_one [Nontrivial V] (h : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G)
    (h₁ : Ready G x y p U C D γ l) (h₂ : Ready G x y p R C D γ l)
    (hd : Disjoint U R) (hu : (Split.sub U).IsHamiltonian) :
    ¬ (Split.sub R).IsHamiltonian :=
  fun hw => h (Split.finish_of_hamiltonian h₁.1 h₂.1 hd hu hw)

#print axioms joint
#print axioms at_most_one
end
end Erdos585.Energy
