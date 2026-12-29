/- Apache-2.0. Counting cycles in the labelled incidence graph by opening
   at a violating right vertex. -/
import Heavy

namespace Erdos585.Dense.Heavy
open Finset SimpleGraph Walk

variable {V : Type*} [DecidableEq V]
  {X Y : Finset V} {N : V → Finset V} {h q r D g : ℕ}

def chains (Y : Finset V) (N : V → Finset V) (x : V) : ℕ → Finset (V × Finset V)
  | 0 => {(x,∅)}
  | k+1 => (labels Y N x).biUnion fun y => (N y).biUnion fun z =>
      (chains Y N z k).image fun w => (w.1,insert y w.2)

lemma chain_bound (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hl : ∀ x ∈ X, load Y N x ≤ q)
    (k : ℕ) (x : V) (hx : x ∈ X) : #(chains Y N x k) ≤ (q*h)^k := by
  induction k generalizing x with
  | zero => simp [chains]
  | succ k ih =>
    rw [chains,pow_succ',mul_assoc]
    refine le_trans ?_ (Nat.mul_le_mul_right _ (hl x hx))
    change _ ≤ #(labels Y N x) * _
    apply card_biUnion_le_card_mul
    intro y hy
    obtain ⟨hs,he⟩ := hn y (mem_filter.mp hy).1
    rw [← he]
    exact card_biUnion_le_card_mul _ _ _ fun z hz =>
      card_image_le.trans (by rw [he]; exact ih z (hs hz))

lemma capture {x z : ↥X} (p : (incidence X Y (labels Y N)).Walk (.inl x) (.inl z))
    (hp : p.support.Nodup) (g : ℕ) (hg : p.length ≤ g) :
    ∃ k ≤ g, ∃ S : Finset V, (z.val,S) ∈ chains Y N x.val k ∧ #S = k ∧
      ∀ y ∈ S, ∃ hy : y ∈ Y, Sum.inr (⟨y,hy⟩ : ↥Y) ∈ p.support := by
  induction g generalizing x with
  | zero =>
    cases p with
    | nil => exact ⟨0, le_rfl, ∅,by simp [chains],rfl,by simp⟩
    | cons h p => simp at hg
  | succ g ih =>
    cases p with
    | nil => exact ⟨0,Nat.zero_le _,∅,by simp [chains],rfl,by simp⟩
    | @cons a b c h p =>
      cases b with
      | inl t => exact False.elim h
      | inr y =>
        cases p with
        | @cons a b c h' p =>
          cases b with
          | inr t => exact False.elim h'
          | inl t =>
            simp only [support_cons, List.nodup_cons] at hp
            simp only [length_cons] at hg
            obtain ⟨k,hk,S,hS,hc,hm⟩ := ih p hp.2.2 (by omega)
            have hny : y.val ∉ S := by
              intro hy
              obtain ⟨_,hu⟩ := hm y.val hy
              exact hp.2.1 hu
            refine ⟨k+1,by omega,insert y.val S,?_,by rw [card_insert_of_notMem hny,hc],?_⟩
            · rw [chains]
              have ht : y.val ∈ labels Y N t.val := h'
              exact mem_biUnion.mpr ⟨y.val,h,mem_biUnion.mpr ⟨t.val,(mem_filter.mp ht).2,
                mem_image.mpr ⟨(z.val,S),hS,rfl⟩⟩⟩
            · intro w hw
              rw [support_cons,support_cons]
              rcases mem_insert.mp hw with rfl|hw
              · exact ⟨y.property,by simp⟩
              · obtain ⟨ha,hb⟩ := hm w hw
                exact ⟨ha,List.mem_cons_of_mem _ (List.mem_cons_of_mem _ hb)⟩

def exits (Y : Finset V) (N : V → Finset V) (r : ℕ) (x z : V) :=
  let J := (labels Y N x).filter fun y => z ∈ N y
  if J.card ≤ r then J else ∅

def casesAt (X Y : Finset V) (N : V → Finset V) (r k : ℕ) : Finset (Finset V) :=
  (X.biUnion fun x => (chains Y N x k).biUnion fun w =>
    (exits Y N r x w.1).image fun y => insert y w.2).filter
      fun B => B ⊆ Y ∧ #B = k+1

lemma case_bound (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hl : ∀ x ∈ X, load Y N x ≤ q) (r k : ℕ) :
    #(casesAt X Y N r k) ≤ X.card*((q*h)^k*r) := by
  apply (card_le_card (filter_subset _ _)).trans
  apply card_biUnion_le_card_mul
  intro x hx
  refine le_trans ?_ (Nat.mul_le_mul_right _ (chain_bound hn hl k x hx))
  apply card_biUnion_le_card_mul
  intro w _
  apply card_image_le.trans
  simp only [exits]
  split
  · assumption
  · simp

lemma catch_cycle (b : V → V → V)
    (hc : ∀ y ∈ Y, ∀ x ∈ N y, ∀ z ∈ N y, b y x ≠ b y z →
        #((labels Y N x).filter fun j => z ∈ N j) ≤ r)
    (v) (hv : isRight X Y v)
    (p : (incidence X Y (labels Y N)).Walk v v) (hp : p.IsCycle) (hg : p.length ≤ g)
    (a z) (ha : s(v,a) ∈ p.edges) (hz : s(v,z) ∈ p.edges)
    (hne : tag X Y b v a ≠ tag X Y b v z) :
    ∃ S ∈ (range (g+1)).biUnion (casesAt X Y N r),
      ∀ y ∈ S, ∃ hy : y ∈ Y, Sum.inr (⟨y,hy⟩ : ↥Y) ∈ p.support := by
  cases v with
  | inl _ => exact False.elim hv
  | inr y =>
    have hdiff : tag X Y b (.inr y) p.snd ≠ tag X Y b (.inr y) p.penultimate := by
      rcases hp.isPath_dropLast.eq_snd_or_eq_penultimate_of_start_mem_edges ha with rfl|rfl <;>
        rcases hp.isPath_dropLast.eq_snd_or_eq_penultimate_of_start_mem_edges hz with rfl|rfl <;>
        exact fun e => hne (by first | rfl | exact e | exact e.symm)
    have ax := p.adj_snd hp.not_nil
    have az := p.adj_penultimate hp.not_nil
    obtain ⟨x,hx⟩ : ∃ x : ↥X, p.snd = Sum.inl x := by
      cases he : p.snd with
      | inl x => exact ⟨x,rfl⟩
      | inr _ => rw [he] at ax; exact False.elim ax
    obtain ⟨u,hu⟩ : ∃ u : ↥X, p.penultimate = Sum.inl u := by
      cases he : p.penultimate with
      | inl x => exact ⟨x,rfl⟩
      | inr _ => rw [he] at az; exact False.elim az
    rw [hx] at ax hdiff
    rw [hu] at az hdiff
    have hlen := (isCycle_iff_isPath_dropLast_and_le_length.mp hp).2
    have hnil : ¬p.dropLast.Nil := by
      rw [← length_eq_zero_iff, length_dropLast]
      omega
    let w := p.dropLast.tail.copy ((snd_dropLast_eq_snd (by omega : p.length ≠ 1)).trans hx) hu
    have ew : Sum.inr y :: w.support = p.dropLast.support := by
      unfold w
      rw [support_copy,cons_support_tail hnil]
    have hw := hp.isPath_dropLast.support_nodup
    rw [← ew,List.nodup_cons] at hw
    obtain ⟨k,hk,S,hS,hcS,hm⟩ := capture w hw.2 g (by
      unfold w
      rw [length_copy,length_tail,length_dropLast]
      omega)
    have hny : y.val ∉ S := by
      intro h
      obtain ⟨_,ha⟩ := hm y.val h
      exact hw.1 ha
    have hyn : y.val ∈ labels Y N x.val := ax
    have hun : y.val ∈ labels Y N u.val := az
    have hyu := (mem_filter.mp hun).2
    have hsmall := hc y.val y.property x.val (mem_filter.mp hyn).2 u.val hyu hdiff
    have hex : y.val ∈ exits Y N r x.val u.val := by
      simp only [exits,ite_true, hsmall]
      exact mem_filter.mpr ⟨hyn,hyu⟩
    refine ⟨insert y.val S,mem_biUnion.mpr ⟨k,mem_range.mpr (by omega),?_⟩,?_⟩
    · refine mem_filter.mpr ⟨mem_biUnion.mpr ⟨x.val,x.property,mem_biUnion.mpr
        ⟨(u.val,S),hS,mem_image.mpr ⟨y.val,hex,rfl⟩⟩⟩,?_,?_⟩
      · exact insert_subset y.property (fun a ha => (hm a ha).choose)
      · rw [card_insert_of_notMem hny,hcS]
    · intro i hi
      rcases mem_insert.mp hi with rfl|hi
      · exact ⟨y.property,p.start_mem_support⟩
      · obtain ⟨ha,hmem⟩ := hm i hi
        refine ⟨ha,?_⟩
        have ht := List.mem_cons_of_mem (Sum.inr y) hmem
        rw [ew,support_dropLast hp.not_nil] at ht
        exact List.dropLast_subset _ ht

#print axioms catch_cycle
end Erdos585.Dense.Heavy
