/- Apache-2.0. Process every original endpoint exactly once. An isolated
   pivot has two other labels, one pending and one completed. The join
   consumes the completed label and leaves the pending one in place. -/
import TurnChoose
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section


theorem process
    (hg : Split.NoShort H (4*h+4))
    (hdeg : ∀ i ∈ W, b+2 ≤ #(H.neighborFinset i ∩ W))
    (hb : 0 < b) (hq : 0 < q) (hs : 1 ≤ (b:ℝ)^s)
    (hn : (Fintype.card V:ℝ) < Real.exp (((b:ℝ)^s / 4) / q))
    (hR : ∀ z, (#(R z):ℝ) ≤ q) (hrefl : ∀ i, i ∈ R i)
    (hsym : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (ht : ∀ x ∈ A, s ≤ τ x ∧ τ x ≤ h)
    (hf : Fits H W Y₀ A D ∅) (ha : Apart R D) (hp : Safe H R b s τ q A D) :
    ∃ E : Finset V, Apart R E ∧ Fits H W Y₀ ∅ E ∅ := by
  induction A using Finset.induction_on generalizing D with
  | empty => exact ⟨D,ha,hf⟩
  | @insert x A hx ih =>
    have ht' := fun i (hi : i ∈ A) => ht i (mem_insert_of_mem hi)
    obtain ⟨hl,hu⟩ := ht x (mem_insert_self ..)
    rcases candidates hg hdeg hl hu (hp.free hq hs hn) (hf.take hx) with hj|⟨E,hE,he,hz⟩
    · obtain ⟨D',hd',hf'⟩ := hj
      exact ih ht' hf' (ha.sub hd') (hp.drop hq hd')
    · have hd (z) (h : z ∈ E) : z ∉ D :=
        fun h' => (hz z h).1 (mem_biUnion.mpr ⟨z,h',hrefl z⟩)
      obtain ⟨z,he',hs'⟩ := hp.choose hx hb hq hR hE he hd
      exact ih ht' ((hz z he').2.put (hd z he')) (ha.add hsym (hz z he').1) hs'

def Result (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V)
    (R : V → Finset V) (Y₀ : Ed V) :=
  ∃ (D : Finset V) (Y : Ed V), D ⊆ W ∧ Apart R D ∧ Motion H W Y₀ Y ∧ Shape H W D Y

theorem separate
    (hg : Split.NoShort H (4*h+4))
    (hdeg : ∀ i ∈ W, b+2 ≤ #(H.neighborFinset i ∩ W))
    (hb : 0 < b) (hq : 0 < q) (hs : 1 ≤ (b:ℝ)^s)
    (hn : (Fintype.card V:ℝ) < Real.exp (((b:ℝ)^s / 4) / q))
    (hR : ∀ z, (#(R z):ℝ) ≤ q) (hrefl : ∀ i, i ∈ R i)
    (hsym : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (ht : ∀ x ∈ A, s ≤ τ x ∧ τ x ≤ h)
    (hm : ∀ i, (∑ x ∈ A, budget H R b s (τ x) x i) ≤ 1/16)
    (hf : Shape H W A Y₀) (hw : A ⊆ W) : Result H W R Y₀ := by
  obtain ⟨E,ha,hf'⟩ := process hg hdeg hb hq hs hn hR hrefl hsym ht
    (begin_forest hf hw) (by simp [Apart]) (begin_safe hq hm)
  obtain ⟨he,Y,hy,hsh⟩ := hf'.finish
  exact ⟨E,Y,he,ha,hy,hsh⟩

#print axioms process
#print axioms separate
end
end Erdos585.Separate
