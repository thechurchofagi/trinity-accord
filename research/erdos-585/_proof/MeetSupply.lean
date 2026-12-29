/- Apache-2.0. Transfer a law on tickets to genuine simple paths.
   Only vertices in the shared pool contribute to the variable cost. -/
import MeetJoint
import MeetWalk

namespace Erdos585.Coupling
open Finset Switching Link
noncomputable section
variable {V I F : Type} [DecidableEq V] [Fintype I] [Fintype F]
    {H : SimpleGraph V} {J B X : Finset V}
    {P : Matrix ↥J ↥J ℝ} {k : ℕ} {x y : V}

theorem live_card {f g : F → ↥J} {t : Ticket F ↥J}
    (ht : t ∈ live P k f g) : #(footprint f g t) ≤ 2*(k+1)+1 := by
  have hm := mem_product.mp (mem_product.mp (mem_filter.mp ht).1).2
  have h₁ := (lists_mem _ _).mp (mem_product.mp hm.1).2
  have h₂ := (lists_mem _ _).mp (mem_product.mp hm.2).2
  let L := insert (f t.2.1.1) t.2.1.2.toFinset
  let R := insert (g t.2.2.1) t.2.2.2.toFinset
  have hs : footprint f g t ⊆ insert t.1 (L ∪ R) := by
    intro z
    simp only [L,R,footprint,seen,visits,mem_union,mem_insert]
    tauto
  have hl : #L ≤ k+1 := (card_insert_le ..).trans (Nat.add_le_add_right
    (t.2.1.2.toFinset_card_le.trans_eq h₁) _)
  have hr : #R ≤ k+1 := (card_insert_le ..).trans (Nat.add_le_add_right
    (t.2.2.2.toFinset_card_le.trans_eq h₂) _)
  exact (card_le_card hs).trans ((card_insert_le ..).trans
    (Nat.add_le_add_right ((card_union_le ..).trans ((Nat.add_le_add hl hr).trans_eq
      (two_mul _).symm)) _))

variable [Nonempty F] [Nonempty ↥J]

theorem Spread.realize (h : Spread P k)
    (he : ∀ i j, 0 < P i j → i = j ∨ H.Adj i.val j.val)
    (hne : x ≠ y) (hx : x ∈ B) (hy : y ∈ B) (hX : Disjoint X B) (hJ : Disjoint J B)
    {f g : F → ↥J}
    (hp : ∀ i, ∃ p : H.Walk x (f i).val, ∀ v ∈ p.support, v=x ∨ v=(f i).val ∨ v∈X)
    (hq : ∀ i, ∃ p : H.Walk y (g i).val, ∀ v ∈ p.support, v=y ∨ v=(g i).val ∨ v∈X) :
    ∃ p : Ticket F ↥J → H.Walk x y, ∀ t ∈ live P k f g,
     (p t).IsPath ∧ (interior (p t)).Nonempty ∧
       interior (p t) ⊆ X ∪ (footprint f g t).image Subtype.val := by
  classical
  have aux (t : Ticket F ↥J) (ht : t ∈ live P k f g) :
      ∃ w : H.Walk x y, w.IsPath ∧ (interior w).Nonempty ∧
        interior w ⊆ X ∪ (footprint f g t).image Subtype.val := by
    have hv := (mem_filter.mp ht).2
    obtain ⟨p,hp'⟩ := hp t.2.1.1
    obtain ⟨q,hq'⟩ := hq t.2.2.1
    refine meet_walk (s:=t.2.1.2) (t:=t.2.2.2) (c:=t.1) (a:=f t.2.1.1)
      (b:=g t.2.2.1) hne hx hy hX hJ h.pos he ?_ ?_ p q hp' hq'
    · by_contra! hz
      have hn := le_antisymm hz (pathWt_nonneg h.pos _ _ _)
      simp [chance,law,hn] at hv
    · by_contra! hz
      have hn := le_antisymm hz (pathWt_nonneg h.pos _ _ _)
      simp [chance,law,hn] at hv
  have hd : (live P k f g).Nonempty := by
    by_contra! he'
    have hm := h.prob f g
    simp [he'] at hm
  obtain ⟨t,ht⟩ := hd
  obtain ⟨w,_⟩ := aux t ht
  let : Nonempty (H.Walk x y) := ⟨w⟩
  choose! p hp' using aux
  exact ⟨p,hp'⟩

theorem Spread.path_cost (h : Spread P k) (f g : I → F → ↥J)
    (hf : Function.Injective (fun a : I × F => f a.1 a.2))
    (hg : Function.Injective (fun a : I × F => g a.1 a.2))
    (Y : I → Ticket F ↥J → Finset V)
    (hsub : ∀ i t, t ∈ live P k (f i) (g i) →
      Y i t ⊆ (footprint (f i) (g i) t).image Subtype.val) (v : V) :
    (∑ i, hit (live P k (f i) (g i)) (chance P k (f i) (g i))
      (Y i) v) ≤ 8*((k:ℝ)+2)/Fintype.card F := by
  by_cases hv : v ∈ J
  · apply le_trans _ (h.congestion f g hf hg ⟨v,hv⟩)
    refine sum_le_sum fun i _ => sum_le_sum fun t ht => ?_
    by_cases hy : v ∈ Y i t
    · obtain ⟨z,hz,hzv⟩ := mem_image.mp (hsub i t ht hy)
      have hh : z = ⟨v,hv⟩ := Subtype.ext hzv
      rw [ite_eq_left hy,ite_eq_left (hh ▸ hz)]
    · rw [ite_eq_right hy]
      split
      · exact (mem_filter.mp ht).2.le
      · exact le_rfl
  · refine le_trans (b:=0) ?_ (by positivity)
    apply sum_nonpos
    intro i _
    apply sum_nonpos
    intro t ht
    rw [ite_eq_right]
    intro hh
    obtain ⟨z,_,rfl⟩ := mem_image.mp (hsub i t ht hh)
    exact hv z.property

#print axioms live_card
#print axioms Spread.realize
#print axioms Spread.path_cost
end
end Erdos585.Coupling
