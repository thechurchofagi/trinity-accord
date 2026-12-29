/- Apache-2.0. Enumeration and variance costs for the large rectangle tests. -/
import AtomicCount
import WalkVariance
import Mathlib.Analysis.Real.Sqrt

namespace Erdos585.Bands
open Finset Erdos585.Rademacher
noncomputable section

variable {V I J : Type*} [DecidableEq V] [Fintype I]

abbrev Box (x y : I → V) (m : ℕ) :=
  {z : Finset V × Finset V // m < z.1.card + z.2.card ∧ Atomic x y z.1 z.2}

instance boxFinite [Fintype V] (x y : I → V) (m : ℕ) : Fintype (Box x y m) :=
  Fintype.ofFinite _

def order {x y : I → V} {m : ℕ} (t : ℕ) (z : Box x y m) :=
  t * (z.val.1.card + z.val.2.card)

/-- At most a quarter of the exponential budget at each order is needed
    to count the large atomic rectangles. -/
theorem order_count [Fintype V] (x y : I → V) (D m t : ℕ)
    (hx : ∀ v, #(univ.filter fun i => x i = v) ≤ D)
    (hy : ∀ v, #(univ.filter fun i => y i = v) ≤ D)
    (ht : 0 < t) (hn : 8 * Fintype.card V ≤ 2^m)
    (hd : 2*(D+1)^2 ≤ 2^t) (s : ℕ) :
    4 * #(univ.filter (fun z : Box x y m => order t z = s)) ≤ 2^s := by
  classical
  let F := univ.filter (fun z : Box x y m => order t z = s)
  change 4 * #F ≤ 2^s
  by_cases hF : F.Nonempty
  · obtain ⟨z,hz⟩ := hF
    let n := z.val.1.card + z.val.2.card
    have hmn : m < n := z.property.1
    have htn : t*n = s := (mem_filter.mp hz).2
    have hc : #F ≤ 2 * Fintype.card V * (D+1)^(2*n) := by
      apply le_trans _ (atomic_count x y D n (by omega) hx hy)
      apply card_le_card_of_injOn Subtype.val
      · intro w hw
        refine mem_filter.mpr ⟨mem_univ _,?_,w.property.2⟩
        exact Nat.eq_of_mul_eq_mul_left ht ((mem_filter.mp hw).2.trans htn.symm)
      · exact fun _ _ _ _ h => Subtype.ext h
    calc
      _ ≤ 4 * (2 * Fintype.card V * (D+1)^(2*n)) := Nat.mul_le_mul_left _ hc
      _ = (8 * Fintype.card V) * ((D+1)^2)^n := by rw [pow_mul]; ring
      _ ≤ 2^n * ((D+1)^2)^n :=
        Nat.mul_le_mul_right _ (hn.trans (Nat.pow_le_pow_right (by decide) hmn.le))
      _ = (2 * (D+1)^2)^n := (mul_pow _ _ _).symm
      _ ≤ (2^t)^n := Nat.pow_le_pow_left hd n
      _ = 2^s := by rw [← pow_mul,htn]
  · simp [not_nonempty_iff_eq_empty.mp hF]

variable {x y : I → V} {m : ℕ}

def boxBound (α : ℝ) (z : Box x y m) :=
  α * Real.sqrt ((z.val.1.card : ℝ) * z.val.2.card)

/-- Once singleton tests are excluded, atomicity forces both sides to be nonempty. -/
theorem boxBound_pos {α : ℝ} (hα : 0 < α) (hm : 1 ≤ m) (z : Box x y m) :
    0 < boxBound α z := by
  obtain ⟨⟨S,T⟩,hsize,hat⟩ := z
  change m < S.card + T.card at hsize
  change Atomic x y S T at hat
  have hs : 0 < S.card := by
    by_contra! h
    have he : S = ∅ := card_eq_zero.mp (by omega)
    obtain ⟨u,hu⟩ := card_pos.mp (show 0 < T.card by omega)
    apply hat
    refine ⟨∅,empty_subset _,{u},singleton_subset_iff.mpr hu,by simp,?_,?_,?_⟩
    · rw [card_empty,card_singleton]; omega
    · simp [edgesIn]
    · simp [edgesIn,he]
  have ht : 0 < T.card := by
    by_contra! h
    have he : T = ∅ := card_eq_zero.mp (by omega)
    obtain ⟨u,hu⟩ := card_pos.mp hs
    apply hat
    refine ⟨{u},singleton_subset_iff.mpr hu,∅,empty_subset _,by simp,?_,?_,?_⟩
    · rw [card_empty,card_singleton]; omega
    · simp [edgesIn,he]
    · simp [edgesIn]
  exact mul_pos hα (Real.sqrt_pos.mpr (mul_pos (Nat.cast_pos.mpr hs) (Nat.cast_pos.mpr ht)))

variable [DecidableEq J]

def boxCoeff (a : I → ℝ) (tag : I → J) (z : Box x y m) (j : J) :=
  ∑ i ∈ (edgesIn x y z.val.1 z.val.2).filter (fun i => tag i = j), a i

variable [Fintype J]

/-- Grouping by the shared sign gives the coefficients of the test. -/
theorem box_eval (a : I → ℝ) (tag : I → J) (z : Box x y m) (w : J → Bool) :
    bil x y (fun i => a i * sgn w (tag i)) (Energy.bit z.val.1) (Energy.bit z.val.2) =
      ∑ j, sgn w j * boxCoeff a tag z j := by
  rw [bil_edges,← sum_fiberwise _ tag]
  apply sum_congr rfl
  intro j _
  unfold boxCoeff
  rw [mul_sum]
  apply sum_congr rfl
  intro i hi
  rw [(mem_filter.mp hi).2,mul_comm]

/-- The sign multiplicity costs a factor ℓ. Each side of the rectangle
    contributes its own bound on the number of edges. -/
theorem box_variance (a : I → ℝ) (tag : I → J) (t ℓ : ℕ) (D α : ℝ)
    (ha : ∀ i, |a i| ≤ 1)
    (htag : ∀ j, #(univ.filter (fun i => tag i = j)) ≤ ℓ)
    (hcap : ∀ S T, (#(edgesIn x y S T) : ℝ) ≤ D * S.card ∧
      (#(edgesIn x y S T) : ℝ) ≤ D * T.card)
    (hcost : (16 : ℝ) * t * ℓ * D ≤ α^2) (z : Box x y m) :
    8 * (order t z : ℝ) * (∑ j, (boxCoeff a tag z j)^2) ≤ (boxBound α z)^2 := by
  let S := z.val.1
  let T := z.val.2
  let E := edgesIn x y S T
  have hv : (∑ j, (boxCoeff a tag z j)^2) ≤ (ℓ : ℝ) * E.card := by
    have hb (j : J) : #(E.filter (fun i => tag i = j)) ≤ ℓ :=
      (card_le_card (filter_subset_filter _ (subset_univ E))).trans (htag j)
    simpa only [boxCoeff,mul_one,one_pow,sum_const,nsmul_eq_mul] using
      grouped_variance E a tag ℓ (fun i _ => ha i) hb (fun _ => 1)
  have he : ((S.card : ℝ) + T.card) * E.card ≤ 2 * D * S.card * T.card := by
    rw [add_mul]
    apply (add_le_add (mul_le_mul_of_nonneg_left (hcap S T).2 (Nat.cast_nonneg S.card))
      (mul_le_mul_of_nonneg_left (hcap S T).1 (Nat.cast_nonneg T.card))).trans_eq
    ring
  rw [boxBound,mul_pow,Real.sq_sqrt (by positivity),order,Nat.cast_mul,Nat.cast_add]
  calc
    _ ≤ 8 * ((t : ℝ) * (S.card + (T.card : ℝ))) * (ℓ * (E.card : ℝ)) :=
      mul_le_mul_of_nonneg_left hv (by positivity)
    _ = (8 * (t : ℝ) * ℓ) * (((S.card : ℝ) + T.card) * E.card) := by ring
    _ ≤ (8 * (t : ℝ) * ℓ) * (2 * D * S.card * T.card) :=
      mul_le_mul_of_nonneg_left he (by positivity)
    _ = (16 * (t : ℝ) * ℓ * D) * ((S.card : ℝ) * T.card) := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right hcost (by positivity)

#print axioms order_count
#print axioms boxBound_pos
#print axioms box_variance
#print axioms box_eval
end
end Erdos585.Bands
