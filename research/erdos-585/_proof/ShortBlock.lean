/- Apache-2.0. Short walks avoiding the center force a common block label. -/
import Balls

namespace Erdos585.Bands
open SimpleGraph

/-- Erase loops in the avoiding walk, then close the resulting path through
    the center. The two new edges lie on a cycle of length at most 2k+2. -/
theorem short_block {V B : Type*} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    (b : V → V → B) (k : ℕ)
    (hh : ∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ 2*k+2 →
      ∀ x y, s(v,x) ∈ p.edges → s(v,y) ∈ p.edges → b v x = b v y) :
    ∀ v, right v → ∀ x y, G.Adj v x → G.Adj v y →
      ∀ p : G.Walk x y, v ∉ p.support → p.length ≤ 2*k → b v x = b v y := by
  intro v hv x y hx hy p hp hlen
  by_cases hxy : x = y
  · rw [hxy]
  have havoid : v ∉ p.bypass.support :=
    fun h => hp (p.support_bypass_subset_support h)
  let c := Walk.cons hx (p.bypass.concat hy.symm)
  have hc : c.IsCycle := by
    apply (Walk.cons_isCycle_iff _ _).mpr
    refine ⟨p.bypass_isPath.concat havoid hy.symm, ?_⟩
    rw [Walk.edges_concat, List.concat_eq_append, List.mem_append, List.mem_singleton]
    rintro (he | he)
    · exact havoid (p.bypass.fst_mem_support_of_mem_edges he)
    · rcases Sym2.eq_iff.mp he with h | h
      · exact hy.ne h.1
      · exact hxy h.2
  have hl : c.length ≤ 2*k+2 := by
    unfold c
    rw [Walk.length_cons, Walk.length_concat]
    exact Nat.add_le_add_right (p.length_bypass_le_length.trans hlen) 2
  apply hh v hv c hc hl x y
  · exact List.mem_cons_self
  · rw [show c.edges = s(v,x) :: (p.bypass.concat hy.symm).edges from rfl,
      Walk.edges_concat,List.concat_eq_append,List.mem_cons,List.mem_append,List.mem_singleton]
    exact .inr (.inr Sym2.eq_swap)

#print axioms short_block
end Erdos585.Bands
