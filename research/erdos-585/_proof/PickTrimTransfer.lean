/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimScale
/- Adapted from the Apache-2.0 implementation. Transfer of the host conditions and energy tests to
the unweighted graph represented by the rounded edge set. -/

namespace Erdos585.Common.TrimNear
open Bands Energy SimpleGraph Finset
noncomputable section
variable {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} {b : V → V → B}
    {m : ℕ} {D C : ℝ} {F : Finset (Sym2 V)}
    [DecidableRel (Split.sub F).Adj] (H : TrimNear G x y right b F m D C)
include H

private lemma sym_edges (p : V → V → ℝ) :
    (∑ v, ∑ u ∈ (Split.sub F).neighborFinset v, p v u) =
      ∑ i ∈ F, (p (x i) (y i) + p (y i) (x i)) := by
  have hh (v) : (Split.sub F).neighborFinset v = univ.filter ((Split.sub F).Adj v) := by
    ext u; simp
  have hinj : Function.Injective (fun i : ↥F => s(x i.val,y i.val)) := by
    intro i j hij
    exact Subtype.ext (((H.ends _ i.property).symm.trans hij).trans (H.ends _ j.property))
  have hne (i : ↥F) : x i.val ≠ y i.val := ((H.sub_edges _ _).mpr ⟨i,rfl⟩).ne
  simp_rw [hh,sum_filter]
  rw [← sum_attach F,attach_eq_univ,
    sum_oriented (Split.sub F) (fun i : ↥F => x i.val) (fun i => y i.val)
      H.sub_edges hinj hne p]

theorem buffer_transfer [DecidablePred right] {g₀ : ℕ} {T : ℝ}
    (Hctx : Context G right b m g₀ T) :
    Context (Split.sub F) right b m g₀ T ∧ Gap (Split.sub F) right C ∧
    ∀ f : V → ℝ, en F x y f = baseEn (Split.sub F) right f ∧
      ∀ Z : Finset V, en (F \ kept F x y Z) x y f ≤ zoneMass (Split.sub F) Z f := by
  have hle := Split.sub_le H.sub
  have hctx : Context (Split.sub F) right b m g₀ T := by
    refine ⟨Hctx.size,H.sub_sides,?_,?_⟩
    · intro v hv j
      apply le_trans _ (Hctx.blocks v hv j)
      apply Nat.cast_le.mpr
      apply card_le_card
      intro u hu
      obtain ⟨hu,hj⟩ := mem_filter.mp hu
      exact mem_filter.mpr ⟨(G.mem_neighborFinset _ _).mpr
        (hle ((SimpleGraph.mem_neighborFinset _ _ _).mp hu)),hj⟩
    · intro v hv p hcy hlen
      have hh := Hctx.cycle v hv (p.mapLe hle) (hcy.mapLe hle) (by simpa using hlen)
      rwa [Walk.edges_mapLe_eq_edges] at hh
  have he (f : V → ℝ) : en F x y f = baseEn (Split.sub F) right f := by
    obtain ⟨hex,hinj⟩ := links_exact H.sub_sides
    have hn (i : Links (Split.sub F) right) : Bands.leftEnd i ≠ Bands.rightEnd i := i.property.1.ne
    have h := H.sym_edges (fun v u => (f v-f u)^2)
    have hh (v) : (Split.sub F).neighborFinset v = univ.filter ((Split.sub F).Adj v) := by
      ext u; simp
    simp_rw [hh,sum_filter] at h
    rw [sum_oriented _ Bands.leftEnd Bands.rightEnd hex hinj hn (fun v u => (f v-f u)^2)] at h
    have hid (a b : ℝ) : (a-b)^2 + (b-a)^2 = 2*(a-b)^2 := by ring
    simp_rw [hid,← mul_sum] at h
    exact (mul_left_cancel₀ (by norm_num : (2:ℝ) ≠ 0) h).symm
  refine ⟨hctx,?_,fun f => ⟨he f,?_⟩⟩
  · intro f
    obtain ⟨z,hz⟩ := H.gap f
    have hv : vol F x y (fun v => f v - z) = ∑ v, ((Split.sub F).degree v:ℝ)*(f v-z)^2 := by
      rw [vol,← H.sym_edges (fun v _ => (f v-z)^2)]
      simp only [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree]
    rw [hv,he] at hz
    exact ⟨z,hz⟩
  · intro Z
    rw [zoneMass,H.sym_edges (fun v u => bit Z u*(f v-f u)^2)]
    let L := fun i => bit Z (y i)*(f (x i)-f (y i))^2 + bit Z (x i)*(f (y i)-f (x i))^2
    have hnn (i) : 0 ≤ L i := by
      unfold L bit
      split_ifs <;> positivity
    apply le_trans _ (show (∑ i ∈ F \ kept F x y Z, L i) ≤ ∑ i ∈ F, L i from
      sum_le_sum_of_subset_of_nonneg sdiff_subset (fun i _ _ => hnn i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
    by_cases hx : x i ∈ Z
    · unfold L
      rw [bit,bit,ite_eq_left hx,one_mul,sub_sq_comm (f (y i)) (f (x i))]
      exact le_add_of_nonneg_left (mul_nonneg (by split <;> norm_num) (sq_nonneg _))
    · have hy : y i ∈ Z := by
        by_contra hy
        exact hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hx⟩,mem_sdiff.mpr ⟨mem_univ _,hy⟩⟩)
      simp [L,bit,hx,hy]

#print axioms buffer_transfer
end
end Erdos585.Common.TrimNear
