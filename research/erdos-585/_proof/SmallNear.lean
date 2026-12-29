/- Apache-2.0. Edge sampling in the moderate-degree regime. -/
import SmallNearPick
import SmallLocal

namespace Erdos585.Dense.Small
open Erdos585.Dense SimpleGraph Finset Common
universe u
variable {V W : Type u}
    [Fintype W] [DecidableEq W] [Nonempty W] {G : SimpleGraph V}
    {J : SimpleGraph W} [DecidableRel J.Adj] {h q g : ℕ} {T : ℝ}

/-- Any family of edge sets hitting all short cycles works, including
    the actual edge sets of short cycles, counted without orientation. -/
theorem near_to_host (hj : J ⊑ G)
    (hs : (Fintype.card W:ℝ) ≤ Real.exp T)
    (r : W → Prop) (hbip : ∀ u v, J.Adj u v → (r u ↔ ¬r v))
    (hh : 256 ≤ h) (hq : h ≤ q) (hr : ∀ x, J.degree x ≤ q)
    (he : 63*Fintype.card W*q ≤ 128*J.edgeFinset.card)
    (bad : Finset (Finset (Sym2 W)))
    (hb : ∀ B ∈ bad, B ⊆ J.edgeFinset ∧ B.Nonempty)
    (hc : ∀ v, ∀ p : J.Walk v v, p.IsCycle → p.length ≤ g →
      ∃ B ∈ bad, ∀ e ∈ B, e ∈ p.edges)
    (hw : ∑ B ∈ bad, ((h:ℝ)/q)^B.card ≤ Fintype.card W) : HostCopy G h T g := by
  classical
  have hm : 63*#(univ : Finset W)*q ≤ 128*J.edgeFinset.card := by simpa using he
  have hm' (v) (_ : v ∈ (univ : Finset W)) : J.incidenceFinset v ⊆ J.edgeFinset := by
    rw [incidenceFinset_eq_filter]
    exact filter_subset _ _
  obtain ⟨U,hu,havoid,hdeg,he⟩ := thin_near_edges (fun v : W => J.incidenceFinset v) bad hb hh hq hm' hm
    (fun v _ => by rw [J.card_incidenceFinset_eq_degree]; exact hr _)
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

#print axioms near_to_host
end Erdos585.Dense.Small

namespace Erdos585.Dense.Small
open SimpleGraph Finset
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {J : SimpleGraph V} [DecidableRel J.Adj]
    {q g h : ℕ}

private theorem degree_local_near (A : Finset V) (x : ↥A) :
    (J.induce (↑A : Set V)).degree x = #(J.neighborFinset x.val ∩ A) := by
  let K := J.induce (↑A : Set V)
  rw [← K.card_neighborFinset_eq_degree]
  apply card_bij (fun y _ => y.val)
  · intro y hy
    exact mem_inter.mpr ⟨(J.mem_neighborFinset _ _).mpr ((K.mem_neighborFinset _ _).mp hy),
      y.property⟩
  · exact fun _ _ _ _ he => Subtype.ext he
  · intro y hy
    obtain ⟨hj,ha⟩ := mem_inter.mp hy
    exact ⟨⟨y,ha⟩,(K.mem_neighborFinset _ _).mpr ((J.mem_neighborFinset _ _).mp hj),rfl⟩

theorem host_or_local_aux {W : Type} {G : SimpleGraph W} [Nonempty V] {T : ℝ}
    (hj : J ⊑ G) (hsize : (Fintype.card V:ℝ) ≤ Real.exp T)
    (r : V → Prop) (hbip : ∀ u v, J.Adj u v → (r u ↔ ¬r v))
    (hh : h ≤ q) (hr : ∀ x, J.degree x ≤ q)
    (he : 63*Fintype.card V*q ≤ 128*J.edgeFinset.card) (hpos : 256 ≤ h) (g : ℕ) :
    HostCopy G h T g ∨ LocalDense G q h g := by
  classical
  by_cases hs : SparseBalls J g (q/(16*h^2))
  · obtain ⟨bad,h₁,h₂,h₃⟩ := bad_budget (by positivity)
      (tilt_of_balls hs hr (q:=q) (h:=h) (by omega) (Nat.mul_div_le q _))
    exact .inl (near_to_host hj hsize r hbip hpos hh hr he bad h₁ h₂ h₃)
  right
  unfold SparseBalls at hs
  push Not at hs
  obtain ⟨v,A,hs,hne,hd⟩ := hs
  let K := J.induce (↑A : Set V)
  refine ⟨↥A,inferInstance,inferInstance,hne.to_subtype,K,inferInstance,fun x => r x.val,
    (show K ⊑ J from ⟨Copy.induce J (↑A : Set V)⟩).trans hj,?_,fun x y hxy => hbip _ _ hxy,?_⟩
  · rw [Fintype.card_coe]
    exact (card_le_card hs).trans (ball_size hr v g)
  · intro u
    unfold K
    rw [degree_local_near]
    refine ⟨(Nat.div_lt_iff_lt_mul (by positivity)).mp (hd u.val u.property),?_⟩
    apply (card_le_card inter_subset_left).trans
    rw [card_neighborFinset_eq_degree]
    exact hr _

theorem host_or_local {W : Type} {G : SimpleGraph W} [Nonempty V] {T : ℝ}
    (hj : J ⊑ G) (hsize : (Fintype.card V:ℝ) ≤ Real.exp T)
    (r : V → Prop) (hbip : ∀ u v, J.Adj u v → (r u ↔ ¬r v))
    (hh : h ≤ q) (hr : ∀ u, J.degree u ≤ q)
    (he : 1023*Fintype.card V*q ≤ 2048*J.edgeFinset.card)
    (hpos : 256 ≤ h) (g : ℕ) :
    HostCopy G h T g ∨ LocalDense G q h g := by
  refine host_or_local_aux hj hsize r hbip hh hr ?_ hpos g
  rw [Nat.mul_assoc] at he ⊢
  omega

#print axioms host_or_local_aux
#print axioms host_or_local
end
end Erdos585.Dense.Small
