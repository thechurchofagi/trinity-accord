/- Apache-2.0. Find the exact number of disjoint candidate cycles by induction. -/
import WirePool
import WireShort
import WireScale
import WireJoint
namespace Erdos585.Wiring
open Finset Link Common Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U S J : Finset V} {η d T C : ℝ} {g r k : ℕ}

def CycleSet (H : SimpleGraph V) (A : Finset V) : Prop :=
  ∃ v, ∃ q : H.Walk v v, q.IsCycle ∧ Even q.length ∧ 4 ≤ q.length ∧ q.support.toFinset = A

theorem pack_pool [Nonempty V] (hj : PoolRows H d η J) (hl : 512 ≤ η*d)
    (hu : ∀ v, (H.degree v:ℝ) ≤ 2*d) (hd : 1 ≤ d)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hn : Fintype.card V < 2^r)
    (hk : ((k * (2*r+2):ℕ):ℝ)*d^2 ≤ Fintype.card V) :
    ∃ D : Fin k → Finset V, (Set.univ : Set (Fin k)).PairwiseDisjoint D ∧
      ∀ i, CycleSet H (D i) ∧ D i ⊆ J ∧ #(D i) ≤ 2*r+2 := by
  induction k with
  | zero =>
    exact ⟨fun _ => ∅,fun i => Fin.elim0 i,fun i => Fin.elim0 i⟩
  | succ k ih =>
    have hk' : ((k * (2*r+2):ℕ):ℝ)*d^2 ≤ Fintype.card V := by
      apply le_trans _ hk
      gcongr
      omega
    obtain ⟨D,hdis,hD⟩ := ih hk'
    let Z := univ.biUnion D
    have hz : #Z ≤ k * (2*r+2) := by
      refine card_biUnion_le.trans ((sum_le_sum (g := fun _ => 2*r+2)
        (fun i _ => (hD i).2.2)).trans_eq ?_)
      simp
    have hz' : (#Z:ℝ)*d^2 ≤ Fintype.card V := by
      apply le_trans _ hk'
      gcongr
    obtain ⟨v,q,hq,he,hq',hs,hc⟩ := short_ring p hb (J \ Z) hn (pool_left hj hl hu hd hz')
    let D' : Fin (k+1) → Finset V := Fin.cons q.support.toFinset D
    have h0 : D' 0 = q.support.toFinset := by simp [D']
    have h1 (i : Fin k) : D' i.succ = D i := by simp [D']
    have hsep (i : Fin k) : Disjoint (D' 0) (D' i.succ) := by
      rw [h0,h1]
      exact disjoint_left.mpr fun x hx hx' =>
        (mem_sdiff.mp (hs hx)).2 (mem_biUnion.mpr ⟨i,mem_univ _,hx'⟩)
    refine ⟨D',?_,?_⟩
    · intro i _ j _ hij
      change Disjoint (D' i) (D' j)
      cases i using Fin.cases <;> cases j using Fin.cases
      · exact (hij rfl).elim
      · exact hsep _
      · exact (hsep _).symm
      · rw [h1,h1]
        exact hdis (Set.mem_univ _) (Set.mem_univ _) (fun h => hij (congrArg Fin.succ h))
    · intro i
      cases i using Fin.cases
      · rw [h0]
        exact ⟨⟨v,q,hq,he,hq',rfl⟩,hs.trans sdiff_subset,hc⟩
      · rw [h1]
        exact hD _

#print axioms pack_pool
end
end Erdos585.Wiring
