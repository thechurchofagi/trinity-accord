/- Apache-2.0. An exposed history and a separated record may be used
   together in the conditional matching bound. -/
import ArcLocal
namespace Erdos585.Switching
open SimpleGraph Finset
variable {I V : Type} [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj] {h : ℕ}

variable (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ i, H.Adj (l i) (r i)) (hg : Split.NoShort H (4*h+4))
    (σ : Equiv.Perm I) (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)
    (x : I) {j R u : ℕ}
    (hs : ∀ a b : ℕ, a+h ≤ b → b < j →
      l ((σ^[b]) x) ∉ Energy.ball H (l ((σ^[a]) x)) R)

include hsep hm hg he hf hs in
theorem arc_prefix_inj :
    Set.InjOn (fun i => (σ^[i]) x) ↑(range j) := by
  intro a ha b hb heq
  change (σ^[a]) x = (σ^[b]) x at heq
  have h₁ := mem_range.mp ha
  have h₂ := mem_range.mp hb
  have h₃ := arc_interval l r hsep hm hg σ he hf x hs (a:=a) (v:=l ((σ^[a]) x))
    (q:=0) (by omega) (by omega) h₂ (by simp [Energy.ball]) (by simp [Energy.ball,heq])
  have h₄ := arc_interval l r hsep hm hg σ he hf x hs (a:=b) (v:=l ((σ^[b]) x))
    (q:=0) (by omega) (by omega) h₁ (by simp [Energy.ball]) (by simp [Energy.ball,heq])
  omega

variable [DecidableEq I] {S U : Finset I}

theorem arc_local_union (h₁ : Local H l u S) (h₂ : Local H l u U)
    (hd : ∀ i ∈ S, ∀ y ∈ U, l y ∉ Energy.ball H (l i) (2*u)) :
    Local H l u (S ∪ U) := by
  intro v q hq hqu
  rw [filter_union]
  rcases (S.filter fun i => l i ∈ Energy.ball H v q).eq_empty_or_nonempty with hem|⟨i,hi⟩
  · rw [hem,empty_union]
    exact h₂ v q hq hqu
  · obtain ⟨his,hiv⟩ := mem_filter.mp hi
    have hem : (U.filter fun y => l y ∈ Energy.ball H v q) = ∅ := by
      apply eq_empty_of_forall_notMem
      intro y hy
      obtain ⟨hyu,hyv⟩ := mem_filter.mp hy
      exact hd i his y hyu (arc_ball_meet hiv hyv (by omega))
    rw [hem,union_empty]
    exact h₁ v q hq hqu

include hsep hm hg he hf hs in
theorem arc_local_record (hR : 2*u ≤ R) (hu : 2*u ≤ h)
    (hS : Local H l u S) (hd : ∀ a < j, ∀ y ∈ S, l y ∉ Energy.ball H (l ((σ^[a]) x)) (2*u))
    (b : ℕ) (hb : b ≤ j) :
    let Y := (range j).image (fun i => (σ^[i]) x)
    let X := (range b).image (fun i => (σ^[i]) x)
    Disjoint Y S ∧ Y.card = j ∧ X ⊆ Y ∧ X.card = b ∧
      Disjoint (Y \ X) (X ∪ S) ∧ (Y \ X).card = j-b ∧
      Local H l u ((Y \ X) ∪ (X ∪ S)) := by
  let f := fun i => (σ^[i]) x
  let Y := (range j).image f
  let X := (range b).image f
  have hi := arc_prefix_inj l r hsep hm hg σ he hf x hs
  have hs' : X ⊆ Y := image_mono f (range_mono hb)
  have hy : Y.card = j := (card_image_of_injOn hi).trans (card_range _)
  have hx : X.card = b := (card_image_of_injOn (hi.mono (by
    exact_mod_cast (range_mono hb)))).trans (card_range _)
  have he' (i : I) (hy' : i ∈ Y) (y : I) (hs'' : y ∈ S) :
      l y ∉ Energy.ball H (l i) (2*u) := by
    obtain ⟨a,ha,rfl⟩ := mem_image.mp hy'
    exact hd _ (mem_range.mp ha) _ hs''
  have hdis : Disjoint Y S := by
    apply Finset.disjoint_left.mpr
    intro i h₁ h₂
    exact he' _ h₁ _ h₂ (arc_ball_in .nil (by simp))
  change _ ∧ _ ∧ _ ∧ _ ∧ Disjoint (Y \ X) (X ∪ S) ∧ (Y \ X).card = j-b ∧
    Local H l u ((Y \ X) ∪ (X ∪ S))
  refine ⟨hdis,hy,hs',hx,?_,?_,?_⟩
  · exact disjoint_union_right.mpr ⟨sdiff_disjoint,hdis.mono_left sdiff_subset⟩
  · rw [card_sdiff_of_subset hs',hy,hx]
  · rw [← union_assoc,sdiff_union_of_subset hs']
    exact arc_local_union l (arc_local l r hsep hm hg σ he hf x hs hR hu) hS he'

#print axioms arc_prefix_inj
#print axioms arc_local_union
#print axioms arc_local_record
end Erdos585.Switching
