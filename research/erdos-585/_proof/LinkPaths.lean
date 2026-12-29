/- Apache-2.0. The selection step in 7.1 for actual walks with private
   parts. Constructing the low-congestion path families is a separate task. -/
import LinkCongestion
import CoverWalk
namespace Erdos585.Link
open Finset SimpleGraph Bands
noncomputable section
variable {V I Ω : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I] [Nonempty Ω]
    {H : SimpleGraph V} [DecidableRel H.Adj] {x y : I → V}
    {A : I → Finset Ω} {p : I → Ω → ℝ} {R ε T C d δ : ℝ} {g u : ℕ}

def interior {v w : V} (P : H.Walk v w) := P.support.toFinset \ {v,w}

theorem choose_paths (a : Common.HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 0 < C)
    (hg : 2*(100*u)+2 ≤ g)
    (ht : 2 ≤ T) (hr : 1 ≤ R) (hε : 1/(d^u)^43 ≤ ε)
    (hi : (Fintype.card I:ℝ) ≤ Real.exp T)
    (P : ∀ i, Ω → H.Walk (x i) (y i)) (X : I → Finset V) (B J : Finset V)
    (hX : (Set.univ : Set I).PairwiseDisjoint X)
    (hJ : ∀ i, Disjoint (X i) J)
    (hP : ∀ i, ∀ t ∈ A i, (P i t).IsPath ∧ Disjoint (interior (P i t)) B ∧
      interior (P i t) ⊆ X i ∪ J)
    (hp : ∀ i, ∀ t ∈ A i, 0 ≤ p i t) (hs : ∀ i, ∑ t ∈ A i, p i t = 1)
    (hy : ∀ i, ∀ t ∈ A i, (#(interior (P i t) ∩ J):ℝ) ≤ R)
    (huse : ∀ v, ∑ i, hit (A i) (p i) (fun t => interior (P i t) ∩ J) v ≤ ε)
    (hcst : (T^2+4)*(ε*R) ≤ 1/(2*T^10))
    (hlocal : ∀ v, load (W H v) (univ.biUnion X ∪ J) ≤ δ)
    (htree : ∀ v, load ((W H ^ (100*u)) v) (univ.biUnion X) ≤ 1/(2*T^10)) :
    ∃ Q : ∀ i, H.Walk (x i) (y i), (∀ i, ∃ t ∈ A i, Q i = P i t) ∧
      (∀ i, (Q i).IsPath ∧ Disjoint (interior (Q i)) B) ∧
      (Set.univ : Set I).PairwiseDisjoint (fun i => interior (Q i)) ∧
      ∀ v, load (W H v) (univ.biUnion fun i => interior (Q i)) ≤ δ ∧
        load ((W H ^ (100*u)) v) (univ.biUnion fun i => interior (Q i)) ≤ 1/T^10 := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have ht' : 1 ≤ T := by linarith only [ht]
  have hz : (T^2+4)*(ε*R) ≤ 1/2 :=
    hcst.trans (one_div_le_one_div_of_le (by norm_num) (by
      linarith only [show 1 ≤ T^10 from one_le_pow₀ ht']))
  have hε' : 0 < ε := lt_of_lt_of_le (by positivity) hε
  let Y i t := interior (P i t) ∩ J
  obtain ⟨hrw,hbound⟩ := Switching.ham_walk (u:=u) a hd hc hg
  obtain ⟨f,hf,how,hv⟩ := low_congestion (Y:=Y) (w:=fun v => (W H ^ (100*u)) v)
    ht hε' (zero_lt_one.trans_le hr) hi a.1 hp hs hy huse
    (fun v t => ⟨(hbound v t).1,(hbound v t).2.trans hε⟩)
    (fun v => (hrw v).trans_le hr) hz
  let Z i := interior (P i (f i))
  have hsub (i) : Z i ⊆ X i ∪ Y i (f i) := by
    intro v hv'
    rcases mem_union.mp ((hP _ (f i) (hf i)).2.2 hv') with hx|hy'
    · exact mem_union_left _ hx
    · exact mem_union_right _ (mem_inter.mpr ⟨hv',hy'⟩)
  have hs' : (univ.biUnion Z) ⊆ univ.biUnion X ∪ univ.biUnion (fun i => Y i (f i)) := by
    apply biUnion_subset_iff_forall_subset.mpr
    intro i hi'
    exact (hsub i).trans (union_subset_union (subset_biUnion_of_mem X hi')
      (subset_biUnion_of_mem (fun i => Y i (f i)) hi'))
  refine ⟨fun i => P i (f i),fun i => ⟨f i,hf i,rfl⟩,fun i => ⟨(hP _ _ (hf i)).1,(hP _ _ (hf i)).2.1⟩,?_,?_⟩
  · intro i hi' j hj' hne
    refine Disjoint.mono (hsub i) (hsub j) ?_
    rw [disjoint_union_left,disjoint_union_right,disjoint_union_right]
    exact ⟨⟨hX hi' hj' hne,(hJ i).mono_right inter_subset_right⟩,
      ⟨(hJ j).symm.mono_left inter_subset_right,how hi' hj' hne⟩⟩
  · intro v
    constructor
    · have hY : (univ.biUnion fun i => Y i (f i)) ⊆ J :=
        biUnion_subset_iff_forall_subset.mpr fun _ _ => inter_subset_right
      apply le_trans _ (hlocal v)
      refine sum_le_sum_of_subset_of_nonneg (hs'.trans (union_subset_union Subset.rfl hY)) ?_
      intro i _ _
      simp only [W,Matrix.of_apply]
      split <;> positivity
    · let E := univ.biUnion (fun i => Y i (f i))
      let w := (W H ^ (100*u)) v
      have hle : load w (univ.biUnion Z) ≤ load w (univ.biUnion X ∪ E) :=
        sum_le_sum_of_subset_of_nonneg hs' (fun i _ _ => (hbound v i).1)
      have hu : load w (univ.biUnion X ∪ E) ≤ load w (univ.biUnion X) + load w E :=
        (le_add_of_nonneg_right (sum_nonneg (s:=univ.biUnion X ∩ E) (f:=w)
          (fun i _ => (hbound v i).1))).trans_eq (sum_union_inter (s₁:=univ.biUnion X) (s₂:=E) (f:=w))
      refine (hle.trans hu).trans ((add_le_add (htree v) ((hv v).le.trans hcst)).trans ?_)
      apply le_of_eq
      ring

#print axioms choose_paths
end
end Erdos585.Link
