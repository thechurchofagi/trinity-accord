/- Apache-2.0. Version indexed by the oriented edges constructed from G. -/
import Lemma54

namespace Erdos585.Bands
open Finset SimpleGraph
universe u w

abbrev Links {V : Type u} (G : SimpleGraph V) (right : V → Prop) :=
  {p : V × V // G.Adj p.1 p.2 ∧ ¬right p.1 ∧ right p.2}

section
variable {V : Type u} {G : SimpleGraph V} {right : V → Prop}
def leftEnd (i : Links G right) : V := i.val.1
def rightEnd (i : Links G right) : V := i.val.2

theorem links_exact (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) :
    (∀ v u, G.Adj v u ↔ ∃ i : Links G right, s(leftEnd i,rightEnd i) = s(v,u)) ∧
    Function.Injective (fun i : Links G right => s(leftEnd i,rightEnd i)) := by
  constructor
  · intro v u
    constructor
    · intro h
      by_cases hv : right v
      · exact ⟨⟨(u,v),h.symm,(hs v u h).mp hv,hv⟩,Sym2.eq_swap⟩
      · have hu : right u := Classical.byContradiction fun h' => hv ((hs v u h).mpr h')
        exact ⟨⟨(v,u),h,hv,hu⟩,rfl⟩
    · rintro ⟨i,hi⟩
      rcases Sym2.eq_iff.mp hi with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · exact i.property.1
      · exact i.property.1.symm
  · intro i j hij
    rcases Sym2.eq_iff.mp hij with ⟨h,g⟩|⟨h,_⟩
    · exact Subtype.ext (Prod.ext h g)
    · have hn : ¬right (leftEnd i) := i.property.2.1
      rw [h] at hn
      exact (hn j.property.2.2).elim
end

/-- No enumeration of the edges, projection, test family or size budget
is needed as an input. F can be any subset of all oriented graph edges. -/
theorem graph_lemma54 {ε : ℝ} (he : 0 < ε) :
    ∃ M : ℝ, 4 ≤ M ∧ ∀ D r : ℝ, 1 ≤ r → M*r ≤ D →
    ∀ c : ℝ, 0 ≤ c → ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V]
      [DecidableEq B] (G : SimpleGraph V) [DecidableRel G.Adj]
      (right : V → Prop) [DecidablePred right] (b : V → V → B),
    (Fintype.card V:ℝ) ≤ Real.exp T →
    (∀ v u, G.Adj v u → (right v ↔ ¬right u)) →
    (∀ v, D/4 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ 4*D) →
    (∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ r) →
    (∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ g₀ →
      ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z) →
    (∀ f : V → ℝ, ∃ a : ℝ, (∑ v, (G.degree v:ℝ)*(f v-a)^2) ≤
      c*T^2 * ∑ i : Links G right, (f (leftEnd i) - f (rightEnd i))^2) →
    ∀ F : Finset (Links G right), ∃ σ : Links G right → ℝ,
      Signing54 G leftEnd rightEnd right b F ε (D^(-(1:ℝ)/20)) (D^(-(1:ℝ)/20)) σ ∧
      Signing54 G leftEnd rightEnd right b F ε (D^(-(1:ℝ)/20)) (D^(-(1:ℝ)/20) * Real.log D) σ := by
  obtain ⟨M,hM,hm⟩ := lemma54.{u,u,w} he
  refine ⟨M,hM,?_⟩
  intro D r hr hd c hc
  obtain ⟨A,T₀,hA,hT₀,h⟩ := hm D r hr hd c hc
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V B _ _ _ G _ right _ b hv hs
  obtain ⟨he',hinj⟩ := links_exact hs
  exact h T hT g₀ hg G leftEnd rightEnd right b hv he' hinj (fun i => i.property.2)

#print axioms links_exact
#print axioms graph_lemma54
end Erdos585.Bands
