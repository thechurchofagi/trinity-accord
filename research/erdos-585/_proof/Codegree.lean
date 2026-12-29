/- Apache-2.0. A lower bound for the side length of any bad square. -/
import Rect
open Finset
namespace Erdos585.Energy
noncomputable section
variable {X Y I : Type*} [DecidableEq X] [DecidableEq Y]
  {F : Finset I} {x : I → X} {y : I → Y}
  {L : Finset X} {R : Finset Y} {a : ℝ}

def HasEdge (F : Finset I) (x : I → X) (y : I → Y) (u : X) (v : Y) : Prop :=
  ∃ i ∈ F, x i = u ∧ y i = v

def UniquePair (F : Finset I) (x : I → X) (y : I → Y) : Prop :=
  Set.InjOn (fun i => (x i, y i)) (F : Set I)

def Linear (F : Finset I) (x : I → X) (y : I → Y) : Prop :=
  ∀ u w v z, u ≠ w → HasEdge F x y u v → HasEdge F x y w v →
    HasEdge F x y u z → HasEdge F x y w z → v = z

def nb (F : Finset I) (x : I → X) (y : I → Y) (L : Finset X) (v : Y) :=
  (F.filter fun i => x i ∈ L ∧ y i = v).image x

lemma nb_iff {u : X} {v : Y} : u ∈ nb F x y L v ↔ u ∈ L ∧ HasEdge F x y u v := by
  simp only [nb,mem_image,mem_filter,HasEdge]
  constructor
  · rintro ⟨i,⟨hi,hl,hv⟩,rfl⟩
    exact ⟨hl,i,hi,rfl,hv⟩
  · rintro ⟨hl,i,hi,rfl,hv⟩
    exact ⟨i,⟨hi,hl,hv⟩,rfl⟩

lemma box_nb (hi : UniquePair F x y) :
    box F x y L R = ∑ v ∈ R, ((nb F x y L v).card:ℝ) := by
  rw [box_row]
  apply sum_congr rfl
  intro v _
  have hin : Set.InjOn x (↑(F.filter fun i => x i ∈ L ∧ y i = v) : Set I) := by
    intro i h j k he
    exact hi (mem_filter.mp h).1 (mem_filter.mp k).1 (Prod.ext he
      ((mem_filter.mp h).2.2.trans (mem_filter.mp k).2.2.symm))
  rw [nb,card_image_of_injOn hin,← sum_boole]
  apply sum_congr rfl
  intro i _
  by_cases h : y i = v <;> simp [h,bit]

def ordered (S : Finset X) : Finset (X × X) := (S ×ˢ S).filter fun z => z.1 ≠ z.2

lemma mem_ordered {S : Finset X} {z : X × X} :
    z ∈ ordered S ↔ (z.1 ∈ S ∧ z.2 ∈ S) ∧ z.1 ≠ z.2 := by
  simp [ordered]

lemma ordered_card (S : Finset X) : ((ordered S).card:ℝ) = (S.card:ℝ)^2 - S.card := by
  have hid : ((S ×ˢ S).filter fun z => ¬ z.1 ≠ z.2) = S.image (fun x => (x,x)) := by
    ext ⟨u,v⟩
    simp
    grind
  have h := card_filter_add_card_filter_not (s := S ×ˢ S) (fun z => z.1 ≠ z.2)
  rw [hid,card_image_of_injective _ (by intro a b he; exact congrArg Prod.fst he),card_product] at h
  change #(ordered S) + #S = #S * #S at h
  rw [sq]
  exact eq_sub_of_add_eq (by exact_mod_cast h)

/-- Count ordered paths of length two. -/
lemma path_count (h : Linear F x y) (L : Finset X) (R : Finset Y) :
    ∑ v ∈ R, (((nb F x y L v).card:ℝ)^2 - (nb F x y L v).card) ≤
      (L.card:ℝ)^2 - L.card := by
  let t := fun v => ordered (nb F x y L v)
  have hd : (↑R : Set Y).PairwiseDisjoint t := by
    intro v _ z _ hne
    apply disjoint_left.mpr
    intro p hv hz
    obtain ⟨⟨hv₁,hv₂⟩,hh⟩ := mem_ordered.mp hv
    obtain ⟨⟨hz₁,hz₂⟩,_⟩ := mem_ordered.mp hz
    exact hne (h _ _ _ _ hh (nb_iff.mp hv₁).2 (nb_iff.mp hv₂).2
      (nb_iff.mp hz₁).2 (nb_iff.mp hz₂).2)
  have hs : R.biUnion t ⊆ ordered L := by
    intro p hp
    obtain ⟨v,_,hv⟩ := mem_biUnion.mp hp
    obtain ⟨⟨hu,hw⟩,hh⟩ := mem_ordered.mp hv
    exact mem_ordered.mpr ⟨⟨(nb_iff.mp hu).1,(nb_iff.mp hw).1⟩,hh⟩
  have hh := card_le_card hs
  rw [card_biUnion hd] at hh
  have hc : (∑ v ∈ R, ((t v).card:ℝ)) ≤ (ordered L).card := by exact_mod_cast hh
  simpa only [t,ordered_card] using hc

/-- If more than a*s edges lie in a square of side s, then
    s > 1 + a(a-1) for a simple bipartite graph without a four-cycle. -/
theorem side_bound (hi : UniquePair F x y) (h : Linear F x y)
    (he : #L = #R) (ha : 1 ≤ a) (hd : a * #L < box F x y L R) :
    1 + a * (a - 1) < (#L:ℝ) := by
  let q := fun v => ((nb F x y L v).card:ℝ)
  have hc : ∑ v ∈ R, (q v ^ 2 - q v) ≤ (L.card:ℝ)^2 - L.card := path_count h L R
  have hh : (2*a-1) * (∑ v ∈ R, q v) - (#L:ℝ) * a^2 ≤ ∑ v ∈ R, (q v ^ 2 - q v) := by
    rw [he,mul_sum,← nsmul_eq_mul,← sum_const,← sum_sub_distrib]
    exact sum_le_sum fun v _ => by linarith only [sq_nonneg (q v - a)]
  rw [box_nb hi] at hd
  change a * #L < ∑ v ∈ R, q v at hd
  have hpos : (0:ℝ) < #L := by
    by_contra! hn
    have he₀ : L = ∅ := card_eq_zero.mp (Nat.eq_zero_of_le_zero (by exact_mod_cast hn))
    have he' : R = ∅ := card_eq_zero.mp (by simp [← he,he₀])
    simp [he',he₀] at hd
  apply lt_of_mul_lt_mul_right _ hpos.le
  linarith only [hc,hh,mul_lt_mul_of_pos_left hd (show 0 < 2*a-1 by linarith)]

#print axioms path_count
#print axioms side_bound
end
end Erdos585.Energy
