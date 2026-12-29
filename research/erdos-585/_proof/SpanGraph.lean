/- Apache-2.0. Reserved transitions avoid every edge of every base path. -/
import SpanRainbow
import PrismKernel
import PrismGeo
import SwapRoute
import LawMix
import LawScale
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]

omit [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
theorem avoid_run {i j : I} (hsep : ∀ i j, l i ≠ r j) (hne : i ≠ j)
    (he : ∀ z ∉ Z, s(r i,l j) ≠ s(l z,r (σ z)))
    {a b : V} (q : H.Walk a b) (hc : q.support.IsChain (runStep l r σ Z)) :
    s(r i,l j) ∉ q.edges := by
  induction q with
  | nil => simp
  | @cons x y z h q ih =>
    rw [Walk.support_cons] at hc
    have hs : runStep l r σ Z x y := hc.rel_head? (by cases q <;> simp)
    rw [Walk.edges_cons,List.mem_cons]
    rintro (heq|h')
    · rcases hs with ⟨k,rfl,rfl⟩|⟨k,hk,rfl,rfl⟩
      · rcases Sym2.eq_iff.mp heq with ⟨hr,hl⟩|⟨hr,_⟩
        · exact hne ((r.injective hr).trans (l.injective hl).symm)
        · exact hsep _ _ hr.symm
      exact he k hk heq
    · exact ih hc.tail h'

omit [Fintype V] [DecidableEq V] [DecidableRel H.Adj] [DecidablePred p] in
theorem plug {J : Type} {x y : J ↪ V}
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hl : ∀ i, ¬p (l i)) (hr : ∀ i, p (r i))
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hw : ∀ v ∈ W, ∃ z ∈ U, H.Adj v z)
    (hs : ∀ i, ¬p (y i) ∧ p (x i)) (hx : ∀ j, x j ∈ W) (hy : ∀ j, y j ∈ W) :
    ∃ a b : J → I, (∀ j, H.Adj (x j) (l (a j))) ∧ ∀ j, H.Adj (y j) (r (b j)) := by
  have h₁ (j) : ∃ i, H.Adj (x j) (l i) := by
    obtain ⟨z,hz,he⟩ := hw _ (hx j)
    rcases (hu z).mp hz with ⟨i,rfl⟩|⟨i,rfl⟩
    · exact ⟨i,he⟩
    exact ((hb _ _ he).mp (hs j).2 (hr i)).elim
  have h₂ (j) : ∃ i, H.Adj (y j) (r i) := by
    obtain ⟨z,hz,he⟩ := hw _ (hy j)
    rcases (hu z).mp hz with ⟨i,rfl⟩|⟨i,rfl⟩
    · exact ((hs j).1 ((hb _ _ he).mpr (hl i))).elim
    exact ⟨i,he⟩
  choose a ha using h₁
  choose b hb' using h₂
  exact ⟨a,b,ha,hb'⟩

end
end Erdos585.Weave
