/- Apache-2.0. A single remaining Hamiltonicity input. -/
import HostReduction
import AltReserve
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585.Dense
open Common Energy Router
noncomputable section

theorem Standoff.failure {V : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    {h g : ℕ} {T : ℝ} (hs : Standoff G h T g) :
    HamFailure.{0} (target h) gapCost T g := by
  classical
  obtain ⟨W,_,_,_,J,_,_,hw,p,_,x,y,L,hb,hl,hsep,hready,hblocked⟩ := hs
  obtain ⟨A,ha,B,hb',hne⟩ := one_lt_card.mp (show 1 < #L by omega)
  obtain ⟨U,hu,hn⟩ : ∃ U ∈ L, ¬(Split.sub U).IsHamiltonian := by
    rcases hblocked A (hready A ha).1.1 B (hready B hb').1.1 (hsep A ha B hb' hne) with h|h
    · exact ⟨A,ha,h.1⟩
    · exact ⟨B,hb',h.1⟩
  obtain ⟨hr,⟨w,hw',hD⟩,_⟩ := hready U hu
  let K := Split.sub U
  have hle : K ≤ J := Split.sub_le hr.1
  have hk (i j : W) (ha : K.Adj i j) : p i ↔ ¬p j := hb _ _ (hle ha)
  have he : K.edgeFinset = U := by
    ext i
    induction i using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet]
      change (Split.sub U).Adj v u ↔ _
      rw [Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(J.mem_edgeSet.mp (mem_edgeFinset.mp (hr.1 hi))).ne⟩⟩
  have hxy : ∀ i∈K.edgeFinset, s(x i,y i)=i := by rw [he]; exact hr.2.1
  refine ⟨W,inferInstance,inferInstance,inferInstance,K,inferInstance,
    ⟨hw,hr.2.2.2.2.2,⟨p,inferInstance,hk,?_⟩,w,?_,?_⟩,hn⟩
  · apply (gap_links_iff K p hk x y hxy).mp
    rw [he]
    exact hr.2.2.2.1
  · rw [he]
    exact hw'
  · intro v
    rw [← incident_weight K x y hxy w v,he,← hD v,sum_filter]
    apply sum_congr rfl
    intro i hi
    have hnxy : x i ≠ y i := by
      have hh := hr.2.2.1 _ hi
      intro hh'
      rw [hh'] at hh
      linarith only [hh.1,hh.2]
    by_cases hx : x i = v
    · have hy : y i ≠ v := fun h => hnxy (hx.trans h.symm)
      simp [grad,bit,hx,hy]
    · by_cases hy : y i = v <;> simp [grad,bit,hx,hy]

theorem no_standoff_of_hamilton (hc : HamiltonCriterion.{0}) : NoStandoff := by
  obtain ⟨M,hm⟩ := hc
  obtain ⟨N,hn⟩ := exists_nat_gt (M*512/9)
  filter_upwards [eventually_ge_atTop N] with h hh
  have ht : (N:ℝ) ≤ h := by exact_mod_cast hh
  have hd : M ≤ target h := by unfold target; linarith
  obtain ⟨A,L,_,_,hs⟩ := hm _ hd gapCost (by unfold gapCost stretch; positivity)
  refine ⟨A,L,?_⟩
  rintro n G ⟨T,ht,g,hg,hb⟩
  exact hs T ht g hg hb.failure

#print axioms Standoff.failure
#print axioms no_standoff_of_hamilton
end
end Erdos585.Dense
