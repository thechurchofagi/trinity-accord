/- Apache-2.0. Ambient diagonal tests including the edges leaving the current sample. -/
import PickJoint
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

variable {V I : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
  {H : SimpleGraph V} [DecidableRel H.Adj] {A : Finset V} {D : ℝ} {n : ℕ}

def mask (l : Fin 3) (S : Finset V) (u v : V) : ℝ :=
  if l = 0 then bit S u + bit S v else bit S u * bit S v

def mat (x y : I → V) (l : Fin 3) (S : Finset V) : Matrix I I ℝ :=
  diagonal fun z => mask l S (x z) (y z)

def radius (D : ℝ) := ⌈16/D^(-(1:ℝ)/16)⌉₊+1
def space (D : ℝ) := (⌈D^4⌉₊+1)^radius D
def fan (D : ℝ) (n : ℕ) := (space D + space D * ⌈D^2⌉₊)^2 + (space D + space D)*n

def guard (G : SimpleGraph ↥A) [DecidableRel G.Adj] (D : ℝ) (N : V → Finset ↥A)
    (X : Finset ↥A) : Finset V :=
  (X ∪ Extra.patch G D N X).image Subtype.val

omit [Fintype V] in
lemma lift_bit (S : Finset ↥A) (i : ↥A) :
    bit (S.image Subtype.val) i.val = bit S i := by
  simp [bit]

lemma guard_bound (G : SimpleGraph ↥A) [DecidableRel G.Adj] (N : V → Finset ↥A)
    (X S : Finset ↥A) (h : ∀ i, i ∉ Extra.patch G D N X → bit S i = bit X i) :
    S.image Subtype.val ⊆ guard G D N X := by
  apply image_mono
  intro i hi
  by_cases a : i ∈ Extra.patch G D N X
  · exact mem_union_right _ a
  apply mem_union_left
  by_contra b
  have t := h i a
  simp [bit,hi,b] at t

lemma mask_local (G : SimpleGraph ↥A) [DecidableRel G.Adj] (N : V → Finset ↥A)
    (hd : 2^2000 ≤ D) (hg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (hr : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hc : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (hH : ∀ v, (H.degree v:ℝ) ≤ D^2)
    (x y : I → V) (he : ∀ z, H.Adj (x z) (y z)) (hi : Function.Injective (fun z => (x z,y z)))
    (X : ((↥A × Fin n) → Bool) → Finset ↥A)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v) :
    ∃ Q : ↥A × Fin n → Finset I, (∀ j, (Q j).card ≤ fan D n) ∧
      ∀ l, LocalMatrix (fun w => mat x y l (guard G D N (X w))) Q (fan D n) 32 := by
  let M := Extra.coGraph G N
  let P (v : V) := if h : v ∈ A then ball M ⟨v,h⟩ (radius D) else ∅
  let Q (j : ↥A × Fin n) := univ.filter fun z => j.1 ∈ P (x z) ∪ P (y z)
  have hcap (i) : #(ball M i (radius D)) ≤ space D :=
    zone_ball_cap M _ (Extra.co_bound G hd hg N hr hc) i _
  have hp (v) : #(P v) ≤ space D := by
    unfold P
    split
    · exact hcap _
    · simp
  have hmem (u : V) (i : ↥A) (ha : i ∈ P u) :
      u ∈ (ball M i (radius D)).image Subtype.val := by
    unfold P at ha
    split at ha
    · exact mem_image.mpr ⟨_,zone_ball_reverse ha,rfl⟩
    · simp at ha
  refine ⟨Q,?_,?_⟩
  · intro j
    let Y := (ball M j.1 (radius D)).image Subtype.val
    let Z := Y ∪ Y.biUnion (fun v => H.neighborFinset v)
    have hy : #Y ≤ space D := card_image_le.trans (hcap _)
    have hz : #Z ≤ space D + space D * ⌈D^2⌉₊ := by
      refine (card_union_le ..).trans (Nat.add_le_add hy ?_)
      refine (card_biUnion_le_card_mul _ _ ⌈D^2⌉₊ ?_).trans (Nat.mul_le_mul_right _ hy)
      intro v _
      rw [card_neighborFinset_eq_degree]
      exact Nat.cast_le (α:=ℝ) |>.mp ((hH v).trans (Nat.le_ceil _))
    have hxy (u v : V) (ha : H.Adj u v) (hb : j.1 ∈ P u) : u ∈ Z ∧ v ∈ Z :=
      ⟨mem_union_left _ (hmem u _ hb),mem_union_right _
        (mem_biUnion.mpr ⟨u,hmem u _ hb,(H.mem_neighborFinset _ _).mpr ha⟩)⟩
    have hsub : #(Q j) ≤ #(Z ×ˢ Z) := by
      apply card_le_card_of_injOn _ _ hi.injOn
      intro z h
      apply mem_product.mpr
      rcases mem_union.mp (mem_filter.mp h).2 with a|a
      · exact hxy _ _ (he z) a
      · exact (hxy _ _ (he z).symm a).symm
    rw [card_product] at hsub
    unfold fan
    rw [sq]
    exact hsub.trans ((Nat.mul_le_mul hz hz).trans (Nat.le_add_right ..))
  intro l
  refine ⟨fun _ => diagonal_transpose _,?_,?_,?_⟩
  · intro z
    have hu : (univ.filter fun j => z ∈ Q j) ⊆
        (P (x z) ∪ P (y z)) ×ˢ (univ : Finset (Fin n)) := fun j hj =>
      mem_product.mpr ⟨(mem_filter.mp (mem_filter.mp hj).2).2,mem_univ _⟩
    apply (card_le_card hu).trans
    rw [card_product,card_univ,Fintype.card_fin]
    exact (Nat.mul_le_mul_right n ((card_union_le ..).trans (Nat.add_le_add (hp _) (hp _)))).trans
      (Nat.le_add_left ..)
  · intro w j i z hz
    have ha : j.1 ∉ P (x z) ∪ P (y z) := fun h => hz (mem_filter.mpr ⟨mem_univ _,h⟩)
    have hb (u : V) (hu : j.1 ∉ P u) :
        bit (guard G D N (X (flipAt j w))) u = bit (guard G D N (X w)) u := by
      by_cases hh : u ∈ A
      · let v : ↥A := ⟨u,hh⟩
        have h' : j.1 ∉ ball M v (radius D) := by simpa [P,hh,v] using hu
        have heq (a) (h : a ∈ ball M v (radius D)) (b : Fin n) : flipAt j w (a,b) = w (a,b) := by
          have hne : (a,b) ≠ j := by rintro rfl; exact h' h
          exact ite_eq_right hne
        have hv : v ∈ ball M v (radius D) := by
          suffices ∀ k, v ∈ ball M v k from this _
          intro k
          induction k with
          | zero => simp [ball]
          | succ k ih => exact grow M _ _ ih
        have hv₁ := hx _ _ v (heq _ hv)
        have hv₂ := Extra.patch_local G D N X hx v _ _ heq
        unfold guard
        change bit _ v.val = bit _ v.val
        rw [lift_bit,lift_bit]
        have eq (B C : Finset ↥A) (t : bit B v = bit C v) : v ∈ B ↔ v ∈ C := by
          by_cases a : v ∈ B <;> by_cases b : v ∈ C <;> simp [bit,a,b] at t ⊢
        simp only [bit,mem_union,eq _ _ hv₁,eq _ _ hv₂]
      · have hf (S : Finset ↥A) : u ∉ S.image Subtype.val := by
          rintro h
          obtain ⟨a,_,rfl⟩ := mem_image.mp h
          exact hh a.property
        simp [guard,bit,hf]
    by_cases h : i = z
    · subst i
      simp only [mat,diagonal_apply_eq,mask,hb (x z) (fun t => ha (mem_union_left _ t)),
        hb (y z) (fun t => ha (mem_union_right _ t))]
    · simp [mat,diagonal_apply_ne _ h]
  · intro w z
    rw [sum_eq_single z (fun i _ hi => by rw [mat,diagonal_apply_ne _ hi,abs_zero])
      (by simp),mat,diagonal_apply_eq]
    unfold mask bit
    split_ifs <;> norm_num

#print axioms mask_local
end
end Erdos585.Pick

