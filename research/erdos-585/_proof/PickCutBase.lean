/- Apache-2.0. Transport cut balance in either direction between an
   induced graph and its edge set in the ambient vertex type. -/
import OrderWeave

namespace Erdos585.Weave
open Energy Common SimpleGraph Finset Bands Switching Separate Link
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T δ : ℝ} {g : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V}

theorem cut_of_balance
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i))
    (h : Balance H.edgeFinset x y univ (side p) d (1/20)) : CutOK H d := by
  have hside : Sides H.edgeFinset x y (side p) := fun i hi => by
    simp [side,(hp i hi).1,(hp i hi).2]
  obtain ⟨w,hw,hs⟩ := weight_flow hside h (by norm_num)
  apply cut_of_weights hw
  intro v
  rw [← incident_weight H x y he w v,← hs v,sum_filter]
  apply sum_congr rfl
  intro i hi
  have hnxy : x i ≠ y i := fun e => (hp i hi).1 (e.symm ▸ (hp i hi).2)
  by_cases hx : x i = v
  · have hy : y i ≠ v := fun h => hnxy (hx.trans h.symm)
    simp [grad,bit,hx,hy]
  · by_cases hy : y i = v <;> simp [grad,bit,hx,hy]

theorem inside_cut_iff (A : Finset V)
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i)) :
    CutOK (H.induce (↑A : Set V)) d ↔
    Balance (inside H.edgeFinset x y A) x y A (side p) d (1/20) := by
  let J := H.induce (↑A : Set V)
  let R := inside H.edgeFinset x y A
  let e : Sym2 ↥A → Sym2 V := Sym2.map Subtype.val
  have hinj : Function.Injective e := Sym2.map.injective Subtype.val_injective
  have hu (i : Sym2 ↥A) (hi : i ∈ J.edgeFinset) :
      e i ∈ H.edgeFinset ∧ x (e i) ∈ A ∧ y (e i) ∈ A := by
    induction i using Sym2.inductionOn with
    | _ v u =>
      have h : H.Adj v.val u.val := J.mem_edgeSet.mp (mem_edgeFinset.mp hi)
      have hm : e s(v,u) ∈ H.edgeFinset := mem_edgeFinset.mpr (H.mem_edgeSet.mpr h)
      refine ⟨hm,?_⟩
      have hk : s(x (e s(v,u)), y (e s(v,u))) = s(v.val,u.val) := he _ hm
      rcases Sym2.eq_iff.mp hk with ⟨hx,hy⟩|⟨hx,hy⟩
      · rw [hx,hy]; exact ⟨v.property,u.property⟩
      · rw [hx,hy]; exact ⟨u.property,v.property⟩
  have himage : J.edgeFinset.image e = R := by
    ext i
    constructor
    · intro hi
      obtain ⟨z, hz, rfl⟩ := mem_image.mp hi
      exact mem_filter.mpr (hu _ hz)
    · intro hi
      obtain ⟨hiF, hx, hy⟩ := mem_filter.mp hi
      let v : ↥A := ⟨x i, hx⟩
      let u : ↥A := ⟨y i, hy⟩
      have hadj : J.Adj v u := by
        change H.Adj (x i) (y i)
        rw [← H.mem_edgeSet, he i hiF]
        exact mem_edgeFinset.mp hiF
      refine mem_image.mpr ⟨s(v,u),mem_edgeFinset.mpr (J.mem_edgeSet.mpr hadj),he i hiF⟩
  let x' (i : Sym2 ↥A) : ↥A := if h : x (e i) ∈ A then ⟨x (e i), h⟩ else firstEnd i
  let y' (i : Sym2 ↥A) : ↥A := if h : y (e i) ∈ A then ⟨y (e i), h⟩ else lastEnd i
  have hx (i : Sym2 ↥A) (hi : i ∈ J.edgeFinset) : (x' i).val = x (e i) := by
    simp [x', (hu i hi).2.1]
  have hy (i : Sym2 ↥A) (hi : i ∈ J.edgeFinset) : (y' i).val = y (e i) := by
    simp [y', (hu i hi).2.2]
  have hsum (f : V → V → ℝ) :
      (∑ i ∈ R, f (x i) (y i)) = ∑ i ∈ J.edgeFinset, f (x' i).val (y' i).val := by
    rw [← himage, sum_image hinj.injOn]
    apply sum_congr rfl
    intro i hi
    rw [hx i hi, hy i hi]
  have hel (i : Sym2 ↥A) (hi : i ∈ J.edgeFinset) : s(x' i,y' i) = i := by
    apply hinj
    change s((x' i).val,(y' i).val) = e i
    rw [hx i hi, hy i hi, he _ (hu i hi).1]
  have hpl (i : Sym2 ↥A) (hi : i ∈ J.edgeFinset) : ¬p (x' i).val ∧ p (y' i).val := by
    rw [hx i hi, hy i hi]
    exact hp _ (hu i hi).1
  have transport (S : Finset ↥A) :
      (|flow R x y (S.image Subtype.val) - d * ∑ v ∈ S.image Subtype.val, side p v| ≤
        1/20 * cut R x y (S.image Subtype.val)) ↔
      (|flow J.edgeFinset x' y' S - d * ∑ v ∈ S, side (fun v : ↥A => p v.val) v| ≤
        1/20 * cut J.edgeFinset x' y' S) := by
    let T := S.image Subtype.val
    have hbit (v : ↥A) : bit T v.val = bit S v := by simp [T, bit]
    have hside : (∑ v ∈ T, side p v) = ∑ v ∈ S, side (fun u : ↥A => p u.val) v := by
      rw [show T = S.image Subtype.val from rfl, sum_image Subtype.val_injective.injOn]
      rfl
    rw [flow, cut, hsum (fun v u => bit T v - bit T u),
      hsum (fun v u => |bit T v - bit T u|),hside]
    simp only [hbit,flow,cut]
  constructor
  · intro h T hT
    let S : Finset ↥A := T.subtype (· ∈ A)
    have hi : S.image Subtype.val = T := by
      ext v
      simp only [mem_image,S,mem_subtype]
      exact ⟨fun ⟨i,h₁,h₂⟩ => h₂ ▸ h₁,fun hv => ⟨⟨v,hT hv⟩,hv,rfl⟩⟩
    rw [← hi]
    exact (transport S).mpr (h (fun v => p v.val) x' y' hel hpl S (subset_univ _))
  · intro h
    apply cut_of_balance (p:=fun i => p i.val) hel hpl
    intro S _
    apply (transport S).mp
    apply h
    intro v hv
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    exact i.property

#print axioms cut_of_balance
#print axioms inside_cut_iff
end
end Erdos585.Weave
