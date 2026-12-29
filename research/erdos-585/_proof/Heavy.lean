/- Apache-2.0. Bounding labels whose heavy-pair components are large.
   The construction uses closed subsets as names for components, and
   counts connected four-sets by adding one fresh vertex at a time. -/
import LabelCycles
import Bridge

namespace Erdos585.Dense
open Finset SimpleGraph

namespace Heavy

variable {V : Type*} [DecidableEq V]
  {G : SimpleGraph V} {X Y : Finset V} {N : V → Finset V} {h q r D : ℕ}

def near (X Y : Finset V) (N : V → Finset V) (r : ℕ) (x : V) : Finset V :=
  X.filter fun z => r ≤ load (labels Y N x) N z

lemma swap_load (Y : Finset V) (N : V → Finset V) (x z : V) :
    load (labels Y N x) N z = load (labels Y N z) N x := by
  simp only [load, labels, filter_filter, and_comm]

lemma degree_bound (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hl : ∀ x ∈ X, load Y N x ≤ q) (hr : 0 < r) (hD : q*h ≤ D*r)
    (x : V) (hx : x ∈ X) : #(near X Y N r x) ≤ D := by
  let T := near X Y N r x
  have he : ∑ z ∈ X, load (labels Y N x) N z = #(labels Y N x) * h :=
    load_total fun y hy => hn y (mem_filter.mp hy).1
  apply Nat.le_of_mul_le_mul_right _ hr
  calc
    #T * r = ∑ _ ∈ T, r := by rw [sum_const,smul_eq_mul]
    _ ≤ ∑ z ∈ T, load (labels Y N x) N z :=
      sum_le_sum fun _ hz => (mem_filter.mp hz).2
    _ ≤ ∑ z ∈ X, load (labels Y N x) N z :=
      sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun _ _ _ => Nat.zero_le _
    _ = _ := he
    _ ≤ _ := (Nat.mul_le_mul_right h (hl x hx)).trans hD

lemma four_cap (hG : ¬ K44 ⊑ G)
    (hn : ∀ y ∈ Y, ∀ x ∈ N y, G.Adj y x)
    (A : Finset V) (hA : A.card = 4) : #(Y.filter fun y => A ⊆ N y) ≤ 3 := by
  by_contra! ht
  obtain ⟨T,hT,hc⟩ := exists_subset_card_eq
    (show 4 ≤ #(Y.filter fun y => A ⊆ N y) by omega)
  apply hG
  refine completeBipartiteGraph_isContained_iff.mpr ⟨T,A,by simpa,by simpa,?_⟩
  intro v hv w hw
  obtain ⟨hy,hs⟩ := mem_filter.mp (hT hv)
  exact hn v hy w (hs hw)

variable {R : V → Finset V} {S : Finset V}

def grow (X : Finset V) (R : V → Finset V) : ℕ → Finset (Finset V)
  | 0 => X.image fun x => {x}
  | i+1 => (grow X R i).biUnion fun A =>
      ((A.biUnion R) \ A).image fun z => insert z A

lemma grow_info (hR : ∀ x ∈ X, R x ⊆ X)
    {k : ℕ} {A : Finset V} (ha : A ∈ grow X R k) : A ⊆ X ∧ A.card = k+1 := by
  induction k generalizing A with
  | zero =>
    rw [grow] at ha
    obtain ⟨x,hx,rfl⟩ := mem_image.mp ha
    exact ⟨singleton_subset_iff.mpr hx,card_singleton _⟩
  | succ k ih =>
    rw [grow] at ha
    obtain ⟨B,hb,ha⟩ := mem_biUnion.mp ha
    obtain ⟨z,hz,rfl⟩ := mem_image.mp ha
    obtain ⟨hs,hc⟩ := ih hb
    obtain ⟨hz',hne⟩ := mem_sdiff.mp hz
    obtain ⟨x,hx,hr⟩ := mem_biUnion.mp hz'
    exact ⟨insert_subset (hR x (hs hx) hr) hs, by rw [card_insert_of_notMem hne,hc]⟩

lemma grow_bound (hR : ∀ x ∈ X, R x ⊆ X) (hD : ∀ x ∈ X, #(R x) ≤ D)
    (k : ℕ) (hk : k ≤ 3) : #(grow X R k) ≤ X.card*(4*D)^k := by
  induction k with
  | zero => simpa [grow] using (card_image_le (s := X) (f := fun x => ({x} : Finset V)))
  | succ k ih =>
    rw [grow,pow_succ,← mul_assoc]
    apply le_trans _ (Nat.mul_le_mul_right _ (ih (by omega)))
    apply card_biUnion_le_card_mul
    intro A ha
    obtain ⟨hs,hc⟩ := grow_info hR ha
    apply card_image_le.trans
    apply (card_le_card sdiff_subset).trans
    exact (card_biUnion_le_card_mul A R D (fun x hx => hD x (hs hx))).trans
      (Nat.mul_le_mul_right _ (by omega))

/-- A set of names for the vertices in S. Adjacent vertices have the
same name and no name can straddle a closed subset. -/
def key (R : V → Finset V) (S : Finset V) (x : V) (A : Finset V) : Prop :=
  (∀ u ∈ A, ∀ v ∈ R u, v ∈ S → v ∈ A) ∧ x ∈ A

omit [DecidableEq V] in
noncomputable def name (R : V → Finset V) (S : Finset V) (x : V) : V :=
  Classical.choose (show ∃ y, key R S y = key R S x from ⟨x,rfl⟩)

omit [DecidableEq V] in
lemma name_iff {x z : V} : name R S x = name R S z ↔ key R S x = key R S z := by
  have h (i : V) : key R S (name R S i) = key R S i :=
    Classical.choose_spec (show ∃ y, key R S y = key R S i from ⟨i,rfl⟩)
  constructor
  · intro he
    exact (h x).symm.trans ((congrArg (key R S) he).trans (h z))
  · intro he
    unfold name
    congr 1
    rw [he]

omit [DecidableEq V] in
lemma adjacent {x z : V} (hx : x ∈ S) (hz : z ∈ S) (h₁ : z ∈ R x) (h₂ : x ∈ R z) :
    name R S x = name R S z := by
  apply name_iff.mpr
  funext A
  exact propext ⟨fun h => ⟨h.1,h.1 x h.2 z h₁ hz⟩,
    fun h => ⟨h.1,h.1 z h.2 x h₂ hx⟩⟩

lemma grow_in (hR : ∀ x ∈ X, R x ⊆ X) (hs : S ⊆ X) (j : V)
    (hc : 4 ≤ #(S.filter fun x => name R S x = j)) :
    ∃ A ∈ grow X R 3, A ⊆ S := by
  let T := S.filter fun x => name R S x = j
  obtain ⟨x,hx⟩ := Finset.card_pos.mp (show 0 < T.card from lt_of_lt_of_le (by decide) hc)
  have hxS := (mem_filter.mp hx).1
  suffices ∀ k ≤ 3, ∃ A ∈ grow X R k, A ⊆ S ∧ x ∈ A by
    obtain ⟨A,hA,hS,_⟩ := this 3 le_rfl
    exact ⟨A,hA,hS⟩
  intro k hk
  induction k with
  | zero =>
    rw [grow]
    exact ⟨{x}, mem_image.mpr ⟨x,hs hxS,rfl⟩, singleton_subset_iff.mpr hxS,mem_singleton_self _⟩
  | succ k ih =>
    obtain ⟨A,hA,hAS,hxA⟩ := ih (by omega)
    have hsize := (grow_info hR hA).2
    have hu : ¬ ∀ u ∈ A, ∀ v ∈ R u, v ∈ S → v ∈ A := by
      intro closed
      have hkey : key R S x A := ⟨closed,hxA⟩
      have hT : T ⊆ A := by
        intro z hz
        have he := name_iff.mp (((mem_filter.mp hx).2).trans ((mem_filter.mp hz).2.symm))
        rw [he] at hkey
        exact hkey.2
      have hlt : 4 ≤ A.card := hc.trans (card_le_card hT)
      omega
    push Not at hu
    obtain ⟨u,hu,v,hv,hvS,hvA⟩ := hu
    rw [grow]
    refine ⟨insert v A,mem_biUnion.mpr ⟨A,hA,mem_image.mpr ⟨v,?_,rfl⟩⟩,
      insert_subset hvS hAS,mem_insert_of_mem hxA⟩
    exact mem_sdiff.mpr ⟨mem_biUnion.mpr ⟨u,hu,hv⟩,hvA⟩

end Heavy
open Heavy

variable {V : Type*} [DecidableEq V]
  {G : SimpleGraph V} {X Y : Finset V} {N : V → Finset V} {h q r D : ℕ}

theorem heavy_blocks (hG : ¬ K44 ⊑ G)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x)
    (hl : ∀ x ∈ X, load Y N x ≤ q) (hr : 0 < r) (hD : q*h ≤ D*r) :
    ∃ (b : V → V → V) (bad : Finset V), bad ⊆ Y ∧ bad.card ≤ X.card*3*(4*D)^3 ∧
      (∀ y ∈ Y, y ∉ bad → ∀ j, #((N y).filter fun x => b y x = j) ≤ 4) ∧
      ∀ y ∈ Y, ∀ x ∈ N y, ∀ z ∈ N y, b y x ≠ b y z →
        #((labels Y N x).filter fun j => z ∈ N j) ≤ r := by
  let R := near X Y N r
  have hs : ∀ x ∈ X, R x ⊆ X := fun _ _ => filter_subset _ _
  have hb : ∀ x ∈ X, (R x).card ≤ D := Heavy.degree_bound
    (fun y hy => ⟨(hn y hy).1,(hn y hy).2.1⟩) hl hr hD
  let bad := (grow X R 3).biUnion fun A => Y.filter fun y => A ⊆ N y
  have hbad : bad.card ≤ X.card*3*(4*D)^3 := by
    have h₁ : bad.card ≤ #(grow X R 3)*3 := card_biUnion_le_card_mul _ _ _ fun A hA =>
      four_cap hG (fun y hy => (hn y hy).2.2) A (grow_info hs hA).2
    rw [mul_right_comm X.card]
    exact h₁.trans (Nat.mul_le_mul_right _ (grow_bound hs hb _ le_rfl))
  refine ⟨fun y => name R (N y),bad,?_,hbad,?_,?_⟩
  · intro y hy
    obtain ⟨_,_,hmem⟩ := mem_biUnion.mp hy
    exact (mem_filter.mp hmem).1
  · intro y hy hgood j
    by_contra! hbig
    obtain ⟨A,hA,hS⟩ := grow_in hs (hn y hy).1 j (le_of_lt hbig)
    exact hgood (mem_biUnion.mpr ⟨A,hA,mem_filter.mpr ⟨hy,hS⟩⟩)
  · intro y hy x hx z hz hne
    by_contra! hbig
    apply hne
    apply adjacent hx hz
    · exact mem_filter.mpr ⟨(hn y hy).1 hz,le_of_lt hbig⟩
    · apply mem_filter.mpr
      refine ⟨(hn y hy).1 hx,?_⟩
      rw [swap_load]
      exact le_of_lt hbig

#print axioms heavy_blocks
end Erdos585.Dense
