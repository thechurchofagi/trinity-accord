/- Apache-2.0. Compute the demand, its one-step average and its deterministic
   bounds from degree control, neighbor counts and the two surviving side sizes. -/
import EraseBalance

namespace Erdos585.Common
open Energy Finset Rademacher
noncomputable section
variable {V I : Type*} [DecidableEq V]

def degAt (F : Finset I) (x y : I → V) (v : V) := vol F x y (bit {v})

/-- Sum over neighbors with edge multiplicity, in both orientations. -/
def neighborSum (F : Finset I) (x y : I → V) (g : V → ℝ) (v : V) :=
  ∑ i ∈ F, ((if x i = v then g (y i) else 0) + (if y i = v then g (x i) else 0))

def erasePotential (F : Finset I) (x y : I → V) (right : V → Prop) [DecidablePred right]
    (Z : Finset V) (D : ℝ) (v : V) :=
  side right v * (1 - (if v ∈ Z then 0 else D / degAt F x y v))

def eraseSource (F : Finset I) (x y : I → V) (right : V → Prop) [DecidablePred right]
    (Z : Finset V) (D : ℝ) (v : V) :=
  neighborSum F x y (erasePotential F x y right Z D) v / degAt F x y v

variable [Fintype V]

/-- The remaining left and right sides have the same cardinality.
    Every vertex has at most a ρ fraction of its neighbors in Z. -/
structure DemandData (F : Finset I) (x y : I → V) (right : V → Prop)
    [DecidablePred right] (Z : Finset V) (D ρ : ℝ) : Prop where
  sides : Sides F x y (side right)
  pos : 0 < D
  nonneg : 0 ≤ ρ
  small : ρ ≤ 1/4
  degree : ∀ v, |degAt F x y v - D| ≤ ρ/2 * D
  neighbors : ∀ v, neighborSum F x y (bit Z) v ≤ ρ * degAt F x y v
  parity : ∑ v ∈ univ \ Z, side right v = 0

private lemma endpoint_sum (F : Finset I) (x y : I → V) (a c : I → ℝ) (f : V → ℝ) :
    (∑ v, (∑ i ∈ F, ((if x i = v then a i else 0) + (if y i = v then c i else 0))) * f v) =
      ∑ i ∈ F, (a i * f (x i) + c i * f (y i)) := by
  simp_rw [sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  simp only [add_mul,ite_mul,zero_mul,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]

lemma degree_sum (F : Finset I) (x y : I → V) (f : V → ℝ) :
    (∑ v, degAt F x y v * f v) = ∑ i ∈ F, (f (x i) + f (y i)) := by
  simpa only [degAt,vol,bit,mem_singleton,ite_pow,one_pow,show (0 : ℝ)^2 = 0 by norm_num,
    one_mul] using endpoint_sum F x y (fun _ => 1) (fun _ => 1) f

omit [Fintype V] in
private lemma neighbor_bound (F : Finset I) (x y : I → V) (Z : Finset V)
    (g : V → ℝ) (ρ : ℝ) (hg : ∀ v, |g v| ≤ ρ + bit Z v) (v : V) :
    |neighborSum F x y g v| ≤ ρ * degAt F x y v + neighborSum F x y (bit Z) v := by
  unfold degAt vol neighborSum
  rw [mul_sum,← sum_add_distrib]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro i _
  apply (abs_add_le _ _).trans
  by_cases hx : x i = v <;> by_cases hy : y i = v <;>
    simp only [bit,mem_singleton,hx,hy,ite_true,ite_false,abs_zero,one_pow] <;>
    have h₁ := hg (x i) <;> have h₂ := hg (y i) <;>
    simp only [bit,hx,hy] at h₁ h₂ <;> linarith only [h₁,h₂]

variable {F : Finset I} {x y : I → V} {Z : Finset V} {right : V → Prop}
    [DecidablePred right] {D ρ : ℝ}
namespace DemandData
variable (H : DemandData F x y right Z D ρ)
include H

lemma half (v : V) : D/2 ≤ degAt F x y v := by
  have h := (abs_le.mp (H.degree v)).1
  linarith only [h,mul_le_mul_of_nonneg_right H.small H.pos.le,H.pos]

lemma positive (v : V) : 0 < degAt F x y v := (half_pos H.pos).trans_le (H.half v)

lemma retained (v : V) (hv : v ∉ Z) : |erasePotential F x y right Z D v| ≤ ρ := by
  have hd := H.positive v
  have hs : |side right v| = 1 := by unfold side; split <;> norm_num
  have he : 1 - D / degAt F x y v = (degAt F x y v - D) / degAt F x y v := by
    rw [sub_div, div_self hd.ne']
  rw [erasePotential,ite_eq_right hv,abs_mul,hs,one_mul,he,
    abs_div,abs_of_pos hd,div_le_iff₀ hd]
  apply (H.degree v).trans
  linarith only [mul_le_mul_of_nonneg_left (H.half v) H.nonneg]

lemma potential (v : V) : |erasePotential F x y right Z D v| ≤ 1 := by
  by_cases hv : v ∈ Z
  · simp only [erasePotential,ite_eq_left hv,sub_zero,mul_one,side]
    split <;> norm_num
  · exact (H.retained v hv).trans (H.small.trans (by norm_num))

lemma source (v : V) : |eraseSource F x y right Z D v| ≤ 4*ρ := by
  have hd := H.positive v
  rw [eraseSource,abs_div,abs_of_pos hd,div_le_iff₀ hd]
  have hu (w : V) : |erasePotential F x y right Z D w| ≤ ρ + bit Z w := by
    by_cases h : w ∈ Z
    · rw [bit,ite_eq_left h]
      exact (H.potential w).trans (le_add_of_nonneg_left H.nonneg)
    · rw [bit,ite_eq_right h,add_zero]
      exact H.retained w h
  apply (neighbor_bound F x y Z _ ρ hu v).trans
  linarith only [H.neighbors v,mul_nonneg H.nonneg hd.le]

lemma keep (i : I) (hi : i ∈ kept F x y Z) :
    |grad x y (erasePotential F x y right Z D) i| ≤ 4*ρ := by
  obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
  apply (abs_sub _ _).trans
  apply (add_le_add (H.retained _ (mem_sdiff.mp hx).2)
    (H.retained _ (mem_sdiff.mp hy).2)).trans
  linarith only [H.nonneg]

lemma removed (i : I) : |grad x y (erasePotential F x y right Z D) i| ≤ 5 := by
  exact (abs_sub _ _).trans ((add_le_add (H.potential _) (H.potential _)).trans (by norm_num))

/-- The one-step average accounts for the cross terms of the edge gradient. -/
lemma decompose (f : V → ℝ) :
    (∑ i ∈ F, (f (x i) - f (y i))) - D * ∑ v ∈ univ \ Z, side right v * f v =
      load F x y (eraseSource F x y right Z D) f +
      ∑ i ∈ F, grad x y f i * grad x y (erasePotential F x y right Z D) i := by
  let u := erasePotential F x y right Z D
  let z := eraseSource F x y right Z D
  have hz : load F x y z f = ∑ i ∈ F, (u (y i) * f (x i) + u (x i) * f (y i)) := by
    rw [load,← degree_sum F x y (fun v => z v * f v),
      ← endpoint_sum F x y (fun i => u (y i)) (fun i => u (x i)) f]
    apply sum_congr rfl
    intro v _
    change degAt F x y v * (neighborSum F x y u v / degAt F x y v * f v) = _
    rw [← mul_assoc,mul_div_cancel₀ _ (H.positive v).ne']
    rfl
  have hu : load F x y u f = (∑ i ∈ F, (f (x i) - f (y i))) -
      D * ∑ v ∈ univ \ Z, side right v * f v := by
    have hv (v : V) : degAt F x y v * (u v * f v) =
        degAt F x y v * (side right v * f v) -
          D * (if v ∉ Z then side right v * f v else 0) := by
      unfold u erasePotential
      by_cases h : v ∈ Z
      · simp [h]
      · simp only [h,not_false_eq_true,ite_true,ite_false]
        have hne := (H.positive v).ne'
        field_simp
    have he : univ.filter (fun v => v ∉ Z) = univ \ Z := by ext; simp
    rw [load,← degree_sum F x y (fun v => u v * f v)]
    simp_rw [hv]
    rw [sum_sub_distrib,← mul_sum,← sum_filter,he,degree_sum]
    congr 1
    apply sum_congr rfl
    intro i hi
    simp only [(H.sides i hi).1,(H.sides i hi).2]
    ring
  change _ = load F x y z f + ∑ i ∈ F, grad x y f i * grad x y u i
  rw [← hu,hz,load,← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  unfold grad
  ring

lemma zero (c : ℝ) : load F x y (eraseSource F x y right Z D) (fun _ => c) = 0 := by
  have hd := H.decompose (fun _ => c)
  rw [← sum_mul,H.parity] at hd
  simpa [grad] using hd.symm

lemma cut_identity (T : Finset V) :
    flow F x y T - D * ∑ v ∈ T \ Z, side right v =
      load F x y (eraseSource F x y right Z D) (bit T) +
      ∑ i ∈ F, grad x y (bit T) i * grad x y (erasePotential F x y right Z D) i := by
  have ht : (univ \ Z).filter (fun v => v ∈ T) = T \ Z := by
    ext; simp [and_comm]
  have he : (∑ v ∈ univ \ Z, side right v * bit T v) = ∑ v ∈ T \ Z, side right v := by
    simp only [bit,mul_ite,mul_one,mul_zero,← sum_filter,ht]
  have hd := H.decompose (bit T)
  rw [he] at hd
  exact hd

/-- The remaining inputs concern only smoothing the explicit source. -/
theorem demand [DecidableEq I] (r w : V → ℝ) {ε C : ℝ}
    (hε : 0 ≤ ε) (hs : ε ≤ 4*ρ) (hc : ε*C ≤ 4*ρ)
    (hp : Poincare F x y C) (hr : ∀ v, |r v| ≤ ε)
    (hpois : ∀ f, load F x y (eraseSource F x y right Z D) f - load F x y r f =
      ∑ i ∈ F, grad x y f i * grad x y w i)
    (hlow : ∀ f : V → ℝ, ∃ g : V → ℝ,
      vol F x y (fun v => g v - f v) ≤ 2 * en F x y f ∧
      en F x y g ≤ en F x y f ∧ weighted F x y w g ≤ (4*ρ)^2 * en F x y g) :
    EraseDemand F x y Z (side right) D (101*(4*ρ)) :=
  smooth_demand _ _ r w (mul_nonneg (by norm_num) H.nonneg) hε hs hc hp H.source hr H.zero
    hpois hlow H.keep (fun i _ => H.removed i) H.cut_identity

/-- Counting visits to Z yields the two volume estimates needed for
    extension. The remaining input is the bound on the low gradients. -/
theorem control [DecidableEq I] {η : ℝ} (hρ : ρ ≤ η)
    (hlow : ∀ f : V → ℝ, ∃ g : V → ℝ, vol F x y (f-g) ≤ 2 * en F x y f ∧
      en (F \ kept F x y Z) x y g ≤ η * en F x y f) :
    EraseControl F x y Z η := by
  let cost (h : V → ℝ) (i : I) := bit Z (y i) * (h (x i))^2 + bit Z (x i) * (h (y i))^2
  have hc (h : V → ℝ) (i : I) : 0 ≤ cost h i := by
    unfold cost bit
    split_ifs <;> positivity
  have hbound (h : V → ℝ) : (∑ i ∈ F, cost h i) ≤ η * vol F x y h := by
    unfold cost vol
    rw [← endpoint_sum F x y (fun i => bit Z (y i)) (fun i => bit Z (x i)) (fun v => (h v)^2),
      ← degree_sum F x y (fun v => (h v)^2), mul_sum]
    apply sum_le_sum
    intro v _
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right ((H.neighbors v).trans
      (mul_le_mul_of_nonneg_right hρ (H.positive v).le)) (sq_nonneg _)
  refine ⟨H.nonneg.trans hρ,hlow,?_,?_⟩
  · intro h
    apply le_trans _ (hbound h)
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (show F \ kept F x y Z ⊆ F from sdiff_subset) (fun i _ _ => hc h i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
    by_cases hx : x i ∈ Z
    · by_cases hy : y i ∈ Z
      · rw [ite_eq_left hx,ite_eq_left hy,zero_add]
        exact hc h i
      · simp [cost,bit,hx,hy]
    · have hy : y i ∈ Z := by
        by_contra h
        exact hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hx⟩,
          mem_sdiff.mpr ⟨mem_univ _,h⟩⟩)
      simp [cost,bit,hx,hy]
  · intro h
    apply le_trans _ (hbound h)
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (show inside F x y Z ⊆ F from filter_subset _ _) (fun i _ _ => hc h i))
    apply sum_le_sum
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    simp [cost,bit,hx,hy]

#print axioms control
#print axioms decompose
#print axioms demand
end DemandData
end
end Erdos585.Common
