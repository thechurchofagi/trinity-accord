/- Apache-2.0. Enumerate trails in a labelled uniform hypergraph.
   Each closing transition between different blocks costs at most c labels. -/
import LabelCycles

namespace Erdos585.Dense
open Finset
variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
  {b : V → V → V} {h q c : ℕ}

/-- A sequence of distinct labels from `a` to `z`, with label set `S`.
Vertices in the sequence may repeat. -/
inductive Trail (Y : Finset V) (N : V → Finset V) : V → V → Finset V → Prop where
  | nil (a : V) : Trail Y N a a ∅
  | cons {a x z y : V} {S : Finset V} (hy : y ∈ Y) (ha : a ∈ N y) (hx : x ∈ N y)
      (hnew : y ∉ S) (ht : Trail Y N x z S) : Trail Y N a z (insert y S)

/-- Retain only the endpoint and label set after a prescribed number of steps.
This enumeration may also include walks with repeated labels. -/
private def trailsAt (Y : Finset V) (N : V → Finset V) : ℕ → V → Finset (V × Finset V)
  | 0, a => {(a,∅)}
  | n+1, a => (labels Y N a).biUnion fun y => (N y).biUnion fun x =>
      (trailsAt Y N n x).image fun t => (t.1,insert y t.2)

private lemma Trail.enumerated {a z : V} {S : Finset V} (ht : Trail Y N a z S) :
    S ⊆ Y ∧ (z,S) ∈ trailsAt Y N S.card a := by
  induction ht with
  | nil a => simp [trailsAt]
  | @cons a x z y S hy ha hx hnew _ ih =>
    refine ⟨insert_subset_iff.mpr ⟨hy,ih.1⟩,?_⟩
    rw [card_insert_of_notMem hnew,trailsAt]
    exact mem_biUnion.mpr ⟨y,mem_filter.mpr ⟨hy,ha⟩,mem_biUnion.mpr
      ⟨x,hx,mem_image.mpr ⟨(z,S),ih.2,rfl⟩⟩⟩

private lemma trailsAt_card (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hr : ∀ x ∈ X, load Y N x = q) (n : ℕ) :
    ∀ a ∈ X, (trailsAt Y N n a).card ≤ (q*h)^n := by
  induction n with
  | zero => simp [trailsAt]
  | succ n ih =>
    intro a ha
    rw [trailsAt]
    apply (card_biUnion_le_card_mul _ _ (h * (q*h)^n) ?_).trans
    · rw [show (labels Y N a).card = q from hr a ha,pow_succ]
      exact le_of_eq (by ring)
    · intro y hy
      obtain ⟨hs,hsize⟩ := hu y (mem_filter.mp hy).1
      apply (card_biUnion_le_card_mul _ _ ((q*h)^n) ?_).trans
      · rw [hsize]
      · exact fun x hx => card_image_le.trans (ih x (hs hx))

/-- Count all forbidden label sets of size at most `g+1` by starting vertex,
number of steps, and closing label. Equal sets are charged only once. -/
theorem bad_trails (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hr : ∀ x ∈ X, load Y N x = q)
    (hc : ∀ y ∈ Y, ∀ a ∈ N y, ∀ z ∈ N y, b y a ≠ b y z →
      (Y.filter fun w => a ∈ N w ∧ z ∈ N w).card ≤ c)
    (g : ℕ) (p : ℝ) (hp : 0 ≤ p) :
    ∃ bad : Finset (Finset V), (∀ S ∈ bad, S ⊆ Y ∧ S.Nonempty) ∧
      (∀ y ∈ Y, ∀ a ∈ N y, ∀ z ∈ N y, b y a ≠ b y z →
        ∀ S, Trail Y N a z S → y ∉ S → S.card ≤ g → insert y S ∈ bad) ∧
      ∑ S ∈ bad, p^S.card ≤ (X.card:ℝ)*c*p*∑ i ∈ range (g+1), ((q:ℝ)*h*p)^i := by
  let close (a z : V) := Y.filter fun y => a ∈ N y ∧ z ∈ N y ∧ b y a ≠ b y z
  have hclose (a z : V) : (close a z).card ≤ c := by
    rcases (close a z).eq_empty_or_nonempty with he|⟨y,hy⟩
    · simp [he]
    obtain ⟨hy,ha,hz,hne⟩ := mem_filter.mp hy
    apply le_trans _ (hc y hy a ha z hz hne)
    apply card_le_card
    intro w hw
    obtain ⟨hw,ha',hz',_⟩ := mem_filter.mp hw
    exact mem_filter.mpr ⟨hw,ha',hz'⟩
  let finish (a : V) (t : V × Finset V) := (close a t.1).image fun y => insert y t.2
  let layer (i : ℕ) := (X.biUnion fun a => (trailsAt Y N i a).biUnion (finish a)) ∩
    Y.powersetCard (i+1)
  have hsize (i : ℕ) : (layer i).card ≤ X.card * ((q*h)^i*c) := by
    apply (card_le_card inter_subset_left).trans
    apply card_biUnion_le_card_mul
    intro a ha
    apply (card_biUnion_le_card_mul _ _ c (fun t _ => card_image_le.trans (hclose a t.1))).trans
    exact Nat.mul_le_mul_right c (trailsAt_card hu hr i a ha)
  have hs (i : ℕ) (S : Finset V) (hS : S ∈ layer i) : S ⊆ Y ∧ S.card = i+1 :=
    mem_powersetCard.mp (mem_inter.mp hS).2
  refine ⟨(range (g+1)).biUnion layer,?_,?_,?_⟩
  · intro S hS
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp hS
    obtain ⟨hsub,hcard⟩ := hs i S hi
    exact ⟨hsub,card_pos.mp (by rw [hcard]; omega)⟩
  · intro y hy a ha z hz hne S ht hnew hg
    obtain ⟨hsub,ht'⟩ := ht.enumerated
    refine mem_biUnion.mpr ⟨S.card,mem_range.mpr (by omega),mem_inter.mpr ⟨?_,?_⟩⟩
    · exact mem_biUnion.mpr ⟨a,(hu y hy).1 ha,mem_biUnion.mpr ⟨(z,S),ht',
        mem_image.mpr ⟨y,mem_filter.mpr ⟨hy,ha,hz,hne⟩,rfl⟩⟩⟩
    · exact mem_powersetCard.mpr ⟨insert_subset_iff.mpr ⟨hy,hsub⟩,card_insert_of_notMem hnew⟩
  · have hdis : (↑(range (g+1)) : Set ℕ).PairwiseDisjoint layer := by
      intro i _ j _ hij
      apply disjoint_left.mpr
      intro S hi hj
      exact hij (Nat.succ.inj ((hs i S hi).2.symm.trans (hs j S hj).2))
    rw [sum_biUnion hdis,mul_sum]
    apply sum_le_sum
    intro i _
    calc
      _ = (layer i).card * p^(i+1) := by
        rw [← nsmul_eq_mul,← sum_const]
        exact sum_congr rfl fun S hS => by rw [(hs i S hS).2]
      _ ≤ (↑(X.card * ((q*h)^i*c)) : ℝ) * p^(i+1) :=
        mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (hsize i)) (pow_nonneg hp _)
      _ = _ := by
        push_cast
        rw [pow_succ,mul_pow ((q:ℝ)*h) p]
        ring

#print axioms bad_trails
end Erdos585.Dense
