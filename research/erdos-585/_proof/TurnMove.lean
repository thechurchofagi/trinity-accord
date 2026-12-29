/- Apache-2.0. Every allowable pivot moves the current endpoint
   or removes it together with a completed label at an isolated vertex. -/
import TurnState
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}

omit [Fintype V] in
lemma add_count (h : x ≠ v) (hf : s(x,v) ∉ Y) (i : V) :
    countAt (insert s(x,v) Y) i = countAt Y i + mark {x} i + mark {v} i := by
  rw [← singleton_union,union_comm,countAt_union (by simpa using hf),
    (Pairs.one h).count]
  by_cases hi : i = x
  · subst i; simp [mark,h]
  · simp [mark,hi]

omit [Fintype V] in
lemma pivot_count (hx : x ≠ v) (hf : s(x,v) ∉ Y) (hz : s(v,z) ∈ Y) (hvz : v ≠ z)
    (i : V) :
    countAt (insert s(x,v) (Y.erase s(v,z))) i + mark {z} i = countAt Y i + mark {x} i := by
  have hh := add_count hvz (notMem_erase s(v,z) Y) i
  rw [insert_erase hz] at hh
  rw [add_count hx (fun h => hf (mem_of_mem_erase h))]
  omega

lemma rotate_or_join (hm : Motion H W Y₀ Y) (hw : x ∈ W) (hc : countAt Y x ≤ 1)
    (he : Y ⊆ H.edgeFinset)
    (ha : ∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle)
    (hd : ∀ i, countAt Y i + mark A i + mark D i + mark {x} i = 2 * mark W i)
    (hv : v ∈ W) (hxv : H.Adj x v) (hf : s(x,v) ∉ Y) :
    Joined H W Y₀ A D ∨ ∃ z, H.Adj v z ∧ x ≠ z ∧ Fits H W Y₀ A D {z} := by
  have hed (a b : V) (h : s(a,b) ∈ Y) : H.Adj a b := H.mem_edgeSet.mp (mem_edgeFinset.mp (he h))
  have hy := fun a b h => (hed a b h).ne
  have hsub := mem_edgeFinset.mpr (H.mem_edgeSet.mpr hxv)
  by_cases hz : countAt Y v = 0
  · have hD : v ∈ D := by
      have h := hd v
      by_contra hn
      simp [mark,hz,hv,hn,hxv.ne.symm] at h
      split at h <;> omega
    refine .inl ⟨D.erase v,erase_subset ..,insert s(x,v) Y,
      hm.join hw hv hc hxv hf hz (join_edge ha hy hxv.ne hf hz),insert_subset hsub he,
      join_edge ha hy hxv.ne hf hz,fun i => ?_⟩
    have hi := hd i
    have hu := mark_more (notMem_erase v D) i
    rw [insert_erase hD] at hu
    rw [add_count hxv.ne hf,show mark ∅ i = 0 by simp [mark]]
    omega
  · obtain ⟨z,hez,haz⟩ := cut_edge ha hy hxv.ne hf (Nat.pos_of_ne_zero hz)
    have hvz := hed v z hez
    have hn : x ≠ z := by
      rintro rfl
      exact hf (by rw [Sym2.eq_swap]; exact hez)
    refine .inr ⟨z,hvz,hn,_,hm.rotate hw hv hc hxv hf hez haz,insert_subset hsub ((erase_subset _ _).trans he),haz,fun i => ?_⟩
    have hi := hd i
    have hq := pivot_count hxv.ne hf hez hvz.ne i
    omega

theorem rotate_branch (hdeg : ∀ x ∈ W, b+2 ≤ #(H.neighborFinset x ∩ W))
    (hn : ¬Joined H W Y₀ A D) : Branch H b (fun x => Fits H W Y₀ A D {x}) := by
  intro x h a
  obtain ⟨Y,hm,he,ha,hd⟩ := h
  have hx := hd x
  have hw : x ∈ W := by
    by_contra hh
    simp [mark,hh] at hx
  have hc : countAt Y x ≤ 1 := by
    rw [show mark {x} x = 1 by simp [mark],show mark W x = 1 by simp [mark,hw]] at hx
    omega
  let B := (H.neighborFinset x ∩ W).filter fun v => s(x,v) ∈ Y
  have hb : #B ≤ 1 := by
    have hsub : B.image (fun v => s(x,v)) ⊆ Y.filter fun e => x ∈ e := by
      intro e h
      obtain ⟨v,hv,rfl⟩ := mem_image.mp h
      exact mem_filter.mpr ⟨(mem_filter.mp hv).2,by simp⟩
    have hi : Function.Injective (fun v => s(x,v)) := by
      intro v w h
      rcases Sym2.eq_iff.mp h with h|h <;> grind
    have hh := card_le_card hsub
    rw [card_image_of_injective _ hi] at hh
    exact hh.trans hc
  let P := (H.neighborFinset x ∩ W) \ insert a B
  refine ⟨P,?_,?_⟩
  · have h₁ := hdeg x hw
    have h₂ := card_insert_le a B
    have h₃ := card_sdiff_add_card_inter (H.neighborFinset x ∩ W) (insert a B)
    have h₄ : #((H.neighborFinset x ∩ W) ∩ insert a B) ≤ #(insert a B) := card_le_card inter_subset_right
    unfold P
    omega
  intro v hv
  obtain ⟨hi,hout⟩ := mem_sdiff.mp hv
  have hvx := (H.mem_neighborFinset x v).mp (mem_inter.mp hi).1
  have hn' := not_or.mp (mt mem_insert.mpr hout)
  exact ⟨hvx,hn'.1,(rotate_or_join hm hw hc he ha hd (mem_inter.mp hi).2 hvx
    (fun hf => hn'.2 (mem_filter.mpr ⟨hi,hf⟩))).resolve_left hn⟩

#print axioms rotate_or_join
#print axioms rotate_branch
end Erdos585.Separate
