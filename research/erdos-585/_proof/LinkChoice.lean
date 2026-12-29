/- Apache-2.0. Selection of pairwise disjoint interiors with a common
   bound for every monitor, by a finite induction in arbitrary order. -/
import LinkPotential
namespace Erdos585.Link
open Finset
noncomputable section
variable {V K Ω I : Type} [DecidableEq V]
   {b a : ℝ} {tests : Finset K}
variable [DecidableEq I] {U : Finset I} {w : K → V → ℝ} {m : I → K → ℝ}
  {A : I → Finset Ω} {p : I → Ω → ℝ} {Y : I → Ω → Finset V}


def offset (Y : Finset V) (S : Finset I) (w : K → V → ℝ) (m : I → K → ℝ) (k : K) :=
  load (w k) Y - 4 * ∑ i ∈ S, m i k

theorem disjoint_choice [Nonempty Ω] (hb : 0 < b)
    (ha : (tests.card:ℝ) < Real.exp (a/b))
    (hp : ∀ i ∈ U, ∀ x ∈ A i, 0 ≤ p i x)
    (hb' : ∀ i ∈ U, ∀ k ∈ tests, ∀ x ∈ A i, 0 ≤ load (w k) (Y i x) ∧ load (w k) (Y i x) ≤ b)
    (hm : ∀ i ∈ U, ∀ k ∈ tests, 0 ≤ m i k ∧
       (∑ x ∈ A i, p i x * load (w k) (Y i x)) ≤ m i k)
    (hpass : ∀ i ∈ U, ∀ D : Finset V, (∀ k ∈ tests, load (w k) D < a + 4 * ∑ j ∈ U, m j k) →
      (1:ℝ)/2 ≤ ∑ x ∈ (A i).filter (fun x => Disjoint (Y i x) D), p i x) :
    ∃ f : I → Ω, (∀ i ∈ U, f i ∈ A i) ∧
      (U : Set I).PairwiseDisjoint (fun i => Y i (f i)) ∧
      ∀ k ∈ tests, load (w k) (U.biUnion fun i => Y i (f i)) < a + 4 * ∑ j ∈ U, m j k := by
  classical
  have valid {S : Finset I} {D : Finset V} (hs : S ⊆ U)
      (h : potential tests b (offset D S w m) ≤ tests.card) (k) (hk : k ∈ tests) :
      load (w k) D < a + 4 * ∑ j ∈ U, m j k := by
    have he := potential_test hb h ha hk
    unfold offset at he
    have hh := sum_le_sum_of_subset_of_nonneg (f:=fun i => m i k) hs
      (fun i hi _ => (hm i hi k hk).1)
    linarith only [he,hh]
  suffices z : ∀ S ⊆ U, ∃ f : I → Ω, (∀ i ∈ S, f i ∈ A i) ∧
      (S : Set I).PairwiseDisjoint (fun i => Y i (f i)) ∧
      potential tests b (offset (S.biUnion fun i => Y i (f i)) S w m) ≤ tests.card by
    obtain ⟨f,hf,hd,hv⟩ := z U Subset.rfl
    exact ⟨f,hf,hd,valid Subset.rfl hv⟩
  intro S
  induction S using Finset.induction_on with
  | empty =>
    intro _
    refine ⟨fun _ => Classical.arbitrary Ω,?_⟩
    simp [potential,offset,load]
  | @insert i S hi ih =>
    intro hsub
    have hi' := hsub (mem_insert_self i S)
    have hsu := (subset_insert i S).trans hsub
    obtain ⟨f,hf,hd,hv⟩ := ih hsu
    let D := S.biUnion fun j => Y j (f j)
    let B := (A i).filter (fun x => Disjoint (Y i x) D)
    have hacc := hpass i hi' D (valid hsu hv)
    have he (k) (hk : k ∈ tests) : 0 ≤ m i k ∧
        (∑ x ∈ B, p i x * load (w k) (Y i x)) ≤ m i k :=
      ⟨(hm i hi' k hk).1,(sum_le_sum_of_subset_of_nonneg (filter_subset _ _)
        (fun x hx _ => mul_nonneg (hp i hi' x hx) (hb' i hi' k hk x hx).1)).trans
          (hm i hi' k hk).2⟩
    obtain ⟨x,hx,hv'⟩ := select_step hb (offset D S w m) (m i)
      (fun x k => load (w k) (Y i x)) B (p i) (fun x hx => hp i hi' x (mem_filter.mp hx).1)
      hacc (fun k hk x hx => hb' i hi' k hk x (mem_filter.mp hx).1) he
    have hdis : Disjoint (Y i x) D := (mem_filter.mp hx).2
    let g := Function.update f i x
    have hgi : g i = x := Function.update_self .. 
    have hgs (j : I) (hj : j ∈ S) : g j = f j :=
      Function.update_of_ne (ne_of_mem_of_not_mem hj hi) ..
    refine ⟨g,?_,?_,?_⟩
    · intro j hj
      rcases mem_insert.mp hj with rfl|hj
      · rw [hgi];exact (mem_filter.mp hx).1
      · rw [hgs j hj];exact hf j hj
    · intro j hj0 k hk0 hne
      change Disjoint (Y j (g j)) (Y k (g k))
      rcases mem_insert.mp hj0 with rfl|hj <;> rcases mem_insert.mp hk0 with rfl|hk
      · exact (hne rfl).elim
      · rw [hgi,hgs k hk]
        exact hdis.mono_right (subset_biUnion_of_mem (fun j => Y j (f j)) hk)
      · rw [hgi,hgs j hj]
        exact (hdis.mono_right (subset_biUnion_of_mem (fun j => Y j (f j)) hj)).symm
      · rw [hgs j hj,hgs k hk]
        exact hd hj hk hne
    · have hd' : S.biUnion (fun j => Y j (g j)) = D :=
        biUnion_congr rfl (fun j hj => by rw [hgs j hj])
      rw [biUnion_insert,hgi,hd']
      refine le_trans (le_of_eq ?_) (hv'.trans hv)
      congr 1
      funext k
      unfold offset load
      rw [sum_union hdis,sum_insert hi]
      ring

#print axioms disjoint_choice
end
end Erdos585.Link
