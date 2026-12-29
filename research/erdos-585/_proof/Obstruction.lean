/- Apache-2.0. Denote by 'good' the stated Poincaré estimate, not Hamiltonicity. -/
import Alternative
open Finset SimpleGraph
namespace Erdos585.Energy
noncomputable section
private lemma two_or_three (P Q : Fin 4 → Prop) (h : ∀ i, P i ∨ Q i) :
    (∃ i j, i ≠ j ∧ P i ∧ P j) ∨
    (∃ i j k, i ≠ j ∧ i ≠ k ∧ j ≠ k ∧ Q i ∧ Q j ∧ Q k) := by
  by_cases H : ∃ i j, i ≠ j ∧ P i ∧ P j
  · exact .inl H
  right
  have other (i : Fin 4) (hi : P i) (j : Fin 4) (hn : i ≠ j) : Q j :=
    (h j).resolve_left (fun hj => H ⟨i,j,hn,hi,hj⟩)
  rcases h 0 with h₀|h₀
  · exact ⟨1,2,3,by decide,by decide,by decide,other 0 h₀ 1 (by decide),
      other 0 h₀ 2 (by decide),other 0 h₀ 3 (by decide)⟩
  rcases h 1 with h₁|h₁
  · exact ⟨0,2,3,by decide,by decide,by decide,h₀,
      other 1 h₁ 2 (by decide),other 1 h₁ 3 (by decide)⟩
  rcases h 2 with h₂|h₂
  · exact ⟨0,1,3,by decide,by decide,by decide,h₀,h₁,other 2 h₂ 3 (by decide)⟩
  exact ⟨0,1,2,by decide,by decide,by decide,h₀,h₁,h₂⟩

variable {X Y : Type*} [DecidableEq X] [DecidableEq Y] [Fintype X] [Fintype Y]
  {G : SimpleGraph (X ⊕ Y)} [DecidableRel G.Adj]
  {x : Sym2 (X ⊕ Y) → X} {y : Sym2 (X ⊕ Y) → Y}
  {m l : ℕ} {a : ℝ} {B : Type*} [DecidableEq B] {b : Sym2 (X ⊕ Y) → B}

/-- An actual decomposition, followed by a disjunction. The three certificates
    may use different vertex sets. The underlying edge classes are disjoint. -/
theorem two_gaps_or_three_squares
    (hc : Actual G.edgeFinset x y)
    (href : ∀ e t, b e = b t → y e = y t)
    (reg : Split.Balanced G.edgeFinset x y b (4*m) 3)
    (hr : Split.Repeats G b l) (hl : 4 ≤ l) (ha : 0 < a) (had : 1 ≤ (m:ℝ)-a) :
    ∃ T : Fin 4 → Finset (Sym2 (X ⊕ Y)),
      Split.Partition4 G.edgeFinset (T 0) (T 1) (T 2) (T 3) ∧
      (∀ i j, i ≠ j → Disjoint (T i) (T j)) ∧
      (∀ i, Split.Balanced (T i) x y b m 1 ∧ Split.NoShort (Split.sub (T i)) l) ∧
      ((∃ i j, i ≠ j ∧ Poincare (T i) (leftEnd x Y) (rightEnd X y) (8*(m:ℝ)^2/a^2) ∧
                       Poincare (T j) (leftEnd x Y) (rightEnd X y) (8*(m:ℝ)^2/a^2)) ∨
       (∃ i j k, i ≠ j ∧ i ≠ k ∧ j ≠ k ∧ BadSquare (T i) x y m a ∧
                       BadSquare (T j) x y m a ∧ BadSquare (T k) x y m a)) := by
  obtain ⟨U,R,W,Z,hp,hh⟩ := four_way_gap_or_square hc href reg hr hl ha had
  let T : Fin 4 → Finset (Sym2 (X ⊕ Y)) := fun i =>
    if i = 0 then U else if i = 1 then R else if i = 2 then W else Z
  have hm : ∀ i, T i ∈ ({U,R,W,Z} : Finset (Finset (Sym2 (X ⊕ Y)))) := by
    intro i
    unfold T
    split_ifs <;> simp
  refine ⟨T,hp,?_,fun i => ⟨(hh _ (hm i)).1,(hh _ (hm i)).2.1⟩,?_⟩
  · have h₁ := hp.2.1
    have h₂ := hp.2.2.1
    have h₃ := hp.2.2.2
    rw [disjoint_union_left,disjoint_union_right,disjoint_union_right] at h₃
    obtain ⟨⟨h₄,h₅⟩,h₆,h₇⟩ := h₃
    intro i j hij
    have hi : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
    have hj : j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by omega
    rcases hi with rfl|rfl|rfl|rfl <;> rcases hj with rfl|rfl|rfl|rfl <;>
      first | exact (hij rfl).elim | assumption | apply Disjoint.symm; assumption
  · exact two_or_three (fun i => Poincare (T i) (leftEnd x Y) (rightEnd X y) (8*(m:ℝ)^2/a^2))
      (fun i => BadSquare (T i) x y m a) (fun i => (hh _ (hm i)).2.2)

#print axioms two_gaps_or_three_squares
end
end Erdos585.Energy
