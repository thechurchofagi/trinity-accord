/- Apache-2.0. Joint scalar tests for the smoothed divergence and the
   large connected signed rectangles. -/
import SignPattern
import WalkCoeff

namespace Erdos585.Bands
open Finset Energy Rademacher SimpleGraph
noncomputable section

variable {V I J B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq J]

def tests (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I → V)
    (a : I → ℝ) (tag : I → J) (n K : ℕ) : V ⊕ Box x y (2^K) → J → ℝ :=
  Sum.elim (stepCoeff G x y a tag n) (boxCoeff a tag)

def lim (x y : I → V) (K : ℕ) (η α : ℝ) : V ⊕ Box x y (2^K) → ℝ :=
  Sum.elim (fun _ => η) (boxBound α)

def ord (x y : I → V) (K t : ℕ) : V ⊕ Box x y (2^K) → ℕ :=
  Sum.elim (fun _ => 2^K) (order t)

variable {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {a : I → ℝ} {tag : I → J}
    {K n : ℕ} {η α : ℝ}

/-- Vertex tests occupy the lowest order. Every large rectangle has
    strictly greater order, so the two counting bounds do not overlap. -/
private lemma count_tests (x y : I → V) (N K t : ℕ)
    (hx : ∀ v, #(univ.filter fun i => x i = v) ≤ N)
    (hy : ∀ v, #(univ.filter fun i => y i = v) ≤ N)
    (ht : 0 < t) (hn : 8 * Fintype.card V ≤ 2^(2^K))
    (hd : 2*(N+1)^2 ≤ 2^t) (s : ℕ) :
    4 * #(univ.filter (fun z => ord x y K t z = s)) ≤ 2^s := by
  let Z := V ⊕ Box x y (2^K)
  by_cases he : s = 2^K
  · subst s
    have hsub : univ.filter (fun z => ord x y K t z = 2^K) ⊆
        univ.image (Sum.inl : V → Z) := by
      rintro (v | z) hz
      · exact mem_image_of_mem _ (mem_univ v)
      · have hz' : t * (z.val.1.card + z.val.2.card) = 2^K := (mem_filter.mp hz).2
        have hlt := z.property.1
        exact (hlt.not_ge ((Nat.le_mul_of_pos_left _ ht).trans hz'.le)).elim
    have hcard := (card_le_card hsub).trans card_image_le
    rw [card_univ] at hcard
    omega
  · let T := univ.filter (fun z : Box x y (2^K) => order t z = s)
    have hsub : univ.filter (fun z => ord x y K t z = s) ⊆
        T.image (Sum.inr : Box x y (2^K) → Z) := by
      rintro (v | z) hz
      · exact (he (mem_filter.mp hz).2.symm).elim
      · exact mem_image_of_mem _ (show z ∈ T from mem_filter.mpr
          ⟨mem_univ _,(mem_filter.mp hz).2⟩)
    exact (Nat.mul_le_mul_left 4 ((card_le_card hsub).trans card_image_le)).trans
      (order_count x y N (2^K) t hx hy ht hn hd s)

variable [Fintype J]

/-- A word that passes this single family controls both the smoothed
    divergence and every large atomic rectangle. -/
theorem Host.scalar_pass (w : J → Bool)
    (hw : ∀ z, |run (tests G x y a tag n K) w z| ≤ lim x y K η α z) :
    (∀ v, |run (stepCoeff G x y a tag n) w v| ≤ η) ∧
    Large x y (signs a tag w) (2^K) α := by
  refine ⟨fun v => hw (.inl v), ?_⟩
  intro S T hsize hat
  let z : Box x y (2^K) := ⟨(S,T),hsize,hat⟩
  have he : |bil x y (signs a tag w) (bit S) (bit T)| ≤ boxBound α z := by
    rw [show bil x y (signs a tag w) (bit S) (bit T) =
      ∑ j, sgn w j * boxCoeff a tag z j from box_eval a tag z w]
    exact hw (.inr z)
  have h := pow_le_pow_left₀ (abs_nonneg _) he 2
  rw [sq_abs,boxBound,mul_pow,Real.sq_sqrt (by positivity),← mul_assoc] at h
  exact h

variable [DecidableEq B] {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {F : Finset I} {k ℓ N t : ℕ} {r d D C β ξ R : ℝ}

/-- Positivity, variance and the number of tests at each order are the
    three scalar inputs to the simultaneous moment budget. -/
theorem Host.scalar (H : Host G x y right b k r d D C)
    (p : Pattern x y b F a tag ℓ β)
    (h : Plan I V k ℓ N n K t r d D C β η ξ α R) :
    (∀ z, 0 < lim x y K η α z) ∧
    (∀ z, 8 * (ord x y K t z : ℝ) * (∑ j, (tests G x y a tag n K z j)^2) ≤
      (lim x y K η α z)^2) ∧
    (∀ s, 4 * #(univ.filter (fun z => ord x y K t z = s)) ≤ 2^s) := by
  refine ⟨?_,?_,?_⟩
  · rintro (v | z)
    · exact h.epos
    · exact boxBound_pos h.apos (Nat.succ_le_of_lt (by positivity)) z
  · rintro (v | z)
    · have hv := H.step_power a tag ℓ p.bound p.size h.base n h.radius v
      exact (mul_le_mul_of_nonneg_left hv (by positivity : 0 ≤ 8 * (↑(2^K : ℕ) : ℝ))).trans h.tail
    · exact box_variance a tag t ℓ D α p.bound p.size
        (cap_boxes G x y H.edges H.inj D H.upper) h.rect z
  · have hd (v : V) : #(incident x y v) ≤ N := by
      rw [H.degree_eq]
      exact_mod_cast (H.upper v).trans h.upper
    apply count_tests x y N K t _ _ h.tpos h.count h.bucket
    · intro v
      apply le_trans _ (hd v)
      apply card_le_card
      exact fun _ hi => mem_filter.mpr ⟨mem_univ _,.inl (mem_filter.mp hi).2⟩
    · intro v
      apply le_trans _ (hd v)
      apply card_le_card
      exact fun _ hi => mem_filter.mpr ⟨mem_univ _,.inr (mem_filter.mp hi).2⟩

#print axioms Host.scalar
#print axioms Host.scalar_pass
end
end Erdos585.Bands
