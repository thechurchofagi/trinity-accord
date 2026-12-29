/- Apache-2.0. Two sets of endpoint labels and one moving label.
   Overlap of sets records the two labels of a singleton. -/
import TurnMotion
import TurnBranch
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}

def mark (A : Finset V) (i : V) : ℕ := if i ∈ A then 1 else 0

def Fits (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V) (Y₀ : Ed V) (A D L : Finset V) :=
  ∃ Y : Ed V, Motion H W Y₀ Y ∧ Y ⊆ H.edgeFinset ∧
    (∀ ⦃u⦄ (p : (Split.sub Y).Walk u u), ¬p.IsCycle) ∧
    ∀ i, countAt Y i + mark A i + mark D i + mark L i = 2 * mark W i

def Joined (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V) (Y₀ : Ed V) (A D : Finset V) :=
  ∃ D' ⊆ D, Fits H W Y₀ A D' ∅

theorem begin_forest (hf : Shape H W S Y₀) (hs : S ⊆ W) :
    Fits H W Y₀ S ∅ ∅ := by
  obtain ⟨he,hd,ha⟩ := hf
  refine ⟨Y₀,.start,he,ha,fun i => ?_⟩
  by_cases hi : i ∈ S
  · simp [hd,mark,hi,hs hi]
  · by_cases h : i ∈ W <;> simp [hd,mark,hi,h]

theorem Fits.finish (h : Fits H W Y₀ ∅ D ∅) : D ⊆ W ∧ ∃ Y, Motion H W Y₀ Y ∧ Shape H W D Y := by
  obtain ⟨Y,hm,he,ha,hdeg⟩ := h
  have hd (i) := hdeg i
  simp only [mark,notMem_empty,↓reduceIte,add_zero] at hd
  have hs : D ⊆ W := by
    intro i hi
    by_contra hn
    have h := hd i
    simp [hi,hn] at h
  refine ⟨hs,Y,hm,he,fun i => ?_,ha⟩
  have h := hd i
  by_cases hi : i ∈ D
  · simp [hi,hs hi] at h ⊢
    omega
  · by_cases hw : i ∈ W <;> simp [hi,hw] at h ⊢ <;> omega

omit [Fintype V] in
lemma mark_more (hx : x ∉ A) (i : V) :
    mark (insert x A) i = mark A i + mark {x} i := by
  by_cases h : i = x
  · subst i; simp [mark,hx]
  · simp [mark,h]

theorem Fits.take (h : Fits H W Y₀ (insert x A) D ∅) (hx : x ∉ A) :
    Fits H W Y₀ A D {x} := by
  obtain ⟨Y,hm,he,ha,hd⟩ := h
  refine ⟨Y,hm,he,ha,fun i => ?_⟩
  have hi := hd i
  rw [mark_more hx,show mark ∅ i = 0 by simp [mark]] at hi
  omega

theorem Fits.put (h : Fits H W Y₀ A D {x}) (hx : x ∉ D) :
    Fits H W Y₀ A (insert x D) ∅ := by
  obtain ⟨Y,hm,he,ha,hd⟩ := h
  refine ⟨Y,hm,he,ha,fun i => ?_⟩
  rw [mark_more hx,show mark ∅ i = 0 by simp [mark]]
  have hi := hd i
  omega

#print axioms begin_forest
#print axioms Fits.finish
end Erdos585.Separate
