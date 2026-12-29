/- Apache-2.0. Normalize the weighted switching graph with its first coordinate
   on the right side of the prescribed matching. -/
import SpanCore
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I : Type} [Fintype I]

open Common
variable {V : Type} [DecidableEq V] {H : SimpleGraph V}
  {l r' : I ↪ V} {U : Finset V} {d T : ℝ} {σ : Equiv.Perm I} {Z : Finset I}
  {p : V → Prop} [DecidablePred p]

def Reserve (H : SimpleGraph V) (U : Finset V) (p : V → Prop) [DecidablePred p]
    (l r' : I ↪ V) (σ : Equiv.Perm I) (Z : Finset I) (d T : ℝ) :=
  ∃ (G : SimpleGraph ↥U) (_ : DecidableRel G.Adj) (w : Sym2 ↥U → ℝ) (D A : ℝ),
    0 < D ∧ (2/D)^4*d^3 ≤ 1 ∧ 1 ≤ 4*A ∧ 4*A ≤ T^4 ∧
    (∀ i j : ↥U, G.Adj i j → H.Adj i.val j.val ∧
      (∀ z, s(i.val,j.val) ≠ s(l z,r' z)) ∧
      (∀ z ∉ Z, s(i.val,j.val) ≠ s(l z,r' (σ z)))) ∧
    Gap G (fun i => ¬p i.val) A ∧
    (∀ z ∈ G.edgeFinset, |w z - 1| ≤ 1/2) ∧ ∀ i, ∑ j ∈ G.neighborFinset i, w s(i,j) = D

theorem kernel [Nonempty I] (hd : Reserve H U p l r' σ Z d T)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hl : ∀ i, ¬p (l i)) (hr : ∀ i, p (r' i))
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r' i = v) :
    ∃ (P : Matrix I I ℝ) (α A : ℝ), Chain P ∧ 0 ≤ α ∧ α^4*d^3 ≤ 1 ∧
      (∀ i j, P i j ≤ α) ∧
      (∀ i j, 0 < P i j → H.Adj (r' i) (l j) ∧ i ≠ j ∧
        ∀ z ∉ Z, s(r' i,l j) ≠ s(l z,r' (σ z))) ∧
      1 ≤ A ∧ A ≤ T^4 ∧ ∀ f g : I → ℝ, ∃ z : ℝ,
        (∑ i, (f i-z)^2) ≤ A * ∑ i, ∑ j, P i j * (f i-g j)^2 := by
  obtain ⟨G,_,w,D,A,hD,hα,hA,hA',he,hgap,hw,hs⟩ := hd
  let L : I ↪ ↥U := ⟨fun i => ⟨l i,(hu _).mpr (.inl ⟨i,rfl⟩)⟩,
    fun _ _ h => l.injective (congrArg Subtype.val h)⟩
  let R : I ↪ ↥U := ⟨fun i => ⟨r' i,(hu _).mpr (.inr ⟨i,rfl⟩)⟩,
    fun _ _ h => r'.injective (congrArg Subtype.val h)⟩
  let q : ↥U → Prop := fun i => ¬p i.val
  have hR (v : ↥U) : (∃ i, R i = v) ↔ ¬q v := by
    constructor
    · rintro ⟨i,rfl⟩
      exact not_not.mpr (hr i)
    · intro hv
      rcases (hu v.val).mp v.property with ⟨i,hi⟩|⟨i,hi⟩
      · exact (hv (show ¬ p v.val by rw [← hi]; exact hl i)).elim
      · exact ⟨i,Subtype.ext hi⟩
  have hL (v : ↥U) : (∃ i, L i = v) ↔ q v := by
    constructor
    · rintro ⟨i,rfl⟩
      exact hl i
    · intro hv
      rcases (hu v.val).mp v.property with ⟨i,hi⟩|⟨i,hi⟩
      · exact ⟨i,Subtype.ext hi⟩
      · exact (hv (hi ▸ hr i)).elim
  have hq (i j : ↥U) (hij : G.Adj i j) : q i ↔ ¬q j :=
    not_congr (hb _ _ (he i j hij).1)
  let P := Matrix.of fun i j => edgeP G w D (R i) (L j)
  obtain ⟨hrow,hcol⟩ := bip_sums R L hR hL hq (edgeP_rows hD hs)
  have hbounds (i j) := edgeP_bounds hD hw (R i) (L j)
  refine ⟨P,2/D,4*A,⟨fun i j => (hbounds i j).2.1.1,hrow,hcol⟩,by positivity,
    hα,fun i j => (hbounds i j).2.1.2.trans_eq (by ring),?_,hA,hA',
    bip_gap R L hR hL hD hw hs hgap (by linarith only [hA])⟩
  intro i j hij
  obtain ⟨hadj,havoid,havoid'⟩ := he _ _ ((hbounds i j).1.mp hij)
  refine ⟨hadj,?_,havoid'⟩
  rintro rfl
  exact havoid i Sym2.eq_swap

#print axioms kernel
end
end Erdos585.Weave
