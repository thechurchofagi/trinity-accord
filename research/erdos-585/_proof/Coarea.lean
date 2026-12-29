import Twin
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
/- Apache-2.0. Finite coarea and the one-sided Cheeger estimate. -/
open Finset
namespace Erdos585.Energy
noncomputable section
variable {V I : Type*} [DecidableEq V]
def bit (A : Finset V) (v : V) : ℝ := if v ∈ A then 1 else 0

def cut (F : Finset I) (x y : I → V) (B : Finset V) : ℝ :=
  ∑ i ∈ F, |bit B (x i) - bit B (y i)|

def internal (F : Finset I) (x y : I → V) (B : Finset V) : ℝ :=
  ∑ i ∈ F, bit B (x i) * bit B (y i)

def inside (F : Finset I) (x y : I → V) (A : Finset V) : Finset I :=
  F.filter fun i => x i ∈ A ∧ y i ∈ A

def InSet (F : Finset I) (x y : I → V) (A : Finset V) : Prop :=
  ∀ i ∈ F, x i ∈ A ∧ y i ∈ A

def Expands (F : Finset I) (x y : I → V) (A : Finset V) (c : ℝ) : Prop :=
  ∀ B ⊆ A, 2 * #B ≤ #A → c * #B ≤ cut F x y B

def mass (A : Finset V) (f : V → ℝ) : ℝ := ∑ v ∈ A, (f v)^2

def vol (F : Finset I) (x y : I → V) (f : V → ℝ) : ℝ :=
  ∑ i ∈ F, ((f (x i))^2 + (f (y i))^2)

def en (F : Finset I) (x y : I → V) (f : V → ℝ) : ℝ :=
  ∑ i ∈ F, (f (x i) - f (y i))^2

def Cap (F : Finset I) (x y : I → V) (A : Finset V) (D : ℝ) : Prop :=
  ∀ f, vol F x y f ≤ D * mass A f

variable {F : Finset I} {x y : I → V} {A B : Finset V} {c D : ℝ}

lemma cut_eq (hB : B ⊆ A) :
    cut (inside F x y A) x y B =
      internal F x y A - internal F x y B - internal F x y (A \ B) := by
  unfold cut inside internal
  rw [sum_filter, ← sum_sub_distrib, ← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  have h₁ : x i ∈ B → x i ∈ A := fun h => hB h
  have h₂ : y i ∈ B → y i ∈ A := fun h => hB h
  by_cases a : x i ∈ B <;> by_cases b : y i ∈ B <;>
    by_cases u : x i ∈ A <;> by_cases v : y i ∈ A <;>
    simp_all [bit]

lemma peel {f : V → ℝ} {t : ℝ} (hf : ∀ v ∈ A, 0 ≤ f v)
    (ht : ∀ v ∈ B, t ≤ f v) (hB : B = A.filter (fun i => 0 < f i))
    {u v : V} (hu : u ∈ A) (hv : v ∈ A) :
    |f u - f v| = |(f u - t * bit B u) - (f v - t * bit B v)| +
      t * |bit B u - bit B v| := by
  have hz : ∀ i ∈ A, i ∉ B → f i = 0 := by
    intro i hi hm
    rw [hB, mem_filter] at hm
    exact le_antisymm (not_lt.mp fun h => hm ⟨hi,h⟩) (hf i hi)
  by_cases a : u ∈ B <;> by_cases b : v ∈ B
  · simp [bit,a,b]
  · simp [bit,a,b,hz v hv b,abs_of_nonneg (hf u hu),
      abs_of_nonneg (sub_nonneg.mpr (ht u a))]
  · simp [bit,a,b,hz u hu a,abs_of_nonneg (hf v hv),
      abs_of_nonpos (sub_nonpos.mpr (ht v b))]
  · simp [bit,a,b]

/-- Remove one positive level at a time. -/
theorem coarea (hF : InSet F x y A) (h : Expands F x y A c)
    (f : V → ℝ) (hf : ∀ v ∈ A, 0 ≤ f v)
    (hs : 2 * #(A.filter fun v => 0 < f v) ≤ #A) :
    c * (∑ v ∈ A, f v) ≤ ∑ i ∈ F, |f (x i) - f (y i)| := by
  suffices H : ∀ B : Finset V, ∀ g : V → ℝ, (∀ v ∈ A, 0 ≤ g v) →
      B = A.filter (fun v => 0 < g v) → 2 * #B ≤ #A →
      c * (∑ v ∈ A, g v) ≤ ∑ i ∈ F, |g (x i) - g (y i)| from H _ f hf rfl hs
  intro B
  induction B using Finset.strongInductionOn with
  | _ B ih =>
    intro g hg he hsize
    have hb : B ⊆ A := by rw [he]; exact filter_subset _ _
    by_cases hn : B.Nonempty
    · obtain ⟨w, hw, ht⟩ := exists_min_image B g hn
      have hp : 0 < g w := (mem_filter.mp (he ▸ hw : w ∈ A.filter (fun v => 0 < g v))).2
      let q := fun v => g v - g w * bit B v
      have hq : ∀ v ∈ A, 0 ≤ q v := by
        intro v hv
        by_cases b : v ∈ B
        · simpa [q,bit,b] using ht v b
        · simpa [q,bit,b] using hg v hv
      have hsub : A.filter (fun v => 0 < q v) ⊂ B := by
        apply (ssubset_iff_of_subset ?_).mpr
        · exact ⟨w,hw,by simp [q,bit,hw]⟩
        intro i hi
        obtain ⟨hia,hqi⟩ := mem_filter.mp hi
        by_contra hm
        simp [q,bit,hm] at hqi
        apply hm
        rw [he]
        exact mem_filter.mpr ⟨hia,hqi⟩
      have hlt := card_lt_card hsub
      have hrec := ih _ hsub q hq rfl (by omega)
      have hcut := mul_le_mul_of_nonneg_left (h B hb hsize) hp.le
      have heq : (∑ i ∈ F, |g (x i) - g (y i)|) =
          (∑ i ∈ F, |q (x i) - q (y i)|) + g w * cut F x y B := by
        rw [cut, mul_sum, ← sum_add_distrib]
        exact sum_congr rfl fun i hi => peel hg ht he (hF i hi).1 (hF i hi).2
      have hmass : (∑ v ∈ A, q v) = (∑ v ∈ A, g v) - g w * B.card := by
        have hid : A.filter (fun v => v ∈ B) = B := by ext v; simp; exact fun hv => hb hv
        simp only [q,bit,sum_sub_distrib,← mul_sum,sum_boole,hid]
      rw [heq]
      rw [hmass] at hrec
      linarith
    · have hz : ∑ v ∈ A, g v = 0 := by
        apply sum_eq_zero
        intro v hv
        apply le_antisymm _ (hg v hv)
        exact not_lt.mp fun hp => hn ⟨v, by rw [he]; exact mem_filter.mpr ⟨hv,hp⟩⟩
      rw [hz,mul_zero]
      exact sum_nonneg fun _ _ => abs_nonneg _

omit [DecidableEq V] in
lemma schwarz (hD : Cap F x y A D) (f : V → ℝ) :
    (∑ i ∈ F, |(f (x i))^2 - (f (y i))^2|)^2 ≤
      en F x y f * (2 * (D * mass A f)) := by
  have hop : ∀ a b : ℝ, |a^2 - b^2| = |a - b| * |a + b| := by
    intro a b
    rw [← abs_mul,show (a-b)*(a+b)=a^2-b^2 by ring]
  simp_rw [hop]
  apply (sum_mul_sq_le_sq_mul_sq _ _ _).trans
  simp only [sq_abs]
  apply mul_le_mul_of_nonneg_left _ (sum_nonneg fun _ _ => sq_nonneg _)
  apply le_trans _ (mul_le_mul_of_nonneg_left (hD f) (by norm_num : (0:ℝ) ≤ 2))
  rw [vol,mul_sum]
  apply sum_le_sum
  intro i _
  linarith only [sq_nonneg (f (x i) - f (y i))]

theorem half_cheeger (hF : InSet F x y A) (h : Expands F x y A c) (hc : 0 ≤ c) (hd : 0 ≤ D)
    (hD : Cap F x y A D) (f : V → ℝ) (hf : ∀ v, 0 ≤ f v)
    (hs : 2 * #(A.filter fun v => 0 < f v) ≤ #A) :
    c^2 * mass A f ≤ 2 * D * en F x y f := by
  have hid : A.filter (fun v => 0 < (f v)^2) = A.filter (fun v => 0 < f v) := by
    apply filter_congr
    intro v _
    exact ⟨fun hv => lt_of_le_of_ne (hf v) (by rintro h0; simp [← h0] at hv),
      fun hv => pow_pos hv 2⟩
  have hq : c * mass A f ≤ ∑ i ∈ F, |(f (x i))^2 - (f (y i))^2| :=
    coarea hF h (fun v => (f v)^2) (fun _ _ => sq_nonneg _) (by rw [hid]; exact hs)
  have hm : 0 ≤ mass A f := sum_nonneg fun _ _ => sq_nonneg _
  have he : 0 ≤ en F x y f := sum_nonneg fun _ _ => sq_nonneg _
  have hmul := (pow_le_pow_left₀ (mul_nonneg hc hm) hq 2).trans (schwarz hD f)
  rcases hm.eq_or_lt with hz|hp
  · rw [← hz,mul_zero]; positivity
  · apply le_of_mul_le_mul_right _ hp
    linarith only [hmul]

#print axioms coarea
#print axioms half_cheeger
end
end Erdos585.Energy
