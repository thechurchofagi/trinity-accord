/- Apache-2.0. An alternative, conditional test for the exact regular route.
   A factor losing the indicated gap must have a large dense square. -/
import Codegree
open Finset SimpleGraph
namespace Erdos585.Energy
noncomputable section
variable {X Y : Type*} [DecidableEq X] [DecidableEq Y]

omit [DecidableEq X] [DecidableEq Y] in
lemma rectangle_cycle {H : SimpleGraph (X ⊕ Y)}
    {u w : X} {v z : Y} (huw : u ≠ w) (hvz : v ≠ z)
    (huv : H.Adj (.inl u) (.inr v)) (hwv : H.Adj (.inl w) (.inr v))
    (huz : H.Adj (.inl u) (.inr z)) (hwz : H.Adj (.inl w) (.inr z)) :
    ¬ Split.NoShort H 4 := by
  let p : H.Walk (.inl u) (.inl u) := .cons huv (.cons hwv.symm (.cons hwz (.cons huz.symm .nil)))
  have hp : p.IsCycle := by
    simp [Walk.isCycle_def,Walk.isTrail_def,p,huw,huw.symm,hvz]
  intro h
  have hh := h _ p hp
  simp [p] at hh

variable {F : Finset (Sym2 (X ⊕ Y))} {x : Sym2 (X ⊕ Y) → X} {y : Sym2 (X ⊕ Y) → Y}

def Actual (F : Finset (Sym2 (X ⊕ Y))) (x : Sym2 (X ⊕ Y) → X) (y : Sym2 (X ⊕ Y) → Y) : Prop :=
  ∀ e ∈ F, s((Sum.inl (x e) : X ⊕ Y), Sum.inr (y e)) = e

omit [DecidableEq X] [DecidableEq Y] in
lemma Actual.unique (hc : Actual F x y) : UniquePair F x y := by
  intro e he t ht h
  obtain ⟨h₁,h₂⟩ := Prod.mk.inj h
  exact (hc e he).symm.trans (by rw [h₁,h₂]; exact hc t ht)

omit [DecidableEq X] [DecidableEq Y] in
lemma Actual.adj (hc : Actual F x y) {u : X} {v : Y} (h : HasEdge F x y u v) :
    (Split.sub F).Adj (.inl u) (.inr v) := by
  obtain ⟨e,he,rfl,rfl⟩ := h
  rw [← SimpleGraph.mem_edgeSet,Split.sub,edgeSet_fromEdgeSet]
  exact ⟨by rw [hc e he];exact he,by simp⟩

omit [DecidableEq X] in
lemma Actual.linear (hc : Actual F x y) {l : ℕ} (hl : 4 ≤ l)
    (hn : Split.NoShort (Split.sub F) l) : Linear F x y := by
  intro u w v z hne h₁ h₂ h₃ h₄
  by_contra hvz
  apply rectangle_cycle hne hvz (hc.adj h₁) (hc.adj h₂) (hc.adj h₃) (hc.adj h₄)
  exact fun v p hp => hl.trans_lt (hn v p hp)

variable [Fintype X] [Fintype Y] {m : ℕ} {a : ℝ}

def BadSquare (F : Finset (Sym2 (X ⊕ Y))) (x : Sym2 (X ⊕ Y) → X)
    (y : Sym2 (X ⊕ Y) → Y) (m : ℕ) (a : ℝ) : Prop :=
  ∃ L : Finset X, ∃ R : Finset Y, #L = #R ∧ 4 * #L ≤ Fintype.card (X ⊕ Y) ∧
    1 + ((m:ℝ)-a)*((m:ℝ)-a-1) < #L ∧ ((m:ℝ)-a) * #L < box F x y L R

theorem gap_or_square (hc : Actual F x y) {l : ℕ} (hl : 4 ≤ l)
    (hn : Split.NoShort (Split.sub F) l) (ha : 0 < a) (had : 1 ≤ (m:ℝ)-a)
    (hx : ∀ u, Split.deg F x u = m) (hy : ∀ v, Split.deg F y v = m) :
    Poincare F (leftEnd x Y) (rightEnd X y) (8*(m:ℝ)^2/a^2) ∨ BadSquare F x y m a := by
  by_cases h : SquareTest F x y m a (Fintype.card (X ⊕ Y))
  · exact .inl (h.poincare ha (by linarith) hx hy)
  unfold SquareTest at h
  push Not at h
  obtain ⟨L,R,he,hs,hd⟩ := h
  exact .inr ⟨L,R,he,hs,side_bound hc.unique (hc.linear hl hn) he had hd,hd⟩

theorem four_way_gap_or_square {G : SimpleGraph (X ⊕ Y)} [DecidableRel G.Adj]
    {B : Type*} [DecidableEq B] {b : Sym2 (X ⊕ Y) → B} {l : ℕ}
    (hc : Actual G.edgeFinset x y)
    (href : ∀ e t, b e = b t → y e = y t)
    (reg : Split.Balanced G.edgeFinset x y b (4*m) 3)
    (hr : Split.Repeats G b l) (hl : 4 ≤ l) (ha : 0 < a) (had : 1 ≤ (m:ℝ)-a) :
    ∃ U T W Z, Split.Partition4 G.edgeFinset U T W Z ∧
      ∀ J ∈ ({U,T,W,Z} : Finset (Finset (Sym2 (X ⊕ Y)))),
        Split.Balanced J x y b m 1 ∧ Split.NoShort (Split.sub J) l ∧
          (Poincare J (leftEnd x Y) (rightEnd X y) (8*(m:ℝ)^2/a^2) ∨ BadSquare J x y m a) := by
  obtain ⟨U,T,W,Z,hp,hh⟩ := Split.graph_split href reg hr
  refine ⟨U,T,W,Z,hp,?_⟩
  intro J hJ
  obtain ⟨hb,_,hshort⟩ := hh J hJ
  have hs : J ⊆ G.edgeFinset := by
    rw [← hp.1]
    simp only [mem_insert,mem_singleton] at hJ
    rcases hJ with rfl|rfl|rfl|rfl <;> intro e he <;> simp [he]
  exact ⟨hb,hshort,gap_or_square (fun _ he => hc _ (hs he)) hl hshort ha had hb.1 hb.2.1⟩

#print axioms gap_or_square
#print axioms four_way_gap_or_square
end
end Erdos585.Energy
