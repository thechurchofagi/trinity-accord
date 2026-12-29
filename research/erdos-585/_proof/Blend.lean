/- Apache-2.0. Move a binary sample toward the desired marginals only
in a neighborhood of failed rows. -/
import SampleCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V]

def badRows (N : V → Finset V) (q : V → ℝ) (X : Finset V) (δ : ℝ) :=
  univ.filter fun v => δ/4 * ((N v).card:ℝ) <
    |∑ i ∈ N v, (bit X i * q i - 1)|

def blend (X : Finset V) (p t : V → ℝ) (i : V) :=
  bit X i * (1 - t i) + p i * t i

omit [Fintype V] in
lemma blend_range (X : Finset V) {p t : V → ℝ}
    (hp : ∀ i, 0 < p i ∧ p i ≤ 1) (ht : ∀ i, 0 ≤ t i ∧ t i ≤ 1) (i : V) :
    0 ≤ blend X p t i ∧ blend X p t i ≤ 1 := by
  unfold blend
  have hx : 0 ≤ bit X i ∧ bit X i ≤ 1 := by unfold bit; split <;> norm_num
  have hl := (ht i).1
  have hu := sub_nonneg.mpr (ht i).2
  have hh := (hp i).1
  constructor
  · exact add_nonneg (mul_nonneg hx.1 hu) (mul_nonneg hh.le hl)
  · linarith only [mul_le_mul_of_nonneg_right hx.2 hu, mul_le_mul_of_nonneg_right (hp i).2 hl]

theorem blend_bound (N : V → Finset V) (X : Finset V) {p t q : V → ℝ} {δ : ℝ}
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3) (he : ∀ i, p i * q i = 1)
    (hd : 0 ≤ δ) (ht : ∀ i, 0 ≤ t i ∧ t i ≤ 1)
    (hb : ∀ v ∈ badRows N q X δ, ∀ i ∈ N v, t i = 1)
    (hl : ∀ v, ∀ i ∈ N v, ∀ j ∈ N v, |t i - t j| ≤ δ/16) (v : V) :
    |∑ i ∈ N v, (blend X p t i * q i - 1)| ≤ 3*δ/8 * ((N v).card:ℝ) := by
  let f := fun i => bit X i * q i - 1
  have hid (i : V) : blend X p t i * q i - 1 = (1-t i)*f i := by
    unfold blend f
    rw [add_mul,mul_right_comm (p i), he i]
    ring
  simp_rw [hid]
  by_cases h : v ∈ badRows N q X δ
  · rw [sum_eq_zero (fun i hi => by rw [hb v h i hi,sub_self,zero_mul]),abs_zero]
    positivity
  have hu : |∑ i ∈ N v, f i| ≤ δ/4 * ((N v).card:ℝ) :=
    le_of_not_gt (fun hh => h (mem_filter.mpr ⟨mem_univ _,hh⟩))
  rcases (N v).eq_empty_or_nonempty with h0 | ⟨j,hj⟩
  · simp [h0]
  have hf (i : V) : |f i| ≤ 2 := by
    unfold f bit
    split <;> rw [abs_le] <;> constructor <;> linarith only [(hq i).1,(hq i).2]
  have herr : |∑ i ∈ N v, (t j - t i)*f i| ≤ δ/8 * ((N v).card:ℝ) := by
    apply (abs_sum_le_sum_abs _ _).trans
    calc
      _ ≤ ∑ _i ∈ N v, δ/16*2 := by
        apply sum_le_sum
        intro i hi
        rw [abs_mul]
        exact mul_le_mul (hl v j hj i hi) (hf i) (abs_nonneg _) (by positivity)
      _ = _ := by rw [sum_const,nsmul_eq_mul]; ring
  have hh : |(1-t j)*∑ i ∈ N v, f i| ≤ δ/4 * ((N v).card:ℝ) := by
    rw [abs_mul, abs_of_nonneg (sub_nonneg.mpr (ht j).2)]
    exact (mul_le_of_le_one_left (abs_nonneg _) (sub_le_self _ (ht j).1)).trans hu
  have hs : (∑ i ∈ N v, (1-t i)*f i) =
      (1-t j)*(∑ i ∈ N v, f i) + ∑ i ∈ N v, (t j - t i)*f i := by
    rw [mul_sum,← sum_add_distrib]
    exact sum_congr rfl fun _ _ => by ring
  rw [hs]
  exact (abs_add_le _ _).trans (by linarith only [hh,herr])

#print axioms blend_bound
end
end Erdos585.Common
