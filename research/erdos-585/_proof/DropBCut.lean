/- Apache-2.0. Shift a balanced signed demand out of B in one step.
   The oriented terms from an edge internal to B cancel exactly. -/
import DropBMass
namespace Erdos585.Weave
open Common Energy Bands Switching Link Wiring Finset Matrix SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {B : Finset V} {d : ℝ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]

theorem drop_oriented (hexy : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) (q : V → V → ℝ) :
    (∑ v, ∑ w ∈ H.neighborFinset v, q v w) =
      ∑ i ∈ H.edgeFinset, (q (x i) (y i) + q (y i) (x i)) := by
  let X (i : ↥H.edgeFinset) := x i.val
  let Y (i : ↥H.edgeFinset) := y i.val
  have eq (i : ↥H.edgeFinset) : s(X i,Y i) = i.val := hexy _ i.property
  have hj : Function.Injective (fun i => s(X i,Y i)) := by
    intro i j he
    exact Subtype.ext ((eq i).symm.trans (he.trans (eq j)))
  have he (v w : V) : H.Adj v w ↔ ∃ i, s(X i,Y i) = s(v,w) := by
    constructor
    · intro h
      exact ⟨⟨s(v,w),mem_edgeFinset.mpr (H.mem_edgeSet.mpr h)⟩,hexy _ (mem_edgeFinset.mpr
        (H.mem_edgeSet.mpr h))⟩
    · rintro ⟨i,hi⟩
      rw [← H.mem_edgeSet,← hi,eq]
      exact mem_edgeFinset.mp i.property
  have hn (i) : X i ≠ Y i := ((he _ _).mpr ⟨i,rfl⟩).ne
  have hh (v) : H.neighborFinset v = univ.filter (H.Adj v) := by ext; simp
  simp_rw [hh,sum_filter]
  rw [← sum_attach H.edgeFinset,attach_eq_univ]
  exact sum_oriented H X Y he hj hn q

theorem drop_mass_cut (hexy : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) (S : Finset V) :
    massEn H (bit S) = cut H.edgeFinset x y S := by
  rw [massEn,drop_oriented hexy (fun v w => (bit S v-bit S w)^2),← cut_bit,
    div_eq_iff (by norm_num : (2:ℝ) ≠ 0),en,sum_mul]
  exact sum_congr rfl fun i _ => by ring

omit [Fintype V] [DecidableEq V] in
private lemma drop_level (hl : Level B p) : (∑ v ∈ B, side p v) = 0 := by
  have he (v : V) : side p v = (if ¬p v then (1:ℝ) else 0) - (if p v then 1 else 0) := by
    by_cases h : p v <;> simp [side,h]
  simp_rw [he]
  rw [sum_sub_distrib,← sum_filter,← sum_filter,sum_const,sum_const,hl,sub_self]

private lemma drop_demand (hd : 0 ≤ d) (hg : ∀ v, d/2 ≤ (H.degree v:ℝ)) (hl : Level B p)
    (S : Finset V) (t : ℝ) :
    d*|∑ v ∈ S ∩ B, side p v| ≤ 2*∑ v ∈ B, ∑ _i ∈ H.neighborFinset v, |bit S v-t| := by
  have eq : (∑ v ∈ S ∩ B, side p v) = ∑ v ∈ B, (bit S v-t)*side p v := by
    simp_rw [sub_mul]
    rw [sum_sub_distrib,← mul_sum,drop_level hl,mul_zero,sub_zero,inter_comm,
      ← filter_mem_eq_inter,sum_filter]
    simp [bit]
  rw [eq]
  refine (mul_le_mul_of_nonneg_left (abs_sum_le_sum_abs _ _) hd).trans ?_
  rw [mul_sum,mul_sum]
  apply sum_le_sum
  intro v _
  rw [abs_mul,show |side p v| = 1 by unfold side; split <;> norm_num,mul_one,sum_const,
    nsmul_eq_mul,card_neighborFinset_eq_degree,← mul_assoc]
  exact mul_le_mul_of_nonneg_right (by linarith only [hg v]) (abs_nonneg _)

private lemma shift (hexy : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (B U S : Finset V) (t : ℝ) :
    (∑ v ∈ B, ∑ _i ∈ H.neighborFinset v, |bit S v-t|) ≤
      cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S +
      ∑ v ∈ B, ∑ i ∈ H.neighborFinset v, |bit S i-t| := by
  let f v := |bit S v-t|
  let K := kept H.edgeFinset x y (U ∪ B)
  let r i := bit B (x i) * (f (x i)-f (y i)) + bit B (y i) * (f (y i)-f (x i))
  have hK : K ⊆ H.edgeFinset := filter_subset _ _
  have hzero : ∑ i ∈ K, r i = 0 := by
    apply sum_eq_zero
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    have hx' : x i ∉ B := fun h => (mem_sdiff.mp hx).2 (mem_union_right _ h)
    have hy' : y i ∉ B := fun h => (mem_sdiff.mp hy).2 (mem_union_right _ h)
    simp [r,bit,hx',hy']
  have hcross (i) : r i ≤ |bit S (x i)-bit S (y i)| := by
    have hi : f (x i)-f (y i) ≤ |bit S (x i)-bit S (y i)| := by
      simpa [f] using abs_sub_abs_le_abs_sub (bit S (x i)-t) (bit S (y i)-t)
    have hj : f (y i)-f (x i) ≤ |bit S (x i)-bit S (y i)| := by
      rw [abs_sub_comm]
      simpa [f] using abs_sub_abs_le_abs_sub (bit S (y i)-t) (bit S (x i)-t)
    unfold r
    by_cases hx : x i ∈ B <;> by_cases hy : y i ∈ B <;>
      simp only [bit,hx,hy,ite_false,ite_true,one_mul,zero_mul] at * <;>
      linarith only [hi,hj]
  rw [← sub_le_iff_le_add,← sum_sub_distrib]
  have heq : (∑ v ∈ B, ((∑ _i ∈ H.neighborFinset v, f v) -
      ∑ i ∈ H.neighborFinset v, f i)) = ∑ i ∈ H.edgeFinset, r i := by
    rw [← drop_oriented hexy (fun v w => bit B v * (f v-f w))]
    simp_rw [← mul_sum,sum_sub_distrib]
    simp [bit]
  rw [heq,← sum_sdiff (f:=r) hK,hzero,add_zero]
  exact sum_le_sum fun i _ => hcross i

theorem drop_neighbour (hd : 0 ≤ d) (hg : ∀ v, d/2 ≤ (H.degree v:ℝ))
    (hl : Level B p) (hexy : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (U S : Finset V) (z : ℝ) :
    d*|∑ v ∈ S ∩ B, side p v| ≤
       8*(∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (bit S i-z)^2) +
       2*cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S := by
  let t := if z ≤ 1/2 then (0:ℝ) else 1
  have he (i) : |bit S i-t| ≤ 4*(bit S i-z)^2 := by
    unfold bit t
    split_ifs <;> norm_num <;> nlinarith
  have he' : (∑ v ∈ B, ∑ i ∈ H.neighborFinset v, |bit S i-t|) ≤
      4*(∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (bit S i-z)^2) := by
    rw [mul_sum]
    apply sum_le_sum
    intro v _
    rw [mul_sum]
    exact sum_le_sum fun i _ => he i
  linarith only [drop_demand hd hg hl S t,shift hexy B U S t,he']

#print axioms drop_neighbour
end
end Erdos585.Weave
