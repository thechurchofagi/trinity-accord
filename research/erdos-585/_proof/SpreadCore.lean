/- Apache-2.0. Reduction from sunflowers to disjoint members of
   a family with bounded relative frequencies. -/
import RegularPetals
import Diffuse

open Finset
namespace Erdos585.Dense

variable {V : Type*} [DecidableEq V] {M : Finset (Finset V)} {l r q : ℕ}

/-- Choose K to maximize the number of sets containing K times r^|K|.
    Every nonempty residual condition then has the required frequency.
    Strictness of the input bound excludes a residual set of size zero. -/
theorem diffuse_core (hr : 0 < r) (hm : ∀ A ∈ M, A.card = l) (hbig : r^l < M.card) :
    ∃ (K : Finset V) (J : Finset (Finset V)), J ⊆ M ∧ J.Nonempty ∧
      (∀ A ∈ J, K ⊆ A ∧ (A \ K).Nonempty ∧ (A \ K).card ≤ l) ∧
      Diffuse J (fun A => A \ K) r := by
  let T := M.biUnion id
  let family (B : Finset V) := M.filter (fun A => B ⊆ A)
  let score (B : Finset V) := (family B).card * r^B.card
  obtain ⟨K,_,hmax⟩ := exists_max_image T.powerset score ⟨∅,empty_mem_powerset _⟩
  let J := family K
  have hscore : r^l < J.card * r^K.card := by
    have he : score ∅ = M.card := by simp [score,family]
    exact hbig.trans_le (he.symm.trans_le (hmax ∅ (empty_mem_powerset _)))
  have member (A : Finset V) (ha : A ∈ J) : A ∈ M ∧ K ⊆ A := mem_filter.mp ha
  have hne : J.Nonempty :=
    card_pos.mp (Nat.pos_of_mul_pos_right ((Nat.pow_pos hr).trans hscore))
  refine ⟨K,J,filter_subset _ _,hne,?_,?_⟩
  · intro A ha
    obtain ⟨ha',hk⟩ := member A ha
    refine ⟨hk,sdiff_nonempty.mpr ?_,(card_le_card sdiff_subset).trans_eq (hm A ha')⟩
    intro hsub
    have he : K = A := Subset.antisymm hk hsub
    have hcard : K.card = l := (congrArg Finset.card he).trans (hm A ha')
    have heq (B : Finset V) (hb : B ∈ J) : K = B := by
      obtain ⟨hb',hkb⟩ := member B hb
      exact eq_of_subset_of_card_le hkb ((hm B hb').trans hcard.symm).le
    have hone : J.card ≤ 1 := card_le_one_iff.mpr
      (fun ha hb => (heq _ ha).symm.trans (heq _ hb))
    rw [hcard] at hscore
    exact hscore.not_ge ((Nat.mul_le_mul_right _ hone).trans_eq (Nat.one_mul _))
  · intro B
    let H := J.filter (fun A => B ⊆ A \ K)
    change H.card * r^B.card ≤ J.card
    rcases eq_empty_or_nonempty H with he | ⟨A,ha⟩
    · simp [he]
    have ext (C : Finset V) (hc : C ∈ H) : C ∈ M ∧ B ∪ K ⊆ C := by
      obtain ⟨hc',hb⟩ := mem_filter.mp hc
      obtain ⟨hm',hk⟩ := member C hc'
      exact ⟨hm',union_subset (hb.trans sdiff_subset) hk⟩
    have hdis : Disjoint B K := by
      exact disjoint_left.mpr (fun _ h => (mem_sdiff.mp ((mem_filter.mp ha).2 h)).2)
    have hsub : H ⊆ family (B ∪ K) := fun C hc => mem_filter.mpr (ext C hc)
    obtain ⟨ha',he⟩ := ext A ha
    have ht : B ∪ K ⊆ T := fun _ hx => mem_biUnion.mpr ⟨A,ha',he hx⟩
    have h := hmax (B ∪ K) (mem_powerset.mpr ht)
    unfold score at h
    rw [card_union_of_disjoint hdis,Nat.pow_add] at h
    apply Nat.le_of_mul_le_mul_right _ (Nat.pow_pos (n := K.card) hr)
    rw [Nat.mul_assoc]
    exact (Nat.mul_le_mul_right _ (card_le_card hsub)).trans h

/-- Disjoint nonempty petals give distinct members of M whose pairwise
    intersections are exactly K. -/
theorem core_flower (hr : 0 < r) (hm : ∀ A ∈ M, A.card = l) (hbig : r^l < M.card)
    (hdis : ∀ (J : Finset (Finset V)) (F : Finset V → Finset V), J.Nonempty →
      (∀ i ∈ J, (F i).Nonempty ∧ (F i).card ≤ l) → Diffuse J F r →
      ∃ f : Fin q → Finset V, (∀ i, f i ∈ J) ∧
        ∀ i j, i ≠ j → Disjoint (F (f i)) (F (f j))) : Flower M q := by
  obtain ⟨K,J,hsub,hne,hm',hd⟩ := diffuse_core hr hm hbig
  obtain ⟨f,hf,hpair⟩ := hdis J (fun A => A \ K) hne (fun A ha => (hm' A ha).2) hd
  have hinj : Function.Injective f := by
    intro i j he
    by_contra hne'
    obtain ⟨x,hx⟩ := (hm' _ (hf i)).2.1
    exact disjoint_left.mp (hpair i j hne') hx (he ▸ hx)
  refine ⟨univ.image f,K,?_,by rw [card_image_of_injective _ hinj,card_fin],?_⟩
  · intro A ha
    obtain ⟨i,_,rfl⟩ := mem_image.mp ha
    exact hsub (hf i)
  · intro A ha B hb hne'
    obtain ⟨i,_,rfl⟩ := mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := mem_image.mp hb
    have hij : i ≠ j := fun h => hne' (congrArg f h)
    refine Subset.antisymm ?_ (subset_inter (hm' _ (hf i)).1 (hm' _ (hf j)).1)
    intro x hx
    obtain ⟨hi,hj⟩ := mem_inter.mp hx
    by_contra hk
    exact disjoint_left.mp (hpair i j hij) (mem_sdiff.mpr ⟨hi,hk⟩) (mem_sdiff.mpr ⟨hj,hk⟩)

#print axioms diffuse_core
#print axioms core_flower
end Erdos585.Dense
