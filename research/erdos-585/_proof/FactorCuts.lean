/- Apache-2.0. Endpoint parity for the edges removed from a spanning 2-factor. -/
import ConnectedFactor

namespace Erdos585.Common
open Energy Finset SimpleGraph

/-- The full factor contributes twice at each marked vertex. If each common
edge stays on one side, removing the common edges preserves even parity. -/
theorem even_diff {V : Type*} [Fintype V] [DecidableEq V] {E F : Finset (Sym2 V)}
    (hE : RegularEdges E 2) (hnd : ∀ e ∈ E, ¬ e.IsDiag) (p : V → Bool)
    (hf : ∀ u v, s(u,v) ∈ E ∩ F → p u = p v) :
    Even (∑ e ∈ E \ F, ((p (firstEnd e)).toNat + (p (lastEnd e)).toNat)) := by
  classical
  have hsub : (Split.sub E).edgeFinset = E := by
    ext e
    rw [mem_edgeFinset,Split.sub,edgeSet_fromEdgeSet]
    exact ⟨And.left,fun he => ⟨he,hnd e he⟩⟩
  have hdeg (v : V) : #(E.filter fun e => v ∈ e) = 2 := by
    rw [← hsub,← incidenceFinset_eq_filter,card_incidenceFinset_eq_degree]
    exact hE v
  let f (e : Sym2 V) := (p (firstEnd e)).toNat + (p (lastEnd e)).toNat
  have hall : Even (∑ e ∈ E, f e) := by
    have hsum : (∑ e ∈ E, f e) = ∑ e ∈ E, ∑ v : V, if v ∈ e then (p v).toNat else 0 := by
      apply sum_congr rfl
      intro e he
      have hne := hnd e he
      rw [← ends_eq e,Sym2.mk_isDiag_iff] at hne
      have hp : (univ.filter fun v : V => v ∈ e) = {firstEnd e,lastEnd e} := by
        ext v
        simp only [mem_filter,mem_univ,true_and,mem_insert,mem_singleton]
        rw [← Sym2.mem_iff,ends_eq]
      rw [← sum_filter,hp,sum_pair hne]
    rw [hsum,sum_comm]
    apply even_sum
    intro v _
    rw [← sum_filter,sum_const,hdeg,nsmul_eq_mul]
    exact even_two_mul _
  rw [← sum_inter_add_sum_sdiff E F,Nat.even_add] at hall
  apply hall.mp
  apply even_sum
  intro e he
  unfold f
  rw [hf _ _ (by rw [ends_eq]; exact he)]
  exact Even.add_self _

#print axioms even_diff
end Erdos585.Common
