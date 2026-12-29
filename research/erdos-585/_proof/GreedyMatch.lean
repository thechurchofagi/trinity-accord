/- Apache-2.0. Greedy matching count for the labelled neighbourhoods
   of Wang and Yu, §3. Each matching is a set of distinct labels. -/
import DenseBands

open Finset
namespace Erdos585.Dense

variable {V : Type*} [DecidableEq V] {X Y m : Finset V} {N : V → Finset V}
  {h D l k : ℕ}

/-- All k-matchings, indexed by labels even when two neighbourhoods coincide. -/
def matchings (Y : Finset V) (N : V → Finset V) (h k : ℕ) : Finset (Finset V) :=
  (Y.powersetCard k).filter fun m =>
    (m.biUnion N).card = h*k ∧ ∀ x ∈ m.biUnion N, load m N x = 1

lemma mem_matchings : m ∈ matchings Y N h k ↔
    m ⊆ Y ∧ m.card = k ∧ (m.biUnion N).card = h*k ∧
      ∀ x ∈ m.biUnion N, load m N x = 1 := by
  simp only [matchings,mem_filter,mem_powersetCard,and_assoc]

private lemma covered_subset (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hm : m ⊆ Y) : m.biUnion N ⊆ X :=
  biUnion_subset_iff_forall_subset.mpr (fun y hy => (hu y (hm hy)).1)

/-- Exclude all labels that meet a vertex already covered by m. -/
private def availableLabels (Y : Finset V) (N : V → Finset V) (m : Finset V) :=
  Y \ (m.biUnion N).biUnion (fun x => Y.filter (fun y => x ∈ N y))

private lemma available_count (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hd : ∀ x ∈ X, load Y N x ≤ D) (hb : 2*(l-1)*h*D ≤ Y.card)
    (hk : k < l) (hm : m ∈ matchings Y N h k) :
    Y.card ≤ 2 * (availableLabels Y N m).card := by
  obtain ⟨hsub,_,hcard,_⟩ := mem_matchings.mp hm
  let T := (m.biUnion N).biUnion (fun x => Y.filter (fun y => x ∈ N y))
  have ht : T.card ≤ (l-1) * h * D := by
    calc
      _ ≤ ∑ x ∈ m.biUnion N, load Y N x := card_biUnion_le
      _ ≤ (m.biUnion N).card * D := sum_le_card_nsmul _ _ _
        (fun x hx => hd x (covered_subset hu hsub hx))
      _ ≤ _ := by
        rw [hcard, Nat.mul_comm h]
        exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (by omega))
  have he : Y.card ≤ (availableLabels Y N m).card + T.card := card_le_card_sdiff_add_card
  rw [Nat.mul_assoc 2 (l-1), Nat.mul_assoc 2] at hb
  omega

private lemma extend_matching (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hh : 0 < h) (hm : m ∈ matchings Y N h k) {y : V} (hy : y ∈ availableLabels Y N m) :
    y ∉ m ∧ insert y m ∈ matchings Y N h (k+1) := by
  obtain ⟨hsub,hk,hcard,hload⟩ := mem_matchings.mp hm
  obtain ⟨hy',hf⟩ := mem_sdiff.mp hy
  have hd : Disjoint (N y) (m.biUnion N) := by
    refine disjoint_left.mpr ?_
    intro x hx hx'
    exact hf (mem_biUnion.mpr ⟨x,hx',mem_filter.mpr ⟨hy',hx⟩⟩)
  have hnew : y ∉ m := by
    intro hym
    obtain ⟨x,hx⟩ := card_pos.mp (hh.trans_eq (hu y hy').2.symm)
    exact disjoint_left.mp hd hx (mem_biUnion.mpr ⟨y,hym,hx⟩)
  refine ⟨hnew,mem_matchings.mpr ⟨insert_subset_iff.mpr ⟨hy',hsub⟩,
    by rw [card_insert_of_notMem hnew,hk],?_,?_⟩⟩
  · rw [biUnion_insert, card_union_of_disjoint hd, (hu y hy').2,hcard,Nat.mul_succ,
      Nat.add_comm]
  · intro x hx
    rw [biUnion_insert] at hx
    rw [load,filter_insert]
    by_cases hxy : x ∈ N y
    · have hzero : (m.filter (fun z => x ∈ N z)) = ∅ := by
        apply filter_eq_empty_iff.mpr
        intro z hz hxz
        exact disjoint_left.mp hd hxy (mem_biUnion.mpr ⟨z,hz,hxz⟩)
      rw [ite_eq_left hxy,hzero,card_insert_of_notMem (notMem_empty _),card_empty]
    · rw [ite_eq_right hxy]
      exact hload x ((mem_union.mp hx).resolve_left hxy)

/-- Inserting y and remembering the last label y is injective. There are
    k+1 possibilities for that last label in each resulting matching. -/
private lemma count_extensions (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hh : 0 < h) (k : ℕ) :
    (∑ m ∈ matchings Y N h k, (availableLabels Y N m).card) ≤
      (matchings Y N h (k+1)).card * (k+1) := by
  let A := (matchings Y N h k).sigma (availableLabels Y N)
  let B := (matchings Y N h (k+1)).sigma (fun m => m)
  let f (p : Σ _ : Finset V, V) : Σ _ : Finset V, V := ⟨insert p.2 p.1,p.2⟩
  have image : Set.MapsTo f ↑A ↑B := by
    intro p hp
    obtain ⟨hm,hy⟩ := mem_sigma.mp hp
    exact mem_sigma.mpr ⟨(extend_matching hu hh hm hy).2,mem_insert_self _ _⟩
  have inj : Set.InjOn f ↑A := by
    rintro ⟨m,y⟩ hm ⟨n,z⟩ hn heq
    obtain ⟨hm,hy⟩ := mem_sigma.mp hm
    obtain ⟨hn,hz⟩ := mem_sigma.mp hn
    have eq : y = z := congrArg (fun p : Σ _ : Finset V, V => p.2) heq
    subst z
    have he : insert y m = insert y n := congrArg Sigma.fst heq
    have he' := congrArg (fun T : Finset V => T.erase y) he
    rw [erase_insert (extend_matching hu hh hm hy).1,
      erase_insert (extend_matching hu hh hn hz).1] at he'
    change m = n at he'
    rw [he']
  have hc := card_le_card_of_injOn f image inj
  unfold A B at hc
  rw [card_sigma,card_sigma] at hc
  exact hc.trans_eq (sum_const_nat fun m hm => (mem_matchings.mp hm).2.1)

/-- An unordered k-matching can result from at most k! orders of insertion. -/
theorem greedy_count (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hd : ∀ x ∈ X, load Y N x ≤ D) (hh : 0 < h)
    (hb : 2*(l-1)*h*D ≤ Y.card) (hk : k ≤ l) :
    Y.card ^ k ≤ 2^k * k.factorial * (matchings Y N h k).card := by
  induction k with
  | zero =>
    have h0 : (∅ : Finset V) ∈ matchings Y N h 0 := by simp [mem_matchings]
    simpa using (show 1 ≤ (matchings Y N h 0).card from card_pos.mpr ⟨_,h0⟩)
  | succ k ih =>
    have step : (matchings Y N h k).card * Y.card ≤
        2 * ((matchings Y N h (k+1)).card * (k+1)) := by
      calc
        _ = ∑ _ ∈ matchings Y N h k, Y.card := by rw [sum_const,smul_eq_mul]
        _ ≤ ∑ m ∈ matchings Y N h k, 2 * (availableLabels Y N m).card :=
          sum_le_sum fun m hm => available_count hu hd hb hk hm
        _ ≤ _ := by
          rw [← mul_sum]
          exact Nat.mul_le_mul_left _ (count_extensions hu hh k)
    rw [Nat.pow_succ, Nat.pow_succ, Nat.factorial_succ]
    refine (Nat.mul_le_mul_right _ (ih (by omega))).trans ?_
    rw [Nat.mul_assoc (2 ^ k * k.factorial)]
    exact (Nat.mul_le_mul_left _ step).trans_eq (by ac_rfl)

/-- Pigeonhole by covered vertex set. The labels of each matching remain
    distinct, and each vertex of the common support is covered exactly once. -/
theorem greedy_match (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hd : ∀ x ∈ X, load Y N x ≤ D) (hl : 0 < l) (hh : 0 < h) (hY : Y.Nonempty)
    (hb : 2*(l-1)*h*D ≤ Y.card) :
    ∃ (S : Finset V) (M : Finset (Finset V)), S ⊆ X ∧ S.card = h*l ∧
      (∀ m ∈ M, m ⊆ Y ∧ m.card = l ∧ m.biUnion N = S ∧ ∀ x ∈ S, load m N x = 1) ∧
      Y.card ^ l ≤ (2*l)^l * X.card.choose (h*l) * M.card := by
  let F := matchings Y N h l
  let P := X.powersetCard (h*l)
  let fiber (S : Finset V) := F.filter fun m => m.biUnion N = S
  have count : Y.card ^ l ≤ (2*l)^l * F.card := by
    have hc := greedy_count hu hd hh hb (Nat.sub_add_cancel hl).le
    rw [Nat.sub_add_cancel hl] at hc
    refine hc.trans ?_
    rw [Nat.mul_pow]
    exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (Nat.factorial_le_pow _))
  have hmaps : Set.MapsTo (fun m : Finset V => m.biUnion N) ↑F ↑P := by
    intro m hm
    obtain ⟨hs,_,hc,_⟩ := mem_matchings.mp hm
    exact mem_powersetCard.mpr ⟨covered_subset hu hs,hc⟩
  have hsize : F.card = ∑ S ∈ P, (fiber S).card := card_eq_sum_card_fiberwise hmaps
  have hpos : 0 < F.card := Nat.pos_of_mul_pos_left ((Nat.pow_pos (card_pos.mpr hY)).trans_le count)
  obtain ⟨m,hm⟩ := card_pos.mp hpos
  have hp : P.Nonempty := ⟨_,hmaps hm⟩
  obtain ⟨S,hS,hmax⟩ := exists_max_image P (fun s => (fiber s).card) hp
  obtain ⟨hs,hc⟩ := mem_powersetCard.mp hS
  refine ⟨S,fiber S,hs,hc,?_,?_⟩
  · intro n hn
    obtain ⟨hn,he⟩ := mem_filter.mp hn
    obtain ⟨hy,hlen,_,hload⟩ := mem_matchings.mp hn
    rw [he] at hload
    exact ⟨hy,hlen,he,hload⟩
  · have hsum : F.card ≤ P.card * (fiber S).card := by
      rw [hsize]
      exact sum_le_card_nsmul P _ _ hmax
    rw [Nat.mul_assoc, ← card_powersetCard]
    exact count.trans (Nat.mul_le_mul_left _ hsum)

#print axioms greedy_count
#print axioms greedy_match
end Erdos585.Dense
