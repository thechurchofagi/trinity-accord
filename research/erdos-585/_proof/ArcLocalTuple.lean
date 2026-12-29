/- Apache-2.0. Simultaneous records at distance greater than twice the
   exposure radius have disjoint supports and a locally sparse union. -/
import ArcLocalRecord
import TraceClass
namespace Erdos585.Switching
open SimpleGraph Finset
variable {I V : Type} [DecidableEq I] [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj] {h s u R : ℕ}

theorem arc_tuple (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ i, H.Adj (l i) (r i)) (hg : Split.NoShort H (4*h+4))
    (σ : Equiv.Perm I) (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)
    (z : Fin s → I) (n : Fin s → ℕ)
    (hs : ∀ i, ∀ a b : ℕ, a+h ≤ b → b < n i →
      l ((σ^[b]) (z i)) ∉ Energy.ball H (l ((σ^[a]) (z i))) R)
    (hR : 2*u ≤ R) (hu : 2*u ≤ h)
    (hd : ∀ i j, i < j → ∀ a < n i, ∀ b < n j,
      l ((σ^[b]) (z j)) ∉ Energy.ball H (l ((σ^[a]) (z i))) (2*u)) :
    Local H l u (traces z n σ) ∧ #(traces z n σ) = ∑ i, n i := by
  let F := fun i => traceSet σ (z i) (n i)
  have apart (v : V) (q : ℕ) (hq : q ≤ u) (i j : Fin s) (hi : i < j)
      (a b : I) (ha : a ∈ F i) (hb : b ∈ F j)
      (hv : l a ∈ Energy.ball H v q) (hw : l b ∈ Energy.ball H v q) : False := by
    obtain ⟨x,hx,rfl⟩ := mem_image.mp ha
    obtain ⟨y,hy,rfl⟩ := mem_image.mp hb
    exact hd i j hi _ (mem_range.mp hx) _ (mem_range.mp hy)
      (arc_ball_meet hv hw (by omega))
  have same (v : V) (q : ℕ) (hq : q ≤ u) (i j : Fin s)
      (a b : I) (ha : a ∈ F i) (hb : b ∈ F j)
      (hv : l a ∈ Energy.ball H v q) (hw : l b ∈ Energy.ball H v q) : i = j := by
    rcases lt_trichotomy i j with hlt|heq|hgt
    · exact (apart v q hq i j hlt a b ha hb hv hw).elim
    · exact heq
    · exact (apart v q hq j i hgt b a hb ha hw hv).elim
  constructor
  · intro v q _ hq
    let A := (traces z n σ).filter fun y => l y ∈ Energy.ball H v q
    change A.card ≤ _
    rcases A.eq_empty_or_nonempty with heq|⟨a,ha⟩
    · simp [heq]
    obtain ⟨ha',hv⟩ := mem_filter.mp ha
    obtain ⟨i,_,hai⟩ := mem_biUnion.mp ha'
    have hsub : A ⊆ (F i).filter fun y => l y ∈ Energy.ball H v q := by
      intro b hb
      obtain ⟨hb',hw⟩ := mem_filter.mp hb
      obtain ⟨j,_,hbj⟩ := mem_biUnion.mp hb'
      have heq := same v q hq i j a b hai hbj hv hw
      subst j
      exact mem_filter.mpr ⟨hbj,hw⟩
    have hb := arc_local_bound l r hsep hm hg σ he hf (z i) (hs i) v q (by omega) (by omega)
    exact (card_le_card hsub).trans (hb.trans (by omega))
  · have hdis : (↑(univ : Finset (Fin s)) : Set (Fin s)).PairwiseDisjoint F := by
      intro i _ j _ hne
      exact Finset.disjoint_left.mpr fun a ha hb =>
        hne (same (l a) 0 (Nat.zero_le _) i j a a ha hb
          (by simp [Energy.ball]) (by simp [Energy.ball]))
    change #(univ.biUnion F) = _
    rw [card_biUnion hdis]
    apply sum_congr rfl
    intro i _
    exact (card_image_of_injOn (arc_prefix_inj l r hsep hm hg σ he hf (z i)
      (hs i))).trans (card_range _)

#print axioms arc_tuple
end Erdos585.Switching
