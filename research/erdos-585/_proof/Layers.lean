/- Apache-2.0. Peeling two successive amplitude layers. -/
import Transfer
namespace Erdos585.Bands
open Finset Energy
noncomputable section
variable {V I : Type*} [Fintype V] [DecidableEq V]

def nz (f : V → ℝ) := univ.filter fun v => f v ≠ 0

structure Layer (R : ℝ) (f : V → ℝ) where
  a : ℝ
  S : Finset V
  ha : 0 ≤ a
  hall : ∀ v, |f v| ≤ a
  hi : ∀ v ∈ S, a ≤ R * |f v|
  lo : ∀ v ∉ S, R * |f v| ≤ a
  strict : f ≠ 0 → ∃ v ∈ S, f v ≠ 0
  attained : a ≠ 0 → ∃ v, |f v| = a

omit [DecidableEq V] in
theorem has_layer (R : ℝ) (hR : 1 ≤ R) (f : V → ℝ) : Nonempty (Layer R f) := by
  by_cases hf : f = 0
  · subst f
    exact ⟨⟨0,∅,le_rfl,by simp,by simp,by simp,by simp,by simp⟩⟩
  obtain ⟨v,hv⟩ : ∃ v, f v ≠ 0 := by
    by_contra! h
    exact hf (funext h)
  obtain ⟨w,_,hm⟩ := exists_max_image univ (fun v => |f v|) ⟨v,mem_univ _⟩
  let S := univ.filter fun i => |f w| ≤ R * |f i|
  refine ⟨⟨|f w|,S,abs_nonneg _,fun u => hm u (mem_univ _),
    fun u hu => (mem_filter.mp hu).2,?_,?_,fun _ => ⟨w,rfl⟩⟩⟩
  · intro i hi
    exact le_of_not_ge fun h => hi (mem_filter.mpr ⟨mem_univ _,h⟩)
  · intro _
    have hh : 0 < |f w| := lt_of_lt_of_le (abs_pos.mpr hv) (hm v (mem_univ _))
    exact ⟨w,mem_filter.mpr ⟨mem_univ _,le_mul_of_one_le_left hh.le hR⟩,abs_pos.mp hh⟩

namespace Layer
variable {R : ℝ} {f : V → ℝ} (L : Layer R f)
def top (v : V) := if v ∈ L.S then f v else 0
def rest (v : V) := if v ∈ L.S then 0 else f v

omit [Fintype V] in
lemma bound (v : V) : |L.top v| ≤ L.a * bit L.S v := by
  by_cases h : v ∈ L.S <;> simp [top,bit,h,L.hall]

omit [Fintype V] in
lemma rest_bound (v : V) : R * |L.rest v| ≤ L.a := by
  by_cases h : v ∈ L.S
  · simpa only [rest,ite_eq_left h,abs_zero,mul_zero] using L.ha
  · simpa only [rest,ite_eq_right h] using L.lo v h

lemma smaller (hf : f ≠ 0) : #(nz L.rest) < #(nz f) := by
  apply card_lt_card
  obtain ⟨v,hv,hn⟩ := L.strict hf
  constructor
  · intro i hi
    by_cases h : i ∈ L.S
    · simp [nz,rest,h] at hi
    · simpa [nz,rest,h] using hi
  · intro h
    have he := h (mem_filter.mpr ⟨mem_univ v,hn⟩)
    simp [nz,rest,hv] at he

lemma count : L.a^2 * (L.S.card:ℝ) ≤ R^2 * mass univ L.top := by
  calc
    _ = ∑ _v ∈ L.S, L.a^2 := by rw [sum_const,nsmul_eq_mul,mul_comm]
    _ ≤ ∑ v ∈ L.S, R^2 * L.top v ^ 2 := by
      apply sum_le_sum
      intro v hv
      have h := pow_le_pow_left₀ L.ha (L.hi v hv) 2
      rwa [mul_pow,sq_abs, ← show L.top v = f v by simp [top,hv]] at h
    _ ≤ _ := by
      unfold mass
      rw [mul_sum]
      exact sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => by positivity)

omit [Fintype V] in
lemma far (hR : 1 ≤ R) (L' : Layer R L.rest) (v u : V) :
    |L.top v * L'.rest u| ≤ (1/R) * L.top v ^ 2 := by
  have hp : 0 < R := lt_of_lt_of_le zero_lt_one hR
  by_cases h : v ∈ L.S
  · have hl : R * L'.a ≤ L.a := by
      by_cases hz : L'.a = 0
      · rw [hz,mul_zero]; exact L.ha
      obtain ⟨i,hi⟩ := L'.attained hz
      rw [← hi]; exact L.rest_bound i
    have hu : |L'.rest u| ≤ 1/R * |L.top v| := by
      rw [one_div,← div_eq_inv_mul,le_div_iff₀ hp,mul_comm,top,ite_eq_left h]
      exact (L'.rest_bound u).trans
        (le_of_mul_le_mul_left (hl.trans (L.hi v h)) hp)
    rw [abs_mul, ← sq_abs, sq,mul_left_comm (1/R)]
    exact mul_le_mul_of_nonneg_left hu (abs_nonneg _)
  · simp [top,h]

omit [Fintype V] in
lemma split (v : V) : f v = L.top v + L.rest v := by
  by_cases h : v ∈ L.S <;> simp [top,rest,h]

omit [Fintype V] in
lemma split_vol [Fintype I] (x y : I → V) :
    vol univ x y f = vol univ x y L.top + vol univ x y L.rest := by
  unfold vol
  rw [← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  by_cases h : x i ∈ L.S <;> by_cases g : y i ∈ L.S <;>
    simp only [top,rest, h,g,ite_true,ite_false] <;> ring

end Layer
end
end Erdos585.Bands
