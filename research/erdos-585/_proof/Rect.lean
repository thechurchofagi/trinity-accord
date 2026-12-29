/- Apache-2.0. Exact regular factors: a square-submatrix test for the
   Poincaré inequality. The test requires no signs on real-valued functions. -/
import Joint
open Finset
namespace Erdos585.Energy
noncomputable section
variable {X Y I : Type*} [DecidableEq X] [DecidableEq Y]

/-- A bound on every sum of s entries gives the same average bound on the whole list. -/
lemma average_bound (T : Finset X) (w : X → ℝ) (r : ℝ) (s : ℕ) (hs : 0 < s)
    (ht : s ≤ #T) (hw : ∀ U ⊆ T, #U = s → ∑ v ∈ U, w v ≤ r * s) :
    ∑ v ∈ T, w v ≤ r * #T := by
  induction T using Finset.strongInductionOn with
  | _ T ih =>
    rcases ht.eq_or_lt with h | h
    · simpa [h] using hw T (by rfl) h.symm
    obtain ⟨x,hx,hm⟩ := T.exists_min_image w (card_pos.mp (hs.trans h))
    obtain ⟨U,hU,hc⟩ := exists_subset_card_eq ht
    have hx' : w x ≤ r := by
      have h₁ := sum_le_sum (s := U) fun v hv => hm v (hU hv)
      rw [sum_const,nsmul_eq_mul,hc,mul_comm] at h₁
      exact le_of_mul_le_mul_right (h₁.trans (hw U hU hc)) (by exact_mod_cast hs)
    have h₀ := card_erase_add_one hx
    have h₂ := ih (T.erase x) (erase_ssubset hx) (by omega)
      (fun U hU hc => hw U (hU.trans (erase_subset _ _)) hc)
    rw [← add_sum_erase T w hx,← h₀,Nat.cast_add,Nat.cast_one]
    linarith only [hx',h₂]

def box (F : Finset I) (x : I → X) (y : I → Y) (L : Finset X) (R : Finset Y) : ℝ :=
  ∑ i ∈ F, bit L (x i) * bit R (y i)

def SquareTest (F : Finset I) (x : I → X) (y : I → Y) (d a : ℝ) (n : ℕ) : Prop :=
  ∀ L R, #L = #R → 4 * #L ≤ n → box F x y L R ≤ (d-a) * #L

variable {F : Finset I} {x : I → X} {y : I → Y}
    {L : Finset X} {R : Finset Y} {d a : ℝ} {n : ℕ}

lemma box_swap : box F y x R L = box F x y L R :=
  sum_congr rfl fun _ _ => mul_comm _ _

lemma box_row (F : Finset I) (x : I → X) (y : I → Y) (L : Finset X) (R : Finset Y) :
    box F x y L R = ∑ v ∈ R, (∑ i ∈ F, if y i = v then bit L (x i) else 0) := by
  rw [box,sum_comm (s := R)]
  apply sum_congr rfl
  intro i _
  rw [sum_ite_eq]
  simp [bit]

lemma SquareTest.swap (h : SquareTest F x y d a n) : SquareTest F y x d a n := by
  intro R L he hc
  rw [box_swap,he]
  exact h L R he.symm (he ▸ hc)

lemma SquareTest.rectangle (h : SquareTest F x y d a n) (ha : a ≤ d)
    (hle : #L ≤ #R) (hc : 2 * (#L + #R) ≤ n) : box F x y L R ≤ (d-a) * #R := by
  rcases (Nat.eq_zero_or_pos #L) with hz|hp
  · have ht : box F x y L R = 0 := by simp [box,card_eq_zero.mp hz,bit]
    rw [ht]
    exact mul_nonneg (sub_nonneg.mpr ha) (by positivity)
  rw [box_row]
  apply average_bound _ _ _ _ hp hle
  intro T _ ht
  rw [← box_row]
  exact h L T ht.symm (by omega)

variable [Fintype X] [Fintype Y] {m : ℕ}
lemma sumByEnd (h : ∀ u, Split.deg F x u = m) (g : X → ℝ) :
    (∑ i ∈ F, g (x i)) = m * ∑ u, g u := by
  rw [← sum_fiberwise F x (fun i => g (x i)),mul_sum]
  apply sum_congr rfl
  intro u _
  have he : ∀ i ∈ F.filter (fun i => x i = u), g (x i) = g u :=
    fun _ hi => congrArg g (mem_filter.mp hi).2
  rw [sum_eq_card_nsmul he,nsmul_eq_mul]
  exact congrArg (fun z : ℕ => (z:ℝ) * g u) (h u)

omit [Fintype Y] in
lemma box_le (h : ∀ u, Split.deg F x u = m) :
    box F x y L R ≤ (m:ℝ) * #L := by
  have hh : (∑ i ∈ F, bit L (x i)) = (m:ℝ) * #L := by
    rw [sumByEnd h]
    simp [bit]
  rw [← hh]
  apply sum_le_sum
  intro i _
  by_cases a : x i ∈ L <;> by_cases b : y i ∈ R <;> simp [bit,a,b]

def leftEnd (x : I → X) (Y : Type*) := fun i => (Sum.inl (x i) : X ⊕ Y)
def rightEnd (X : Type*) (y : I → Y) := fun i => (Sum.inr (y i) : X ⊕ Y)

lemma box_cut (hx : ∀ u, Split.deg F x u = m) (hy : ∀ v, Split.deg F y v = m)
    (L : Finset X) (R : Finset Y) :
    cut F (leftEnd x Y) (rightEnd X y) (L.disjSum R) =
    (m:ℝ) * (#L + (#R : ℝ)) - 2 * box F x y L R := by
  have aux : ∀ i, |bit (L.disjSum R) (leftEnd x Y i) - bit (L.disjSum R) (rightEnd X y i)| =
      bit L (x i) + bit R (y i) - 2 * (bit L (x i) * bit R (y i)) := by
    intro i
    by_cases ha : x i ∈ L <;> by_cases hb : y i ∈ R <;> norm_num [bit,leftEnd,rightEnd,ha,hb]
  unfold cut box
  simp_rw [aux]
  rw [sum_sub_distrib,sum_add_distrib,← mul_sum,sumByEnd hx,sumByEnd hy]
  simp [bit,mul_add]

lemma reg_cap (hx : ∀ u, Split.deg F x u = m) (hy : ∀ v, Split.deg F y v = m) :
    Cap F (leftEnd x Y) (rightEnd X y) univ m := by
  intro f
  rw [vol,sum_add_distrib,mass,Fintype.sum_sum_type,mul_add]
  exact le_of_eq (congrArg₂ (· + ·)
    (sumByEnd hx (fun i => (f (Sum.inl i))^2)) (sumByEnd hy (fun i => (f (Sum.inr i))^2)))

omit [Fintype Y] in
lemma SquareTest.ordered (h : SquareTest F x y m a n)
    (ha : 0 ≤ a) (had : a ≤ m) (hx : ∀ u, Split.deg F x u = m)
    (hle : #L ≤ #R) (hc : 2 * (#L + #R) ≤ n) :
    a/2 * ((#L:ℝ) + #R) ≤ (m:ℝ) * (#L + (#R:ℝ)) - 2 * box F x y L R := by
  have h₁ := h.rectangle had hle hc
  have h₂ := box_le (L := L) (R := R) (y := y) hx
  have h₃ := mul_le_mul_of_nonneg_left (show (#L:ℝ) ≤ #R by exact_mod_cast hle) ha
  linarith only [h₁,h₂,h₃]

theorem SquareTest.expands (h : SquareTest F x y m a (Fintype.card (X ⊕ Y)))
    (ha : 0 ≤ a) (had : a ≤ m) (hx : ∀ u, Split.deg F x u = m)
    (hy : ∀ v, Split.deg F y v = m) :
    Expands F (leftEnd x Y) (rightEnd X y) univ (a/2) := by
  intro B _ hc
  rw [card_univ,← toLeft_disjSum_toRight (u := B),card_disjSum] at hc
  rw [← toLeft_disjSum_toRight (u := B),box_cut hx hy,card_disjSum,Nat.cast_add]
  rcases Nat.le_total #B.toLeft #B.toRight with hle|hle
  · exact h.ordered ha had hx hle hc
  · rw [add_comm (B.toLeft.card:ℝ),← box_swap]
    exact h.swap.ordered ha had hy hle (by omega)

/-- Only balanced rectangles have to be tested. m is the common degree.
    With a = m/K this yields a Poincaré constant at most 8 K². -/
theorem SquareTest.poincare (h : SquareTest F x y m a (Fintype.card (X ⊕ Y)))
    (ha : 0 < a) (had : a ≤ m) (hx : ∀ u, Split.deg F x u = m)
    (hy : ∀ v, Split.deg F y v = m) :
    Poincare F (leftEnd x Y) (rightEnd X y) (8*(m:ℝ)^2/a^2) := by
  intro f
  obtain ⟨t,ht⟩ := cheeger (fun i _ => ⟨mem_univ _,mem_univ _⟩) (h.expands ha.le had hx hy)
    (by positivity) (by positivity) (reg_cap hx hy) f
  refine ⟨t,?_⟩
  rw [div_mul_eq_mul_div,le_div_iff₀ (by positivity)]
  linarith only [ht]

#print axioms SquareTest.expands
#print axioms SquareTest.poincare
end
end Erdos585.Energy
