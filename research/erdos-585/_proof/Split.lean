/- Apache-2.0. Simultaneous balanced splitting for the k = 2 bounded-block step.
   The splitting objective is from Wang and Yu, Hexagon 2612.05410v1, Sections 2, 4–5.
   This file proves the combinatorial degree and block guarantees only. -/
import Mathlib.Combinatorics.Hall.Finite
import Twin
import Mathlib.Algebra.Order.BigOperators.Group.Finset

open Finset
namespace Erdos585.Split
variable {E X Y B : Type*} [DecidableEq E]
variable {S : Finset E} {P Q : Finset (Finset E)}

structure Pairing (S : Finset E) (P : Finset (Finset E)) : Prop where
  cover : P.biUnion id = S
  two : ∀ p ∈ P, #p = 2
  disj : (P : Set (Finset E)).PairwiseDisjoint id

def Cuts (P : Finset (Finset E)) (R : Finset E) : Prop := ∀ p ∈ P, #(p ∩ R) = 1

lemma Pairing.size (h : Pairing S P) : #S = #P * 2 := by
  rw [← h.cover, card_biUnion h.disj]
  simp only [id_eq, sum_congr rfl h.two, sum_const, smul_eq_mul]

lemma Pairing.mono (h : Pairing S P) {p} (hp : p ∈ P) : p ⊆ S := by
  intro e he
  rw [← h.cover]
  exact mem_biUnion.mpr ⟨p,hp,he⟩

lemma Pairing.flip (h : Pairing S P) {R} (hr : Cuts P R) : Cuts P (S \ R) := by
  intro p hp
  have hh : p ∩ (S \ R) = p \ R := by
    ext e
    simp only [mem_inter,mem_sdiff]
    have : e ∈ p → e ∈ S := fun he => h.mono hp he
    tauto
  rw [hh]
  have he := card_sdiff_add_card_inter p R
  rw [hr p hp,h.two p hp] at he
  omega

lemma picks {I : Type*} [Fintype I] (h : Pairing S P) (a : I → ↥P)
    (ha : Function.Bijective a) (e : I → E) (he : ∀ i, e i ∈ (a i).val) :
    Cuts P (univ.image e) := by
  intro p hp
  obtain ⟨i,hi⟩ := ha.surjective ⟨p,hp⟩
  have hi' : (a i).val = p := congrArg Subtype.val hi
  have hh : p ∩ univ.image e = {e i} := by
    ext x
    rw [mem_inter, mem_image, mem_singleton]
    constructor
    · rintro ⟨hx,j,_,rfl⟩
      have hji : (a j).val = p := pairwiseDisjoint_iff.mp h.disj (a j).property hp
        ⟨e j,mem_inter.mpr ⟨he j,hx⟩⟩
      exact congrArg e (ha.injective (Subtype.ext (hji.trans hi'.symm)))
    · rintro rfl
      exact ⟨hi' ▸ he i,i,mem_univ _,rfl⟩
  rw [hh,card_singleton]

/-- Hall on the intersection relation between two partitions into pairs. -/
theorem common_cut (hp : Pairing S P) (hq : Pairing S Q) :
    ∃ R ⊆ S, Cuts P R ∧ Cuts Q R := by
  let t (p : ↥P) := (univ : Finset ↥Q).filter fun q => ¬ Disjoint p.val q.val
  have hall : ∀ U : Finset ↥P, #U ≤ #(U.biUnion t) := by
    intro U
    have hs : U.biUnion Subtype.val ⊆ (U.biUnion t).biUnion Subtype.val := by
      intro e he
      obtain ⟨p,hp',he⟩ := mem_biUnion.mp he
      have hm := hp.mono p.property he
      rw [← hq.cover] at hm
      obtain ⟨q,hq',h⟩ := mem_biUnion.mp hm
      refine mem_biUnion.mpr ⟨⟨q,hq'⟩,mem_biUnion.mpr ⟨p,hp',?_⟩,h⟩
      exact mem_filter.mpr ⟨mem_univ _,not_disjoint_iff.mpr ⟨e,he,h⟩⟩
    have hd : (U : Set ↥P).PairwiseDisjoint Subtype.val := by
      intro i _ j _ hij
      exact hp.disj i.property j.property (fun he => hij (Subtype.ext he))
    have hh := (card_le_card hs).trans card_biUnion_le
    rw [card_biUnion hd, sum_congr rfl (fun (p : ↥P) _ => hp.two p.val p.property),
        sum_congr (s₁ := U.biUnion t) rfl (fun (q : ↥Q) _ => hq.two q.val q.property),
        sum_const, sum_const, smul_eq_mul, smul_eq_mul] at hh
    omega
  obtain ⟨f,hf,hm⟩ := (all_card_le_biUnion_card_iff_existsInjective' t).mp hall
  have hb : Function.Bijective f := by
    apply (Fintype.bijective_iff_injective_and_card f).mpr
    refine ⟨hf,?_⟩
    simp only [Fintype.card_coe]
    have := hp.size
    have := hq.size
    omega
  choose e h₁ h₂ using fun p => not_disjoint_iff.mp (mem_filter.mp (hm p)).2
  refine ⟨univ.image e,?_,picks hp id Function.bijective_id e h₁,picks hq f hb e h₂⟩
  intro x hx
  obtain ⟨i,_,rfl⟩ := mem_image.mp hx
  exact hp.mono i.property (h₁ i)

variable [DecidableEq X] [DecidableEq Y] [DecidableEq B]

def deg (S : Finset E) (x : E → X) (v : X) : ℕ := #(S.filter fun e => x e = v)

omit [DecidableEq E] in
lemma mono_deg {T : Finset E} (h : T ⊆ S) (x : E → X) (v : X) :
    deg T x v ≤ deg S x v := card_le_card (filter_subset_filter _ h)

/-- Remove one pair from a single fibre, recording its contribution. -/
lemma step {a b : E} (ha : a ∈ S) (hb : b ∈ S) (x : E → X)
    (hx : x a = x b) (R : Finset E) (v : X) :
    deg (S ∩ R) x v = deg ((S \ {a,b}) ∩ R) x v +
      (if x a = v then #({a,b} ∩ R) else 0) := by
  have hs : ({a,b} : Finset E) ⊆ S := by intro e he; simp at he; grind
  have he : S ∩ R = ((S \ {a,b}) ∩ R) ∪ ({a,b} ∩ R) := by
    rw [← union_inter_distrib_right,sdiff_union_of_subset hs]
  unfold deg
  rw [he,filter_union,card_union_of_disjoint]
  · have hf : ({a,b} ∩ R : Finset E).filter (fun e => x e = v) =
        if x a = v then {a,b} ∩ R else ∅ := by
      ext e
      by_cases h : x a = v <;> simp [h] <;> grind
    rw [hf]
    split <;> simp
  · simp only [Finset.disjoint_left,mem_filter,mem_inter,mem_sdiff]
    tauto

lemma fullstep {a b : E} (ha : a ∈ S) (hb : b ∈ S) (hab : a ≠ b)
    (x : E → X) (hx : x a = x b) (v : X) :
    deg S x v = deg (S \ {a,b}) x v + (if x a = v then 2 else 0) := by
  have hs : ({a,b} : Finset E) ⊆ S := by intro e he; simp at he; grind
  simpa only [inter_self, inter_eq_left.mpr hs, inter_eq_left.mpr (show S \ {a,b} ⊆ S from sdiff_subset), card_pair hab] using step ha hb x hx S v

theorem pair_up (S : Finset E) (x : E → X) (b : E → B)
    (refines : ∀ i j, b i = b j → x i = x j)
    (he : ∀ v, 2 ∣ deg S x v) :
    ∃ P, Pairing S P ∧ ∀ R, Cuts P R →
      (∀ v, 2 * deg (S ∩ R) x v = deg S x v) ∧
      (∀ v, 2 * deg (S ∩ R) b v ≤ deg S b v + 1) := by
  induction S using Finset.strongInductionOn with
  | _ S ih =>
    by_cases hn : S.Nonempty
    · have pick : ∃ i ∈ S, ∃ j ∈ S, i ≠ j ∧ x i = x j ∧
          (b i = b j ∨ ∀ v, deg S b v ≤ 1) := by
        by_cases ht : ∀ v, deg S b v ≤ 1
        · obtain ⟨i,hi⟩ := hn
          have hp : 0 < deg S x (x i) := card_pos.mpr ⟨i,mem_filter.mpr ⟨hi,rfl⟩⟩
          have hh := he (x i)
          obtain ⟨a,ha,c,hc,hac⟩ := one_lt_card.mp (show 1 < deg S x (x i) by omega)
          exact ⟨a,(mem_filter.mp ha).1,c,(mem_filter.mp hc).1,hac,
            (mem_filter.mp ha).2.trans (mem_filter.mp hc).2.symm,.inr ht⟩
        · push Not at ht
          obtain ⟨v,hv⟩ := ht
          obtain ⟨a,ha,c,hc,hac⟩ := one_lt_card.mp hv
          have heq := (mem_filter.mp ha).2.trans (mem_filter.mp hc).2.symm
          exact ⟨a,(mem_filter.mp ha).1,c,(mem_filter.mp hc).1,hac,refines _ _ heq,.inl heq⟩
      obtain ⟨i,hi,j,hj,hij,hx,hb⟩ := pick
      have hs : ({i,j} : Finset E) ⊆ S := by intro e he; simp at he; grind
      have he' : ∀ v, 2 ∣ deg (S \ {i,j}) x v := by
        intro v
        have hd := he v
        rw [fullstep hi hj hij x hx] at hd
        split at hd <;> omega
      obtain ⟨P,hP,hR⟩ := ih _ (sdiff_ssubset hs (by simp)) he'
      refine ⟨insert {i,j} P,⟨?_,?_,?_⟩,?_⟩
      · rw [biUnion_insert,hP.cover,id_eq,union_comm,sdiff_union_of_subset hs]
      · intro p hp
        rcases mem_insert.mp hp with rfl|h
        · exact card_pair hij
        · exact hP.two _ h
      · rw [coe_insert,Set.pairwiseDisjoint_insert]
        refine ⟨hP.disj,fun p hp _ => ?_⟩
        exact Finset.disjoint_left.mpr fun _ he he' => (mem_sdiff.mp (hP.mono hp he')).2 he
      · intro R hr
        have hcut := hr _ (mem_insert_self _ _)
        obtain ⟨h₁,h₂⟩ := hR R (fun p hp => hr p (mem_insert_of_mem hp))
        constructor
        · intro v
          rw [step hi hj x hx R,fullstep hi hj hij x hx,hcut]
          have := h₁ v
          split <;> omega
        · intro v
          rcases hb with h|h
          · rw [step hi hj b h R,fullstep hi hj hij b h,hcut]
            have := h₂ v
            split <;> omega
          · have := mono_deg (show S ∩ R ⊆ S from inter_subset_left) b v
            have := h v
            omega
    · rw [not_nonempty_iff_eq_empty.mp hn]
      refine ⟨∅,⟨by simp,by simp,by simp⟩,?_⟩
      simp [deg]

/-- An edge has endpoints x and y. The global block label b determines y. -/
def Balanced (S : Finset E) (x : E → X) (y : E → Y) (b : E → B) (d r : ℕ) : Prop :=
  (∀ v, deg S x v = d) ∧ (∀ w, deg S y w = d) ∧ (∀ c, deg S b c ≤ r)

/-- Split a regular bipartite incidence system into two regular halves.
    Each block contributes at most the ceiling of half its size to either half. -/
theorem bisect {x : E → X} {y : E → Y} {b : E → B} {d r : ℕ}
    (refines : ∀ i j, b i = b j → y i = y j)
    (reg : Balanced S x y b (2*d) r) :
    ∃ R ⊆ S, Balanced R x y b d ((r+1)/2) ∧ Balanced (S \ R) x y b d ((r+1)/2) := by
  obtain ⟨P,hp,fp⟩ := pair_up S x x (fun _ _ h => h) (fun v => by simp [reg.1 v])
  obtain ⟨Q,hq,fq⟩ := pair_up S y b refines (fun v => by simp [reg.2.1 v])
  have good : ∀ R ⊆ S, Cuts P R → Cuts Q R → Balanced R x y b d ((r+1)/2) := by
    intro R hR h₁ h₂
    have hl := (fp R h₁).1
    obtain ⟨hr,hb⟩ := fq R h₂
    rw [inter_eq_right.mpr hR] at hl hr hb
    refine ⟨?_,?_,?_⟩
    · intro v
      have := hl v
      rw [reg.1 v] at this
      omega
    · intro v
      have := hr v
      rw [reg.2.1 v] at this
      omega
    · intro c
      have := hb c
      have := reg.2.2 c
      omega
  obtain ⟨R,hR,h₁,h₂⟩ := common_cut hp hq
  exact ⟨R,hR,good R hR h₁ h₂,good _ sdiff_subset (hp.flip h₁) (hq.flip h₂)⟩

/-- The four disjoint classes cover the original edges. -/
def Partition4 (S U V W Z : Finset E) : Prop :=
  (U ∪ V) ∪ (W ∪ Z) = S ∧ Disjoint U V ∧ Disjoint W Z ∧ Disjoint (U ∪ V) (W ∪ Z)

/-- Degree 4d, at most three edges per right block. Every class keeps every
    vertex at degree d and uses each block at most once. -/
theorem four_way {x : E → X} {y : E → Y} {b : E → B} {d : ℕ}
    (refines : ∀ i j, b i = b j → y i = y j)
    (reg : Balanced S x y b (4*d) 3) :
    ∃ U V W Z, Partition4 S U V W Z ∧ Balanced U x y b d 1 ∧
      Balanced V x y b d 1 ∧ Balanced W x y b d 1 ∧ Balanced Z x y b d 1 := by
  rw [show 4*d = 2*(2*d) by omega] at reg
  obtain ⟨R,hR,h₁,h₂⟩ := bisect refines reg
  obtain ⟨U,hU,hu,hv⟩ := bisect refines h₁
  obtain ⟨W,hW,hw,hz⟩ := bisect refines h₂
  refine ⟨U,R \ U,W,(S \ R) \ W,?_,hu,hv,hw,hz⟩
  unfold Partition4
  rw [union_sdiff_of_subset hU,union_sdiff_of_subset hW,union_sdiff_of_subset hR]
  simp [Finset.disjoint_left]
  grind

/-- A family of edge patterns (in particular short cycles) that always revisit
    a block cannot occur in any of the four classes. -/
def Avoids (U : Finset E) (bad : Finset E → Prop) : Prop :=
  ∀ C ⊆ U, ¬ bad C

theorem four_way_avoid {x : E → X} {y : E → Y} {b : E → B} {d : ℕ}
    (refines : ∀ i j, b i = b j → y i = y j)
    (reg : Balanced S x y b (4*d) 3)
    (bad : Finset E → Prop)
    (hits : ∀ C ⊆ S, bad C → ∃ i ∈ C, ∃ j ∈ C, i ≠ j ∧ b i = b j) :
    ∃ U V W Z, Partition4 S U V W Z ∧
      ∀ T ∈ ({U,V,W,Z} : Finset (Finset E)), Balanced T x y b d 1 ∧ Avoids T bad := by
  obtain ⟨U,V,W,Z,hp,hu,hv,hw,hz⟩ := four_way refines reg
  refine ⟨U,V,W,Z,hp,?_⟩
  intro T ht
  simp only [mem_insert,mem_singleton] at ht
  have ht' : T ⊆ S := by
    rw [← hp.1]
    rcases ht with rfl|rfl|rfl|rfl <;> intro e he <;> simp [he]
  have h : Balanced T x y b d 1 := by rcases ht with rfl|rfl|rfl|rfl <;> assumption
  refine ⟨h,?_⟩
  intro C hc hbad
  obtain ⟨i,hi,j,hj,hh,he⟩ := hits C (hc.trans ht') hbad
  exact hh (card_le_one_iff.mp (h.2.2 (b i)) (mem_filter.mpr ⟨hc hi,rfl⟩)
    (mem_filter.mpr ⟨hc hj,he.symm⟩))

#print axioms common_cut
#print axioms bisect
#print axioms four_way
#print axioms four_way_avoid
end Erdos585.Split
