/- Apache-2.0. Separation of all endpoints in a single spanning linear
   forest. The graph relation is required only on the induced vertex set. -/
import TurnSeparate
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

variable {I : Type} {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I}
    {d T : ℝ} {u : ℕ}

def Related (W : Finset V) (K : ℝ) (R : V → Finset V) :=
  (∀ i ∈ W, i ∈ R i) ∧ (∀ i ∈ W, ∀ j ∈ W, i ∈ R j ↔ j ∈ R i) ∧
    ∀ i ∈ W, (#(R i ∩ W):ℝ) ≤ K^2000

def Separated (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V) (R : V → Finset V) :=
  ∃ D ⊆ W, Apart R D ∧ Forest H D (univ \ W) ∧ Outside H D (univ \ W)

theorem Result.done (h : Result H W R Y₀) : Separated H W R := by
  obtain ⟨D,Y,hd,ha,_,hy⟩ := h
  have hs : Disjoint D (univ \ W) :=
    disjoint_left.mpr fun _ hx hi => (mem_sdiff.mp hi).2 (hd hx)
  exact ⟨D,hd,ha,hy.forest,forest_outside H hy.1 hy.2.1 hs hy.2.2⟩

set_option maxRecDepth 32000 in
theorem lemma81_motion
    (hd : 2^400 ≤ d) (ht : 2 ≤ T) (hu : 0 < u) (hk : T^10000 ≤ d^u)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H (4*(10000000*u)+4))
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ))
    (hcov : BallCover H l r σ Z (d^u) u)
    (hsep : ∀ i j, l i ≠ r j)
    (hw : ∀ v, v ∈ W ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hr : Related W (d^u) R) :
    let S := ExpCut.ends l (σ.toEmbedding.trans r) Z
    (∃ Y₀, Shape H W S Y₀) ∧ (∀ Y₀, Shape H W S Y₀ → Result H W R Y₀) := by
  intro S
  have hsub : S ⊆ W := by
    intro v hv
    apply (hw v).mpr
    rcases mem_union.mp hv with h|h
    · obtain ⟨i,_,he⟩ := mem_image.mp h
      exact .inl ⟨i,he⟩
    · obtain ⟨i,_,he⟩ := mem_image.mp h
      exact .inr ⟨σ i,he⟩
  refine ⟨start_forest hcov hsep hw,?_⟩
  intro Y hY
  obtain ⟨X,Z',hdis,he,hx,hz⟩ := hcov.2
  have hq : 1 ≤ (d^u)^2000 := one_le_pow₀ ((one_le_pow₀ (one_le_two.trans ht)).trans hk)
  obtain ⟨hr',hrefl,hsym⟩ := restrict_valid hq hr.2.2 hr.1 hr.2.1
  exact (two_depths hd ht hu hk hn hg hmax hmin hr' hrefl hsym hdis he hx hz hY hsub).restore

set_option maxRecDepth 32000 in
theorem lemma81
    (hd : 2^400 ≤ d) (ht : 2 ≤ T) (hu : 0 < u) (hk : T^10000 ≤ d^u)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H (4*(10000000*u)+4))
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ))
    (hcov : BallCover H l r σ Z (d^u) u)
    (hsep : ∀ i j, l i ≠ r j)
    (hw : ∀ v, v ∈ W ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hr : Related W (d^u) R) :
    Separated H W R := by
  obtain ⟨⟨Y,hY⟩,hf⟩ := lemma81_motion hd ht hu hk hn hg hmax hmin hcov hsep hw hr
  exact (hf Y hY).done

#print axioms Result.done
#print axioms lemma81_motion
#print axioms lemma81
end
end Erdos585.Separate
