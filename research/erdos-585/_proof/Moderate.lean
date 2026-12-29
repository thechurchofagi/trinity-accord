/- Apache-2.0. Edge sampling in the moderate-degree regime. -/
import EdgePick
import Screened

namespace Erdos585.Dense
open SimpleGraph Finset Common
universe u
variable {V W : Type u}
    [Fintype W] [DecidableEq W] [Nonempty W] {G : SimpleGraph V}
    {J : SimpleGraph W} [DecidableRel J.Adj] {h q g : ℕ} {T : ℝ}

/-- Any family of edge sets hitting all short cycles works, including
    the actual edge sets of short cycles, counted without orientation. -/
theorem edge_to_host (hj : J ⊑ G)
    (hs : (Fintype.card W:ℝ) ≤ Real.exp T)
    (r : W → Prop) (hbip : ∀ u v, J.Adj u v → (r u ↔ ¬r v))
    (hh : 256 ≤ h) (hq : h ≤ q) (hr : J.IsRegularOfDegree q)
    (bad : Finset (Finset (Sym2 W)))
    (hb : ∀ B ∈ bad, B ⊆ J.edgeFinset ∧ B.Nonempty)
    (hc : ∀ v, ∀ p : J.Walk v v, p.IsCycle → p.length ≤ g →
      ∃ B ∈ bad, ∀ e ∈ B, e ∈ p.edges)
    (hw : ∑ B ∈ bad, ((h:ℝ)/q)^B.card ≤ Fintype.card W) : HostCopy G h T g := by
  classical
  have hm : #(univ : Finset W)*q = 2*J.edgeFinset.card := by
    rw [← J.sum_degrees_eq_twice_card_edges]
    exact (sum_const_nat (s:=univ) (f:=fun v : W => J.degree v) (fun v _ => hr.degree_eq v)).symm
  have hm' (v) (_ : v ∈ (univ : Finset W)) : J.incidenceFinset v ⊆ J.edgeFinset := by
    rw [incidenceFinset_eq_filter]
    exact filter_subset _ _
  obtain ⟨U,hu,havoid,hdeg,he⟩ := thin_edges (fun v : W => J.incidenceFinset v) bad hb hh hq hm' hm
    (fun v _ => by rw [J.card_incidenceFinset_eq_degree,hr.degree_eq])
    (by simpa only [card_univ] using hw)
  let K := Split.sub U
  have hle : K ≤ J := Split.sub_le hu
  have hU : K.edgeFinset = U := by
    ext e
    rw [mem_edgeFinset,show K = Split.sub U from rfl,Split.sub,edgeSet_fromEdgeSet]
    exact ⟨And.left,fun h => ⟨h,J.not_isDiag_of_mem_edgeSet (mem_edgeFinset.mp (hu h))⟩⟩
  refine ⟨W,inferInstance,inferInstance,inferInstance,K,inferInstance,r,inferInstance,
    W,inferInstance,fun _ x => x,(IsContained.of_le hle).trans hj,
    ⟨hs,fun u v h => hbip u v (hle h),?_,?_⟩,?_,?_⟩
  · intro v _ j
    have hc' : #((K.neighborFinset v).filter fun u => u = j) ≤ 1 :=
      card_le_one_iff.mpr fun a b => (mem_filter.mp a).2.trans (mem_filter.mp b).2.symm
    exact_mod_cast (hc'.trans (by decide : 1 ≤ 4))
  · intro v _ p hp hl
    obtain ⟨B,hB,hcover⟩ := hc v (p.mapLe hle) (hp.mapLe hle) (by simpa using hl)
    exfalso
    apply havoid B hB
    intro e he
    rw [← hU,mem_edgeFinset]
    apply p.edges_subset_edgeSet
    simpa only [Walk.edges_mapLe_eq_edges] using hcover e he
  · intro v
    rw [← K.card_incidenceFinset_eq_degree,K.incidenceFinset_eq_filter,hU]
    have heq : U.filter (fun e => v ∈ e) = U ∩ J.incidenceFinset v := by
      rw [J.incidenceFinset_eq_filter]
      ext e
      simp only [mem_inter,mem_filter]
      exact ⟨fun h => ⟨h.1,hu h.1,h.2⟩,fun h => ⟨h.1,h.2.2⟩⟩
    rw [heq]
    exact hdeg v (mem_univ _)
  · rw [hU]
    simpa only [card_univ] using he

#print axioms edge_to_host
end Erdos585.Dense
