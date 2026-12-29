/- Apache-2.0. Dyadic averaging preserves integral coordinates exactly. -/
import ExtraBase

namespace Erdos585.Extra
open Common Energy Finset SimpleGraph

private lemma mix_pair (a b s : ℝ) (ha : a = 0 ∨ a = 1) (hb : b = 0 ∨ b = 1)
    (h₁ : a ≠ b → |s| = 1) (h₀ : a = b → s = 0) :
    a + b + s = 0 ∨ a + b + s = 2 := by
  by_cases h : a = b
  · rw [h₀ h,h]
    rcases hb with hb|hb <;> norm_num [hb]
  have hs : s = 1 ∨ s = -1 := by
    rcases _root_.le_total 0 s with hp|hn
    · exact Or.inl ((abs_of_nonneg hp).symm.trans (h₁ h))
    · right
      linarith only [h₁ h,abs_of_nonpos hn]
  rcases ha with rfl|rfl <;> rcases hb with rfl|rfl <;>
    rcases hs with rfl|rfl <;> norm_num at *

/-- One common rounding across all rows, preserving every coordinate
    already at zero or one. The truncation cost decreases geometrically. -/
theorem mix_round {V R : Type*} [Fintype V] [DecidableEq V] (N : R → Finset V)
    (q : V → ℝ) (B : R → ℝ) (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3) (hb : ∀ v, 0 ≤ B v)
    (hs : ∀ U : Finset V, ∃ σ : V → ℝ, (∀ i ∈ U, |σ i| = 1) ∧
      (∀ i, i ∉ U → σ i = 0) ∧ ∀ v, |∑ i ∈ N v, σ i * q i| ≤ B v)
    (m : ℕ) (t : V → ℝ) (ht : ∀ i, 0 ≤ t i ∧ t i ≤ 1) :
    ∃ S : Finset V, (∀ i, t i = 0 ∨ t i = 1 → bit S i = t i) ∧
      ∀ v, |∑ i ∈ N v, (bit S i - t i) * q i| ≤ B v + (3/(2:ℝ)^m) * ((N v).card:ℝ) := by
  have hbit (A : Finset V) (i : V) : bit A i = 0 ∨ bit A i = 1 := by
    unfold bit
    split <;> simp
  induction m generalizing t with
  | zero =>
    let S := univ.filter (fun i => t i = 1)
    refine ⟨S,?_,?_⟩
    · intro i hi
      rcases hi with h|h <;> simp [S,bit,h]
    · intro v
      rw [pow_zero,div_one]
      apply le_trans _ (le_add_of_nonneg_left (hb v))
      rw [mul_comm,← nsmul_eq_mul,← sum_const]
      apply (abs_sum_le_sum_abs _ _).trans
      apply sum_le_sum
      intro i _
      rw [abs_mul,abs_of_nonneg (hq i).1]
      have hle : |bit S i - t i| ≤ 1 := by
        rcases hbit S i with h|h <;> rw [abs_le] <;> constructor <;>
          linarith only [h,(ht i).1,(ht i).2]
      exact (mul_le_of_le_one_left (hq i).1 hle).trans (hq i).2
  | succ m ih =>
    let Y := univ.filter (fun i => (1:ℝ)/2 ≤ t i)
    let r := fun i => 2*t i - bit Y i
    have hr (i : V) : 0 ≤ r i ∧ r i ≤ 1 := by
      by_cases h : (1:ℝ)/2 ≤ t i <;> simp only [r,bit,Y,mem_filter,mem_univ,true_and,h,
        ite_true,ite_false] <;> constructor <;> linarith only [h,(ht i).1,(ht i).2]
    obtain ⟨A,ha,hrow⟩ := ih r hr
    let U := univ.filter (fun i => bit Y i ≠ bit A i)
    obtain ⟨σ,ho,hz,hσ⟩ := hs U
    let S := univ.filter (fun i => bit Y i + bit A i + σ i = 2)
    have he (i : V) : 2 * bit S i = bit Y i + bit A i + σ i := by
      rcases mix_pair _ _ (σ i) (hbit Y i) (hbit A i)
        (fun h => ho i (mem_filter.mpr ⟨mem_univ _,h⟩))
        (fun h => hz i (fun h' => (mem_filter.mp h').2 h)) with h|h <;>
          rw [bit] <;> norm_num [S,h]
    refine ⟨S,?_,?_⟩
    · intro i hi
      have hy : bit Y i = t i := by
        rcases hi with h|h <;> norm_num [Y,bit,h]
      have hri : r i = t i := by unfold r; rw [hy]; ring
      have hai : bit A i = t i := (ha i (hri.symm ▸ hi)).trans hri
      have hzi := hz i (fun h' => (mem_filter.mp h').2 (hy.trans hai.symm))
      linarith only [he i,hzi,hy,hai]
    · intro v
      have hid : 2 * (∑ i ∈ N v, (bit S i - t i) * q i) =
          (∑ i ∈ N v, (bit A i - r i) * q i) + ∑ i ∈ N v, σ i * q i := by
        rw [mul_sum,← sum_add_distrib]
        apply sum_congr rfl
        intro i _
        rw [← mul_assoc,mul_sub,he]
        unfold r
        ring
      apply le_of_mul_le_mul_left _ (show (0:ℝ) < 2 by norm_num)
      rw [← abs_of_pos (show (0:ℝ) < 2 by norm_num),← abs_mul,
        abs_of_pos (show (0:ℝ) < 2 by norm_num),hid]
      apply (abs_add_le _ _).trans
      rw [pow_succ,← div_div]
      linarith only [hrow v,hσ v]

#print axioms mix_round
variable {V R : Type*} [DecidableEq V] [Fintype R]

theorem mix_layer (N : R → Finset V) (bad : Finset R) (r : ℕ) (hr : 0 < r) :
    ∃ t : V → ℝ, (∀ i, 0 ≤ t i ∧ t i ≤ 1) ∧
      (∀ v ∈ bad, ∀ i ∈ N v, t i = 1) ∧
      (∀ i, i ∉ zone N bad r → t i = 0) ∧
      ∀ v, ∀ i ∈ N v, ∀ j ∈ N v, |t i - t j| ≤ 1/(r:ℝ) := by
  have hr' : 0 < (r:ℝ) := by exact_mod_cast hr
  have mono : Monotone (zone N bad) := by
    apply monotone_nat_of_le_succ
    intro k
    rw [zone]
    exact subset_union_left
  let f (i : V) (k : ℕ) := bit (zone N bad k) i
  have hf (i : V) (k : ℕ) : 0 ≤ f i k ∧ f i k ≤ 1 := by
    unfold f bit
    split <;> norm_num
  refine ⟨fun i => (∑ k ∈ range r, f i k) / r, ?_, ?_, ?_, ?_⟩
  · intro i
    refine ⟨div_nonneg (sum_nonneg fun k _ => (hf i k).1) hr'.le, ?_⟩
    apply (div_le_iff₀ hr').mpr
    simpa using sum_le_sum (s := range r) (fun k _ => (hf i k).2)
  · intro v hv i hi
    have hi₀ : i ∈ zone N bad 0 := by
      rw [zone]
      exact mem_biUnion.mpr ⟨v, hv, hi⟩
    have hall (k : ℕ) : f i k = 1 := by
      simp [f, bit, show i ∈ zone N bad k from mono (Nat.zero_le k) hi₀]
    simp [hall, div_self hr'.ne']
  · intro i hi
    have hz : ∑ k ∈ range r, f i k = 0 := by
      apply sum_eq_zero
      intro k hk
      have hn : i ∉ zone N bad k := fun hh => hi (mono (mem_range.mp hk).le hh)
      simp [f, bit, hn]
    simp only [hz, zero_div]
  · intro v i hi j hj
    have bound (x : V) (hx : x ∈ N v) (y : V) (hy : y ∈ N v) :
        (∑ k ∈ range r, f x k) - (∑ k ∈ range r, f y k) ≤ 1 := by
      have hstep (k : ℕ) : f x k ≤ f y (k+1) := by
        by_cases ha : x ∈ zone N bad k
        · have hb : y ∈ zone N bad (k+1) := by
            rw [zone]
            exact mem_union.mpr (Or.inr (mem_biUnion.mpr
              ⟨v, mem_filter.mpr ⟨mem_univ v, x, hx, ha⟩, hy⟩))
          simp [f, bit, ha, hb]
        · simpa [f, bit, ha] using (hf y (k+1)).1
      have hsum := sum_le_sum (s := range r) (fun k _ => hstep k)
      have hid := (sum_range_succ' (f y) r).symm.trans (sum_range_succ (f y) r)
      linarith only [hsum, hid, (hf y 0).1, (hf y r).2]
    rw [← sub_div, abs_div, abs_of_pos hr']
    apply div_le_div_of_nonneg_right _ hr'.le
    exact abs_sub_le_iff.mpr ⟨bound i hi j hj, bound j hj i hi⟩

#print axioms mix_layer

theorem blend_bound (N : R → Finset V) (X : Finset V) {p t q : V → ℝ} {δ : ℝ}
    (hq : ∀ i, 0 ≤ q i ∧ q i ≤ 3) (he : ∀ i, p i * q i = 1)
    (hd : 0 ≤ δ) (ht : ∀ i, 0 ≤ t i ∧ t i ≤ 1)
    (hb : ∀ v ∈ badRows N q X δ, ∀ i ∈ N v, t i = 1)
    (hl : ∀ v, ∀ i ∈ N v, ∀ j ∈ N v, |t i - t j| ≤ δ/16) (v : R) :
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
end Erdos585.Extra

