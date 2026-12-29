/- Apache-2.0. Exact rounding through a balanced signed sum on an even vertex subset. -/
import FractionIdentity
import EvenReal
import Narrow

namespace Erdos585.Common
open Energy Rademacher Finset SimpleGraph
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right]
    {F : Finset (Sym2 V)} {D C : ℝ} {U : Finset V}

def Thin (F : Finset (Sym2 V)) (x y : Sym2 V → V) (D : ℝ) (S : Finset V) :=
  100 * slack D * cut F x y S < sparse D *
    min (vol F x y (bit S)) (vol F x y (bit (univ \ S)))

def EvenWalk (F : Finset (Sym2 V)) (x y : Sym2 V → V) (U : Finset V) (D : ℝ) : Prop :=
  ∀ A ⊆ U, Even A.card → ∃ σ : V → ℝ,
    (∀ i ∈ A, |σ i| = 1) ∧ (∀ i, i ∉ A → σ i = 0) ∧
    (∑ i ∈ U, σ i) = 0 ∧ ∀ T, Thin F x y D T →
      |∑ i ∈ U, σ i * (D * step F x y (bit T) i)| ≤ 100*slack D * cut F x y T

theorem integral_pool (h : Pool F x y right U D C)
    {a : V → ℝ} (ha : Fraction F x y right U D a) (hw : EvenWalk F x y U D) :
    ∃ Z ⊆ U, LocalChoice F x y right Z D ∧ ∀ T, ¬Narrow F x y right Z D T := by
  obtain ⟨_,_,_,H⟩ := h.2.1
  let J := {T : Finset V // Thin F x y D T}
  let g := fun j : J => vertexTest F x y right D j.val
  let b := fun j : J => 100*slack D * cut F x y j.val
  have hp (i : V) : side right i = 1 ∨ side right i = -1 := by
    unfold side; split <;> simp
  have hs : EvenSign U (side right) g b := by
    intro A hA he
    obtain ⟨σ,hu,hz,ht,hc⟩ := hw A hA he
    refine ⟨fun i => σ i * side right i,?_,?_,?_,?_⟩
    · intro i hi
      rw [abs_mul,hu _ hi]
      rcases hp i with hh|hh <;> norm_num [hh]
    · intro i hi
      simp [hz i hi]
    · apply Eq.trans _ ht
      apply sum_congr rfl
      intro i _
      rcases hp i with hh|hh <;> simp [hh]
    · intro j
      apply le_trans (le_of_eq ?_) (hc j.val j.property)
      congr 1
      apply sum_congr rfl
      intro i _
      unfold g vertexTest
      rcases hp i with hh|hh <;> simp only [hh] <;> ring
  obtain ⟨k,hk,hr⟩ := ha.total H.positive H.pos H.sides
  obtain ⟨R,hR,hk',hcut⟩ := even_real hs hp a (fun i hi => by
    simpa only [bit,ite_eq_left hi] using ha.1 i) k hk
  refine ⟨U \ R,sdiff_subset,h.local_of_zero sdiff_subset (hr R hR hk'),?_⟩
  intro T hT
  have htest := hcut (⟨T,hT.2⟩ : J)
  have hstep := ha.difference H.positive hR T
  change |(∑ i ∈ R, vertexTest F x y right D T i) -
    ∑ i ∈ U, a i * vertexTest F x y right D T i| ≤ 100*slack D * cut F x y T at htest
  rw [← hstep] at htest
  have htri := abs_sub_le (load F x y (eraseSource F x y right (U \ R) D) (bit T))
    (load F x y (corrected F x y right U D a) (bit T)) 0
  rw [sub_zero,sub_zero,abs_sub_comm] at htri
  linarith only [hT.1,htri,ha.2 T,htest]

#print axioms integral_pool
end
end Erdos585.Common
