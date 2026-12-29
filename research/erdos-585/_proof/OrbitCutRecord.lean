/- Apache-2.0. Short cycles are automatically met by long-return cuts.
   A ball sees the surviving pair slots only in a short index interval. -/
import OrbitCutCover
import ArcAnomaly
namespace Erdos585.Switching
open SimpleGraph Finset
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {σ : Equiv.Perm I} {H : SimpleGraph V} [DecidableRel H.Adj]
    {cut U : Finset I} {n : ↥U → ℕ}
    {l r : I ↪ V} {h L R : ℕ}

def RecordCut (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (σ : Equiv.Perm I) (cut : Finset I) (h L R : ℕ) :=
  ∀ x, ∀ a b : ℕ, a+h ≤ b → b ≤ 4*L →
    (∀ j < b, σ^[j] x ∉ cut) →
    l (σ^[b] x) ∉ Energy.ball H (l (σ^[a] x)) R

theorem anomaly_recordCut {N : ℕ} (hh : 0 < h) (hN : 4*L ≤ N)
    (hc : ∀ x k, Anomaly H l h R N σ x k → x ∈ cut) :
    RecordCut H l σ cut h L R := by
  intro x a b hab hb hfree hnear
  obtain ⟨i,_,hi,k,hk⟩ := anomaly_of_close hh hab (hb.trans hN) hnear
  exact hfree i hi (hc _ _ hk)

variable (hc : RecordCut H l σ cut h L R)
    (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
    (hg : Split.NoShort H (4*h+4))
    (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)

include hc hsep hm hg he hf in
theorem record_hit : ShortHit σ cut L := by
  intro x j hj hj' hjx
  by_contra! hx
  by_cases hshort : j ≤ h
  · exact (arc_no_return l r hsep hm hg σ he hf x hj hshort hjx).elim
  apply hc x 0 j (by omega) hj' (fun k _ => hx k)
  rw [hjx,Function.iterate_zero_apply]
  exact arc_ball_in Walk.nil (by simp)

include hc hsep hm hg he hf in
theorem record_span (hu : cut ⊆ U) (hs : CutRuns σ U n) (hb : ∀ i, n i + 1 ≤ 4*L)
    (i : ↥U) {v : V} {q : ℕ} (hq : 2*(q+1) ≤ h) (hR : 2*(q+1) ≤ R)
    {a b : ℕ} (_ha : a < 2*(n i+1)) (hb' : b < 2*(n i+1))
    (hva : runVertex l r σ i a ∈ Energy.ball H v q)
    (hvb : runVertex l r σ i b ∈ Energy.ball H v q) :
    b ≤ a + 2*q+3 := by
  have inc (k : ℕ) (hk : runVertex l r σ i k ∈ Energy.ball H v q) :
      l (σ^[k/2] (σ i)) ∈ Energy.ball H v (q+1) := by
    unfold runVertex at hk
    split at hk
    · rw [Energy.ball]
      exact mem_filter.mpr ⟨mem_univ _,.inr ⟨_,hk,hm _⟩⟩
    · exact Energy.grow H v q hk
  have hvr := arc_interval l r hsep hm hg σ he hf (σ i)
    (j:=n i+1) (fun s t hst ht => hc _ s t hst (by have := hb i; omega)
      (fun j hj hh => hs.early i j (by omega) (hu hh)))
    hq hR (by omega) (inc a hva) (inc b hvb)
  omega

#print axioms anomaly_recordCut
#print axioms record_hit
#print axioms record_span
end
end Erdos585.Switching
