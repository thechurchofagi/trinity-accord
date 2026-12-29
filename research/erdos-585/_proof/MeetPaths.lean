/- Apache-2.0. Selection with two conditioned half-bridges. -/
import MeetSupply
import GrowBranch

namespace Erdos585.Link
open Finset Switching Bands Coupling
noncomputable section
variable {V I F : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    [Fintype F] [Nonempty F] {H : SimpleGraph V} [DecidableRel H.Adj]
    {J B S : Finset V} [Nonempty ↥J] {P : Matrix ↥J ↥J ℝ}
    {C d T δ : ℝ} {u g k : ℕ} {x y : I → V}

def Connections (H : SimpleGraph V) [DecidableRel H.Adj] (x y : I → V) (B : Finset V)
    (u : ℕ) (T δ : ℝ) : Prop :=
    ∃ Q : ∀ i, H.Walk (x i) (y i),
      (∀ i, (Q i).IsPath ∧ Disjoint (interior (Q i)) B ∧ (interior (Q i)).Nonempty) ∧
      (Set.univ : Set I).PairwiseDisjoint (fun i => interior (Q i)) ∧
      ∀ v, load (W H v) (univ.biUnion fun i => interior (Q i)) ≤ δ ∧
        load ((W H ^ (100*u)) v) (univ.biUnion fun i => interior (Q i)) ≤ 1/T^10

set_option maxHeartbeats 800000 in
theorem meet_paths (a : Common.HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 0 < C)
    (hg : 2*(100*u)+2 ≤ g) (ht : 2 ≤ T) (hu : u = pairRadius d T)
    (hi : (Fintype.card I:ℝ) ≤ Real.exp T)
    (hS : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    (X : I → Finset V) (hzone : univ.biUnion X ⊆ zone H S u)
    (hX : (Set.univ : Set I).PairwiseDisjoint X) (hJ : ∀ i, Disjoint (X i) J)
    (hB : ∀ i, Disjoint (X i) B) (hJB : Disjoint J B)
    (hlocal : ∀ v, load (W H v) (univ.biUnion X ∪ J) ≤ δ)
    (h : Spread P k) (he : ∀ i j, 0 < P i j → i = j ∨ H.Adj i.val j.val)
    (hk : ((2*(k+1)+1:ℕ):ℝ) ≤ T^4) (hn : T^80 ≤ (Fintype.card F:ℝ))
    (f r : I → F → ↥J) (hf : Function.Injective (fun a : I × F => f a.1 a.2))
    (hr : Function.Injective (fun a : I × F => r a.1 a.2))
    (hne : ∀ i, x i ≠ y i) (hx : ∀ i, x i ∈ B) (hy : ∀ i, y i ∈ B)
    (hp : ∀ i j, ∃ p : H.Walk (x i) (f i j).val,
      ∀ v ∈ p.support, v=x i ∨ v=(f i j).val ∨ v∈X i)
    (hq : ∀ i j, ∃ p : H.Walk (y i) (r i j).val,
      ∀ v ∈ p.support, v=y i ∨ v=(r i j).val ∨ v∈X i) :
    Connections H x y B u T δ := by
  choose Q hQ using fun i => h.realize he (hne i) (hx i) (hy i) (hB i) hJB (hp i) (hq i)
  let A := fun i => live P k (f i) (r i)
  let p := fun i => chance P k (f i) (r i)
  let Y := fun i t => interior (Q i t) ∩ J
  have hs (i t) (ht' : t ∈ A i) :
      Y i t ⊆ (footprint (f i) (r i) t).image Subtype.val := by
    intro z hz
    obtain ⟨hz₁,hz₂⟩ := mem_inter.mp hz
    exact (mem_union.mp ((hQ i t ht').2.2 hz₁)).resolve_left
      (fun hz' => disjoint_left.mp (hJ i) hz' hz₂)
  refine disjoint_connections (A:=A) (p:=p) a hd hc hg ht hu hi Q X B J S hS hzone hX hJ
    ?_ (fun _ _ ht' => (mem_filter.mp ht').2.le) (fun i => h.prob _ _) ?_
    (fun v => (h.path_cost f r hf hr Y hs v).trans (grow_branch_cost hk hn)) hlocal
  · intro i t ht'
    obtain ⟨his,hno,hsub⟩ := hQ i t ht'
    have hsub' : interior (Q i t) ⊆ X i ∪ J := by
      apply hsub.trans
      refine union_subset_union Subset.rfl ?_
      intro v hv
      obtain ⟨z,_,rfl⟩ := mem_image.mp hv
      exact z.property
    exact ⟨his,(disjoint_union_left.mpr ⟨hB i,hJB⟩).mono_left hsub',hsub',hno⟩
  · intro i t ht'
    exact (Nat.cast_le.mpr ((card_le_card (hs i t ht')).trans
      (card_image_le.trans (live_card ht')))).trans hk

#print axioms meet_paths
end
end Erdos585.Link
