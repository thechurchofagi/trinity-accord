/- Apache-2.0. Local control for the three compressed matrix tests. -/
import SignPattern
import WalkCoeff
import Patches

namespace Erdos585.Bands
open Energy Rademacher Finset SimpleGraph Matrix
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    [Fintype J] [DecidableEq J]

/-- The three edge forms before compression by the low-gradient projector. -/
def mats (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I → V)
    (a : I → ℝ) (tag : I → J) (n : ℕ) (i : Fin 3) : (J → Bool) → Matrix I I ℝ :=
  if i = 0 then firstForm a tag
  else if i = 1 then secondForm x y (fun v => (G.degree v : ℝ)) a tag
  else thirdForm x y (totalCoeff G x y a tag n)

variable [DecidableEq B] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {a : I → ℝ} {tag : I → J} {F : Finset I}
    {k ℓ N n K t : ℕ} {r d D C β η ξ α R : ℝ}

/-- A single family of patches supports all three tests. The zero-step
kernel detects shared endpoints, and higher powers cover the smoothing sum. -/
theorem Host.mat_tests (H : Host G x y right b k r d D C)
    (p : Pattern x y b F a tag ℓ β) (h : Plan I V k ℓ N n K t r d D C β η ξ α R)
    (P : Matrix I I ℝ) (hP : ∀ i, ∑ z, (P i z)^2 ≤ loss k r d D C)
    (hc : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) (i : Fin 3) :
    (∀ w, (press P (mats G x y a tag n i) w)ᵀ = press P (mats G x y a tag n i) w) ∧
    Pure (press P (mats G x y a tag n i)) ∧
    LocalControl (press P (mats G x y a tag n i)) I
      ((↑(4*ℓ*N*(N+1)^n : ℕ) : ℝ) * (↑(4*N*(N+1)^n : ℕ) : ℝ) *
        ((2+(n:ℝ)^2)^2 * loss k r d D C)) := by
  obtain ⟨S, hs, ht, hz⟩ := H.patches tag N ℓ n h.upper p.size
  refine ⟨press_symm P _ ?_, press_pure P _ ?_, press_local P _ _ _ H.nonneg hP hc
    S _ _ hs ht ?_ ?_⟩
  · unfold mats
    split
    · exact first_symm _ _
    split
    · exact second_symm _ _ _ _ _
    · exact third_symm _ _ _
  · unfold mats
    split
    · exact first_pure _ _
    split
    · exact second_pure _ _ _ _ _
    · exact third_pure _ _ _
  · intro w j u z hout
    have disj (v : V) (hv : v = x z ∨ v = y z) (e : I) (he : tag e = j) :
        ¬(x e = v ∨ y e = v) := by
      intro hve
      have hv' : v = x e ∨ v = y e := hve.imp Eq.symm Eq.symm
      have hh := hz j z hout e he v hv v hv' 0 (Nat.zero_le n)
      simp at hh
    have zero (v : V) (hv : v = x z ∨ v = y z) :
        totalCoeff G x y a tag n v j = 0 := by
      apply sum_eq_zero
      intro m hm
      apply sum_eq_zero
      intro e he
      have hw := hz j z hout e (mem_filter.mp he).2 v hv
      have hmn := (mem_range.mp hm).le
      rw [hw _ (.inl rfl) m hmn, hw _ (.inr rfl) m hmn]
      simp
    unfold mats
    split
    · exact first_zero a tag w j u z (fun he => disj _ (.inl rfl) z he (.inl rfl))
    split
    · exact second_zero _ _ _ _ _ _ _ _ _ (disj _ (.inl rfl)) (disj _ (.inr rfl))
    · exact third_zero _ _ _ _ _ _ _ (zero _ (.inl rfl)) (zero _ (.inr rfl))
  · intro w j z
    unfold mats
    split
    · exact (first_columns a tag p.bound w j z).trans (by linarith only [sq_nonneg (n:ℝ)])
    split
    · have hd (v : V) : (G.degree v : ℝ) =
          (↑(univ.filter (fun e => x e = v ∨ y e = v)).card : ℝ) := by
        rw [← H.degree_eq]
        rfl
      exact (second_columns x y (fun v => (G.degree v : ℝ)) a tag hd p.bound w j z).trans
        (le_add_of_nonneg_right (sq_nonneg _))
    · have hu (w : J → Bool) (v : V) :
          |run (totalCoeff G x y a tag n) w v| ≤ (n : ℝ) :=
        H.total_abs a tag w (divg G x y (signs a tag w)) (H.divergence _)
          (fun u => (H.div_bound p w u).trans h.bone) n v
      exact (third_columns x y (totalCoeff G x y a tag n) (n:ℝ) hu w j z).trans (le_add_of_nonneg_left (by norm_num))

#print axioms Host.mat_tests
end
end Erdos585.Bands
