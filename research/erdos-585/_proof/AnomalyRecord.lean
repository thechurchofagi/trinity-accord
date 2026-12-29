/- Apache-2.0. Simultaneously control the true endpoint weights of forced cuts. -/
import TraceUnion
import ArcAnomaly
import ForceTailEnds
import OrbitCutCover
namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I : Type} [DecidableEq I] {s : ℕ}
variable [Fintype I] {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V} {u h N M : ℕ}
    {law : Equiv.Perm I → ℝ} {δ : ℝ} {z : Fin s → I} {n : Fin s → ℕ}

variable {r : I ↪ V} {R A F L : ℕ} {K : Type} {q T : ℝ}


open scoped Classical in
def forcedSet (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (h R N : ℕ) (σ : Equiv.Perm I) : Finset I :=
  univ.filter fun x => ∃ j, Anomaly H l h R N σ x j

omit [DecidableEq I] in
lemma mem_forced {σ : Equiv.Perm I} {x : I} :
    x ∈ forcedSet H l h R N σ ↔ ∃ j, Anomaly H l h R N σ x j := by
  classical
  simp only [forcedSet,mem_filter,mem_univ,true_and]

structure PairLaw (H : SimpleGraph V) [DecidableRel H.Adj] (l r : I ↪ V)
    (u h : ℕ) (law : Equiv.Perm I → ℝ) (δ : ℝ) : Prop extends TraceLaw H l u h law δ where
  sep : ∀ i j, l i ≠ r j
  base : ∀ i, H.Adj (l i) (r i)
  girth : Split.NoShort H (4*h+4)
  step : ∀ σ, 0 < law σ → ∀ i, H.Adj (l i) (r (σ i))
  flip : ∀ σ, 0 < law σ → ∀ i, σ i ≠ i

theorem PairLaw.records (a : PairLaw H l r u h law δ)
    (hR : 2*u ≤ R) (hu : 2*u ≤ h) (hb : ∀ v, #(Energy.ball H v R) ≤ M)
    (N s : ℕ) :
    ∃ n : Equiv.Perm I → I → ℕ,
      (∀ σ, ∀ x ∈ forcedSet H l h R N σ, n σ x ≤ N) ∧
      RecordBound law (forcedSet H l h R N) (FarRecords H l u n) s
        (((N+1)*M:ℕ) * δ^h : ℝ) := by
  classical
  have aux (σ : Equiv.Perm I) (x : I) :
      ∃ j, x ∈ forcedSet H l h R N σ → Anomaly H l h R N σ x j := by
    by_cases hx : x ∈ forcedSet H l h R N σ
    · obtain ⟨j,hj⟩ := mem_forced.mp hx
      exact ⟨j,fun _ => hj⟩
    exact ⟨0,fun h' => (hx h').elim⟩
  choose n hn using aux
  refine ⟨n,fun σ x hx => (hn σ x hx).2.1,?_⟩
  intro z
  let B := fun x => univ.filter (fun y => l y ∈ Energy.ball H (l x) R)
  have hB (x : I) : #(B x) ≤ M := by
    refine le_trans ?_ (hb (l x))
    exact card_le_card_of_injOn l (fun _ hy => (mem_filter.mp hy).2) l.injective.injOn
  apply a.toTraceLaw.return_bound (z:=z) _ B hB
  intro σ hσ hp
  obtain ⟨h₁,h₂⟩ := (mem_filter.mp hσ).2
  have he (i : Fin s) := hn σ (z i) (h₁ i)
  have ht := arc_tuple l r a.sep a.base a.girth σ (a.step σ hp) (a.flip σ hp)
    z (fun i => n σ (z i)) (fun i => (he i).2.2.2) hR hu h₂
  exact ⟨_,ht.1,ht.2,fun i => ⟨(he i).1,(he i).2.1,mem_filter.mpr ⟨mem_univ _,(he i).2.2.1⟩⟩⟩

#print axioms PairLaw.records
end
end Erdos585.Switching
