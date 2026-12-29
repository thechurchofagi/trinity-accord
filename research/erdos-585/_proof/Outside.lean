/- Apache-2.0. Two-path rotations when both endpoints lie on one side.
   The imbalance left outside the longest path yields a strict bound. -/
import Free

namespace Erdos585.Posa
open Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
  {x y : V} {p : H.Walk x y} {σ : V → ℝ}

omit [Fintype V] in
theorem path_sum (hp : p.IsPath) (hs : ∀ u v, H.Adj u v → σ u = -σ v) :
    2*(∑ i ∈ p.support.toFinset, σ i) = σ x + σ y := by
  induction p with
  | nil => simp [two_mul]
  | @cons a b z ha r ih =>
    obtain ⟨hr,hn⟩ := (Walk.cons_isPath_iff ..).mp hp
    rw [Walk.support_cons,List.toFinset_cons,sum_insert (by simpa using hn)]
    linarith only [ih hr,hs a b ha]

private noncomputable def covered (p : H.Walk x y) (σ : V → ℝ) :=
  free p σ ∪ (free p σ).biUnion (along p)

private lemma along_free {z t : V} (hz : z ∈ free p σ) (he : s(t,z) ∈ p.edges) :
    t ∈ covered p σ :=
  mem_union_right _ (mem_biUnion.mpr ⟨z,hz,mem_filter.mpr ⟨mem_univ t,he⟩⟩)

variable {a b w : V} {q : H.Walk x a} {r : H.Walk b w}

omit [Fintype V] [DecidableEq V] in
private lemma cut_adj {i j : V} (he : s(i,j) ∈ q.edges ∨ s(i,j) ∈ r.edges) : H.Adj i j :=
  H.mem_edgeSet.mp (he.elim (fun h => q.edges_subset_edgeSet h) (fun h => r.edges_subset_edgeSet h))

/-- All new chords have both endpoints among the free endpoints and their
neighbors along the original path. Each cut and chord share a pivot, so
the old and new free endpoints have the same sign. -/
private lemma Move.free_cover (h : Move p q r) (hs : ∀ u v, H.Adj u v → σ u = -σ v)
    (hw : σ w = -σ x) {i j : V} (he : s(i,j) ∈ q.edges ∨ s(i,j) ∈ r.edges) :
    s(i,j) ∈ p.edges ∨ i ∈ covered p σ ∧ j ∈ covered p σ := by
  induction h generalizing i j with
  | start => exact .inl (by simpa using he)
  | @step a b w a' b' z t q r q' r' h chord ok cut add ih =>
    have hw' : σ w = -σ x := by
      linarith only [hw,hs t w chord,hs t z (cut_adj cut)]
    rcases add _ he with hq | hr | hnew
    · exact ih hw' (.inl hq)
    · exact ih hw' (.inr hr)
    have hwc : w ∈ covered p σ :=
      mem_union_left _ (mem_free.mpr ⟨hw',a,b,q,r,h⟩)
    have hz : z ∈ free p σ :=
      mem_free.mpr ⟨hw,a',b',q',r',.step h chord ok cut add⟩
    have htc : t ∈ covered p σ := (ih hw' cut).elim (along_free hz) And.left
    right
    rcases Sym2.eq_iff.mp hnew with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
    · exact ⟨htc,hwc⟩
    · exact ⟨hwc,htc⟩

private lemma covered_neighbor (hp : Longest p) (hs : ∀ u v, H.Adj u v → σ u = -σ v)
    {i j : V} (hi : i ∈ free p σ) (ha : H.Adj i j) (hj : j ∈ p.support) :
    j ∈ covered p σ := by
  obtain ⟨hi,a,b,q,r,hm⟩ := mem_free.mp hi
  obtain ⟨z,a',b',q',r',hn,hcut⟩ := hm.pivot hp ha.symm hj
  have hz : σ z = -σ x := by linarith only [hi,hs i j ha,hs j z (cut_adj hcut)]
  have hf : z ∈ free p σ := mem_free.mpr ⟨hz,a',b',q',r',hn⟩
  exact (hm.free_cover hs hi hcut).elim (along_free hf) And.left

/-- Outside a path with endpoints of equal sign, the opposite side has
one extra vertex. All of that side can start a two-path rotation. -/
theorem free_zone (hp : Longest p) (hs : ∀ u v, H.Adj u v → σ u = -σ v)
    (hpm : ∀ u, σ u = 1 ∨ σ u = -1) (hz : ∑ i, σ i = 0) (hxy : σ x = σ y) :
    ∃ B : Finset V, free p σ ⊆ B ∧ B.card < 4 * (free p σ).card ∧
      ∀ i ∈ free p σ, ∀ j, H.Adj i j → j ∈ B := by
  classical
  let U := univ \ p.support.toFinset
  let C := U.filter fun i => σ i = σ x
  let D := U.filter fun i => ¬σ i = σ x
  have hsum : ∑ i ∈ U, σ i = -σ x := by
    have hh : ∑ i ∈ U, σ i + ∑ i ∈ p.support.toFinset, σ i = ∑ i, σ i :=
      sum_sdiff (subset_univ _)
    linarith only [hh,path_sum hp.1 hs,hxy,hz]
  have hsign (i : V) (hi : i ∈ D) : σ i = -σ x := by
    have hn := (mem_filter.mp hi).2
    rcases hpm x with he|he <;> rcases hpm i with hf|hf <;> grind
  have hbalance : (C.card:ℝ)*σ x + (D.card:ℝ)*(-σ x) = -σ x := by
    calc
      _ = ∑ _i ∈ C, σ x + ∑ _i ∈ D, -σ x := by rw [sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul]
      _ = ∑ i ∈ C, σ i + ∑ i ∈ D, σ i := by
        exact congrArg₂ (· + ·) (sum_congr rfl fun _ hi => (mem_filter.mp hi).2.symm)
          (sum_congr rfl fun i hi => (hsign i hi).symm)
      _ = -σ x := (sum_filter_add_sum_filter_not U (fun i => σ i = σ x) σ).trans hsum
  have hlt : C.card < D.card := by
    apply (Nat.cast_lt (α := ℝ)).mp
    rcases hpm x with he|he <;> rw [he] at hbalance <;> linarith only [hbalance]
  have hsub : D ⊆ free p σ := by
    intro i hi
    have hn : i ∉ p.support := fun h =>
      (mem_sdiff.mp (mem_filter.mp hi).1).2 (List.mem_toFinset.mpr h)
    exact mem_free.mpr ⟨hsign i hi,y,i,p,.nil,.start hp.1 hn⟩
  have hcost : (covered p σ).card ≤ 3 * (free p σ).card := by
    have hbi := card_biUnion_le_card_mul (free p σ) (along p) 2
      (fun i _ => (along_bound hp.1 i).trans (by split <;> decide))
    unfold covered
    exact (card_union_le _ _).trans (by omega)
  refine ⟨covered p σ ∪ C,subset_union_left.trans subset_union_left,?_,?_⟩
  · have hfree := hlt.trans_le (card_le_card hsub)
    exact (card_union_le _ _).trans_lt (by omega)
  · intro i hi j ha
    by_cases hj : j ∈ p.support
    · exact mem_union_left _ (covered_neighbor hp hs hi ha hj)
    · have hsign' : σ j = σ x := by linarith only [(mem_free.mp hi).1,hs i j ha]
      exact mem_union_right _ (mem_filter.mpr
        ⟨mem_sdiff.mpr ⟨mem_univ _,fun h => hj (List.mem_toFinset.mp h)⟩,hsign'⟩)

#print axioms path_sum
#print axioms free_zone
end Erdos585.Posa
