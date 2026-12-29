/- Apache-2.0. Energy and cut extension through a deleted set, followed
   by transfer of the weighted Poincaré inequality. -/
import State

namespace Erdos585.Common
open Energy Finset
noncomputable section
variable {V I : Type*} [Fintype V] [DecidableEq V] [DecidableEq I]

/-- Edges with both endpoints outside the deleted set. -/
def kept (F : Finset I) (x y : I → V) (Z : Finset V) :=
  inside F x y (univ \ Z)

/-- The low part controls the energy on removed edges. The two volume
    inequalities count surviving endpoints of crossing edges and both
    endpoints of edges internal to the deleted set, respectively. -/
structure EraseControl (F : Finset I) (x y : I → V) (Z : Finset V) (η : ℝ) : Prop where
  nonneg : 0 ≤ η
  low : ∀ f : V → ℝ, ∃ g : V → ℝ,
    vol F x y (f-g) ≤ 2 * en F x y f ∧
    en (F \ kept F x y Z) x y g ≤ η * en F x y f
  outer : ∀ h : V → ℝ,
    (∑ i ∈ F \ kept F x y Z,
      ((if x i ∈ Z then 0 else (h (x i))^2) + (if y i ∈ Z then 0 else (h (y i))^2))) ≤
      η * vol F x y h
  inner : ∀ h : V → ℝ, vol (inside F x y Z) x y h ≤ η * vol F x y h

private lemma cross_cost (r g h f : ℝ) (hr : (r-g)^2 ≤ (f-g)^2) :
    (r-f)^2 ≤ 8 * ((g-h)^2 + (f-h)^2) := by
  linarith only [hr,sq_nonneg (r+f-2*g),sq_nonneg (g+f-2*h)]

private lemma inner_cost (r s g h f e : ℝ)
    (hr : (r-g)^2 ≤ (f-g)^2) (hs : (s-h)^2 ≤ (e-h)^2) :
    (r-s)^2 ≤ 8 * ((g-h)^2 + ((f-g)^2 + (e-h)^2)) := by
  have h₁ : (r-s)^2 ≤ 2*((g-h)^2 + ((r-g)-(s-h))^2) := by
    linarith only [sq_nonneg ((g-h)-((r-g)-(s-h)))]
  have h₂ : ((r-g)-(s-h))^2 ≤ 2*((r-g)^2 + (s-h)^2) := by
    linarith only [sq_nonneg ((r-g)+(s-h))]
  linarith only [h₁,h₂,hr,hs,sq_nonneg (g-h),sq_nonneg (f-g),sq_nonneg (e-h)]

variable {F : Finset I} {x y : I → V} {Z : Finset V} {η C : ℝ}

/-- Compare an extension f with the competitor r obtained by rounding g to
    a nearest allowed value at each deleted vertex. On crossing edges the
    surviving endpoint itself supplies a candidate for the rounding. -/
private lemma compare_round (f g r : V → ℝ)
    (hkeep : ∀ v, v ∉ Z → r v = f v)
    (hround : ∀ v ∈ Z, ∀ u, (r v - g v)^2 ≤ (f u - g v)^2) :
    en (F \ kept F x y Z) x y r ≤ 8 *
      (en (F \ kept F x y Z) x y g +
      (∑ i ∈ F \ kept F x y Z,
        ((if x i ∈ Z then 0 else ((f-g) (x i))^2) +
         (if y i ∈ Z then 0 else ((f-g) (y i))^2))) +
      vol (inside F x y Z) x y (f-g)) := by
  let E := F \ kept F x y Z
  have eq : inside F x y Z = E.filter (fun i => x i ∈ Z ∧ y i ∈ Z) := by
    ext i
    simp only [E,kept,inside,mem_filter,mem_sdiff,mem_univ,true_and]
    tauto
  unfold vol en
  rw [eq,sum_filter,← sum_add_distrib,← sum_add_distrib,mul_sum]
  apply sum_le_sum
  intro i hi
  obtain ⟨hiF,hiR⟩ := mem_sdiff.mp hi
  by_cases hx : x i ∈ Z
  · by_cases hy : y i ∈ Z
    · simpa only [hx,hy,ite_true,and_self,Pi.sub_apply,zero_add,add_zero] using
        inner_cost _ _ _ _ _ _ (hround (x i) hx (x i)) (hround (y i) hy (y i))
    · simpa only [hx,hy,ite_true,ite_false,and_false,Pi.sub_apply,zero_add,add_zero,
        hkeep (y i) hy] using cross_cost _ _ (g (y i)) _ (hround (x i) hx (y i))
  · by_cases hy : y i ∈ Z
    · simp only [hx,hy,ite_true,ite_false,false_and,Pi.sub_apply,add_zero,hkeep (x i) hx]
      linarith only [cross_cost _ _ (g (x i)) _ (hround (y i) hy (x i))]
    · exact (hiR (mem_filter.mpr ⟨hiF,mem_sdiff.mpr ⟨mem_univ _,hx⟩,
        mem_sdiff.mpr ⟨mem_univ _,hy⟩⟩)).elim

namespace EraseControl
variable (H : EraseControl F x y Z η)
include H

/-- Minimize removed energy over a finite alphabet of values. In particular
    this works without changing the alphabet of a two-valued function. -/
theorem finite_extension (f : V → ℝ) (U : Finset ℝ) (hf : ∀ v, f v ∈ U) :
    ∃ h : V → ℝ, (∀ v, h v ∈ U) ∧ (∀ v, v ∉ Z → h v = f v) ∧
      en (F \ kept F x y Z) x y h ≤ 40 * η * en F x y h := by
  classical
  let E := F \ kept F x y Z
  let ext (a : V → ↥U) (v : V) := if v ∈ Z then (a v).val else f v
  have hne : (univ : Finset (V → ↥U)).Nonempty :=
    ⟨fun v => ⟨f v,hf v⟩,mem_univ _⟩
  obtain ⟨a,_,hmin⟩ := exists_min_image univ (fun a => en E x y (ext a)) hne
  let h := ext a
  have hu (v : V) : h v ∈ U := by
    unfold h ext
    split
    · exact (a v).property
    · exact hf v
  have hk (v : V) (hv : v ∉ Z) : h v = f v := by simp [h,ext,hv]
  refine ⟨h,hu,hk,?_⟩
  obtain ⟨g,hvol,hen⟩ := H.low h
  have nearest (v : V) : ∃ b : ↥U, ∀ u, (b.val - g v)^2 ≤ (h u - g v)^2 := by
    obtain ⟨b,hb,hm⟩ := exists_min_image U (fun z => (z-g v)^2) ⟨h v,hu v⟩
    exact ⟨⟨b,hb⟩,fun u => hm (h u) (hu u)⟩
  choose b hb using nearest
  have hr : ∀ v ∈ Z, ∀ u, (ext b v - g v)^2 ≤ (h u - g v)^2 := by
    intro v hv u
    simpa only [ext,ite_eq_left hv] using hb v u
  have hr' : ∀ v, v ∉ Z → ext b v = h v := by
    intro v hv
    simp [ext,hk v hv,hv]
  apply (hmin b (mem_univ b)).trans
  apply (compare_round h g (ext b) hr' hr).trans
  have hlo := mul_le_mul_of_nonneg_left hvol H.nonneg
  linarith only [hen,H.outer (h-g),H.inner (h-g),hlo]

/-- A real extension keeps the prescribed values off Z and loses at most
    a fraction 40η of its energy when restricted to surviving edges. -/
theorem extend (f : V → ℝ) :
    ∃ h : V → ℝ, (∀ v, v ∉ Z → h v = f v) ∧
      en (F \ kept F x y Z) x y h ≤ 40 * η * en F x y h := by
  obtain ⟨h,_,he,hl⟩ := H.finite_extension f (univ.image f) (fun v => mem_image_of_mem _ (mem_univ v))
  exact ⟨h,he,hl⟩

/-- A cut on the surviving vertices extends to a cut on all vertices
    with the same bound on the fraction of lost crossing edges. -/
theorem extend_cut (S : Finset V) (hS : S ⊆ univ \ Z) :
    ∃ T : Finset V, T ∩ (univ \ Z) = S ∧
      cut (F \ kept F x y Z) x y T ≤ 40 * η * cut F x y T := by
  have hf (v : V) : bit S v ∈ ({0,1} : Finset ℝ) := by
    unfold bit
    split <;> simp
  obtain ⟨h,hu,he,hl⟩ := H.finite_extension (bit S) {0,1} hf
  let T := univ.filter (fun v => h v = 1)
  have ht : h = bit T := by
    funext v
    rcases mem_insert.mp (hu v) with hv | hv
    · simp [bit,T,hv]
    · simp [bit,T,mem_singleton.mp hv]
  refine ⟨T,?_,?_⟩
  · ext v
    by_cases hv : v ∈ Z
    · have hn : v ∉ S := fun h => (mem_sdiff.mp (hS h)).2 hv
      simp [hv,hn]
    · simp [T,hv,he v hv,bit]
  · rw [ht,cut_bit,cut_bit] at hl
    exact hl

theorem poincare (hη : η ≤ 1/80) (hC : 0 ≤ C) (hp : Poincare F x y C) :
    Poincare (kept F x y Z) x y (2*C) := by
  intro f
  obtain ⟨h,he,hl⟩ := H.extend f
  obtain ⟨a,ha⟩ := hp h
  refine ⟨a,?_⟩
  let R := kept F x y Z
  have hr : R ⊆ F := filter_subset _ _
  have ends (i : I) (hi : i ∈ R) : h (x i) = f (x i) ∧ h (y i) = f (y i) :=
    ⟨he _ (mem_sdiff.mp (mem_filter.mp hi).2.1).2,
     he _ (mem_sdiff.mp (mem_filter.mp hi).2.2).2⟩
  have hv : vol R x y (fun v => f v - a) ≤ vol F x y (fun v => h v - a) := by
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg hr
      (fun _ _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)))
    apply le_of_eq
    apply sum_congr rfl
    intro i hi
    simp only [(ends i hi).1,(ends i hi).2]
  have heq : en R x y h = en R x y f := by
    apply sum_congr rfl
    intro i hi
    rw [(ends i hi).1,(ends i hi).2]
  have hs : en (F \ R) x y h + en R x y h = en F x y h := sum_sdiff hr
  have hm : en F x y h ≤ 2 * en R x y f := by
    change en (F \ R) x y h ≤ _ at hl
    linarith only [hl,hs,heq,mul_le_mul_of_nonneg_right hη (en_pos F x y h)]
  apply (hv.trans ha).trans
  rw [mul_comm 2 C, mul_assoc]
  exact mul_le_mul_of_nonneg_left hm hC

#print axioms finite_extension
#print axioms extend
#print axioms extend_cut
#print axioms poincare
end EraseControl
end
end Erdos585.Common
