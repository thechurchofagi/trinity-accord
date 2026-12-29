/- Apache-2.0. Pass from edge counts to a regular subgraph and split a
   bipartite 2-factor into two perfect matchings. -/
import HamiltonInput

namespace Erdos585.Common
open Energy Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V]

lemma factor_degree (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    {U : Finset (Sym2 V)} {k : ℕ} (hs : U ⊆ G.edgeFinset)
    (he : ∀ i ∈ U, s(x i,y i) = i)
    (hdeg : ∀ v, #(U.filter fun i => x i = v ∨ y i = v) = k)
    [DecidableRel (Split.sub U).Adj] : (Split.sub U).IsRegularOfDegree k := by
  have hU : (Split.sub U).edgeFinset = U := by
    ext i
    induction i using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet,Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(G.mem_edgeSet.mp (mem_edgeFinset.mp (hs hi))).ne⟩⟩
  intro v
  rw [← (Split.sub U).card_incidenceFinset_eq_degree,
    (Split.sub U).incidenceFinset_eq_filter,hU,← hdeg v]
  apply congrArg Finset.card
  apply filter_congr
  intro i hi
  rw [← @Sym2.mem_iff V v (x i) (y i) |>.trans (or_congr eq_comm eq_comm),he i hi]

theorem two_matchings (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    {U : Finset (Sym2 V)} {right : V → Prop} [DecidablePred right]
    (hs : U ⊆ G.edgeFinset) (he : ∀ i ∈ U, s(x i,y i) = i)
    (hb : Sides U x y (side right))
    (hdeg : ∀ v, #(U.filter fun i => x i = v ∨ y i = v) = 2) :
    ∃ M ⊆ U, (∀ v, #(M.filter fun i => x i = v ∨ y i = v) = 1) ∧
      ∀ v, #((U \ M).filter fun i => x i = v ∨ y i = v) = 1 := by
  have count (A : Finset (Sym2 V)) (hA : A ⊆ U) (v : V) :
      #(A.filter fun i => x i = v ∨ y i = v) = Split.deg A x v + Split.deg A y v := by
    have heq : (A.filter fun i => x i = v ∨ y i = v) =
        (A.filter fun i => x i = v) ∪ (A.filter fun i => y i = v) := by
      ext i
      simp only [mem_filter,mem_union,and_or_left]
    rw [heq,card_union_of_disjoint]
    · rfl
    · apply Finset.disjoint_left.mpr
      intro i hi hj
      have h : G.Adj (x i) (y i) := by
        have hu := hA (mem_filter.mp hi).1
        rw [← G.mem_edgeSet,he i hu]
        exact mem_edgeFinset.mp (hs hu)
      exact h.ne ((mem_filter.mp hi).2.trans (mem_filter.mp hj).2.symm)
  have even (v : V) : 2 ∣ Split.deg U x v ∧ 2 ∣ Split.deg U y v := by
    have h : Split.deg U x v + Split.deg U y v = 2 :=
      (count U Subset.rfl v).symm.trans (hdeg v)
    by_cases hx : Split.deg U x v = 0
    · omega
    by_cases hy : Split.deg U y v = 0
    · omega
    obtain ⟨i,hi⟩ := card_pos.mp (Nat.pos_of_ne_zero hx)
    obtain ⟨j,hj⟩ := card_pos.mp (Nat.pos_of_ne_zero hy)
    obtain ⟨hi,hxi⟩ := mem_filter.mp hi
    obtain ⟨hj,hyj⟩ := mem_filter.mp hj
    have hx' := (hb i hi).1
    have hy' := (hb j hj).2
    rw [hxi] at hx'
    rw [hyj] at hy'
    exfalso
    linarith only [hx',hy']
  obtain ⟨P,hP,fp⟩ := Split.pair_up U x x (fun _ _ h => h) (fun v => (even v).1)
  obtain ⟨Q,hQ,fq⟩ := Split.pair_up U y y (fun _ _ h => h) (fun v => (even v).2)
  have good (A : Finset (Sym2 V)) (hA : A ⊆ U) (hp : Split.Cuts P A) (hq : Split.Cuts Q A)
      (v : V) : #(A.filter fun i => x i = v ∨ y i = v) = 1 := by
    have hx := (fp A hp).1 v
    have hy := (fq A hq).1 v
    rw [inter_eq_right.mpr hA] at hx hy
    have h := hdeg v
    rw [count U Subset.rfl v] at h
    rw [count A hA v]
    omega
  obtain ⟨M,hM,hp,hq⟩ := Split.common_cut hP hQ
  exact ⟨M,hM,good M hM hp hq,good _ sdiff_subset (hP.flip hp) (hQ.flip hq)⟩

#print axioms factor_degree
#print axioms two_matchings
end Erdos585.Common
