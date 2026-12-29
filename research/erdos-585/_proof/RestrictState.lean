/- Apache-2.0. Transport a surviving edge set to the retained vertex type. -/
import InduceCore
import State

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]

/-- All edge sums are preserved on restriction to the retained vertices.
Endpoints outside the restricted edge set are immaterial. -/
theorem restrict_state (G : SimpleGraph V) [DecidableRel G.Adj]
    (x y : Sym2 V → V) (right : V → Prop) [DecidablePred right] (b : V → V → B)
    (F : Finset (Sym2 V)) {m : ℕ} {D C : ℝ} (hf : F ⊆ G.edgeFinset)
    (he : ∀ i ∈ F, s(x i,y i) = i) (hs : ∀ i ∈ F, ¬right (x i) ∧ right (y i))
    (hb : ∀ j, Split.deg F (blockOf x y b) j ≤ m)
    (A : Finset V) (hp : Poincare (inside F x y A) x y C)
    (ha : Balance (inside F x y A) x y A (side right) D (tau D)) :
    let J := G.induce (↑A : Set V)
    ∃ x' y' : Sym2 ↥A → ↥A, ∃ U : Finset (Sym2 ↥A),
      State J x' y' (fun v => right v.val) (fun v u => b v.val u.val) U m D C ∧
      U.image (Sym2.map Subtype.val) = inside F x y A := by
  intro J
  let R := inside F x y A
  let e : Sym2 ↥A → Sym2 V := Sym2.map Subtype.val
  have hinj : Function.Injective e := Sym2.map.injective Subtype.val_injective
  let U := J.edgeFinset.filter fun i => e i ∈ R
  have himage : U.image e = R := by
    ext i
    constructor
    · intro hi
      obtain ⟨z, hz, rfl⟩ := mem_image.mp hi
      exact (mem_filter.mp hz).2
    · intro hi
      obtain ⟨hiF, hx, hy⟩ := mem_filter.mp hi
      let v : ↥A := ⟨x i, hx⟩
      let u : ↥A := ⟨y i, hy⟩
      have hadj : J.Adj v u := by
        change G.Adj (x i) (y i)
        rw [← G.mem_edgeSet, he i hiF]
        exact mem_edgeFinset.mp (hf hiF)
      have heq : e s(v,u) = i := he i hiF
      refine mem_image.mpr ⟨s(v,u), mem_filter.mpr ⟨?_, heq.symm ▸ hi⟩, heq⟩
      exact mem_edgeFinset.mpr (J.mem_edgeSet.mpr hadj)
  let x' (i : Sym2 ↥A) : ↥A := if h : x (e i) ∈ A then ⟨x (e i), h⟩ else firstEnd i
  let y' (i : Sym2 ↥A) : ↥A := if h : y (e i) ∈ A then ⟨y (e i), h⟩ else lastEnd i
  have hu (i : Sym2 ↥A) (hi : i ∈ U) :
      e i ∈ F ∧ x (e i) ∈ A ∧ y (e i) ∈ A := mem_filter.mp (mem_filter.mp hi).2
  have hx (i : Sym2 ↥A) (hi : i ∈ U) : (x' i).val = x (e i) := by
    simp [x', (hu i hi).2.1]
  have hy (i : Sym2 ↥A) (hi : i ∈ U) : (y' i).val = y (e i) := by
    simp [y', (hu i hi).2.2]
  have hsum (g : V → V → ℝ) :
      (∑ i ∈ inside F x y A, g (x i) (y i)) = ∑ i ∈ U, g (x' i).val (y' i).val := by
    change (∑ i ∈ R, g (x i) (y i)) = _
    rw [← himage, sum_image hinj.injOn]
    apply sum_congr rfl
    intro i hi
    rw [hx i hi, hy i hi]
  refine ⟨x', y', U, ⟨filter_subset _ _, ?_, ?_, ?_, ?_, ?_⟩, himage⟩
  · intro i hi
    apply hinj
    change s((x' i).val,(y' i).val) = e i
    rw [hx i hi, hy i hi, he _ (hu i hi).1]
  · intro i hi
    rw [hx i hi, hy i hi]
    exact hs _ (hu i hi).1
  · rintro ⟨v, j⟩
    apply le_trans _ (hb (v.val, j))
    apply card_le_card_of_injOn e _ hinj.injOn
    intro i hi
    obtain ⟨hi, hij⟩ := mem_filter.mp hi
    obtain ⟨h₁, h₂⟩ := Prod.mk.inj hij
    refine mem_filter.mpr ⟨(hu i hi).1, ?_⟩
    unfold blockOf
    rw [← hx i hi, ← hy i hi]
    exact Prod.ext (congrArg Subtype.val h₁) h₂
  · intro f
    let g (v : V) := if hv : v ∈ A then f ⟨v,hv⟩ else 0
    have hg (v : ↥A) : g v.val = f v := by simp [g, v.property]
    obtain ⟨a, h⟩ := hp g
    refine ⟨a, ?_⟩
    rw [vol, en, hsum (fun v u => (g v-a)^2 + (g u-a)^2),
      hsum (fun v u => (g v-g u)^2)] at h
    simp only [hg] at h
    exact h
  · intro S _
    let T := S.image Subtype.val
    have hT : T ⊆ A := by
      intro v hv
      obtain ⟨z, _, rfl⟩ := mem_image.mp hv
      exact z.property
    have hbit (v : ↥A) : bit T v.val = bit S v := by
      simp [T, bit]
    have h := ha T hT
    rw [flow, cut, hsum (fun v u => bit T v - bit T u),
      hsum (fun v u => |bit T v - bit T u|)] at h
    have hside : (∑ v ∈ T, side right v) = ∑ v ∈ S, side (fun u : ↥A => right u.val) v := by
      rw [show T = S.image Subtype.val from rfl, sum_image Subtype.val_injective.injOn]
      rfl
    rw [hside] at h
    simp only [hbit] at h
    exact h

#print axioms restrict_state
end Erdos585.Common
