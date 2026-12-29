/- Apache-2.0. Conditional partner estimate at the radius in (6.1).
   Every matching of positive mass is a permutation between the two sides. -/
import MatchFromGraph
namespace Erdos585.Switching
open SimpleGraph Finset Common
noncomputable section
variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  [Nonempty W] {H : SimpleGraph V} [DecidableRel H.Adj]
  {J : SimpleGraph W} [DecidableRel J.Adj] {T C D d : ℝ} {g : ℕ}

variable {I : Type} [Fintype I] [DecidableEq I] {u : ℕ}
def Local (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (u : ℕ) (S : Finset I) :=
  ∀ v : V, ∀ j : ℕ, 0 < j → j ≤ u →
    #(S.filter fun i => l i ∈ Energy.ball H v j) ≤ 10*(2*j+1)

omit [Fintype I] [DecidableEq I] in
theorem local_sparse {l : I ↪ V} {S : Finset I} (hs : Local H l u S) :
    SparseHistory H l (u/2) S := by
  intro i k hk hku
  have h := hs (l i) (2*k) (by omega) (by omega)
  rw [← mul_assoc] at h
  exact h

def MatchingLaw (H : SimpleGraph V) [DecidableRel H.Adj]
    (e : W ↪ V) (J : SimpleGraph W) (u : ℕ) (δ : ℝ) : Prop :=
  ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I)
      (l r : I ↪ W) (law : Equiv.Perm I → ℝ),
    (∀ i j, l i ≠ r j) ∧ (∀ x, (∃ i, l i = x) ∨ ∃ i, r i = x) ∧
    (∀ σ, 0 ≤ law σ) ∧ (∑ σ, law σ = 1) ∧
    (∀ σ, 0 < law σ ↔ ∀ i, J.Adj (l i) (r (σ i))) ∧
    (∀ (S : Finset I) (f : I → I), (∃ σ ∈ history S f, ∀ i, J.Adj (l i) (r (σ i))) →
      0 < ∑ σ ∈ history S f, law σ) ∧
    (∀ S : Finset I, Local H (l.trans e) u S → ∀ f : I → I, ∀ x : I, x ∉ S → ∀ y : I,
      (∑ σ ∈ (history S f).filter (fun σ => σ x = y), law σ) /
        (∑ σ ∈ history S f, law σ) ≤ δ) ∧
    (∀ R S : Finset I, Disjoint R S → Local H (l.trans e) u (R ∪ S) →
      ∀ f : I → I, (∑ σ ∈ history (R ∪ S) f, law σ) ≤
        δ^R.card * ∑ σ ∈ history S f, law σ)

theorem lemma61 (e : W ↪ V) (he : ∀ i j, J.Adj i j → H.Adj (e i) (e j))
    (hj : WeightedGraph J D C T) (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H g) (hd : 16 ≤ d) (hD : 4000000 ≤ D)
    (hdT : d ≤ T) (hcomp : 16*d ≤ D^2) (hc : 0 < C)
    (hT : max (10^16) (max (160*C+1) (1/C)) ≤ T)
    (hg' : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    MatchingLaw H e J (pairRadius d T) (640/D) := by
  obtain ⟨I,_,_,_,l,r,P,hsep,hcover,hpos,h⟩ :=
    matching_data e he hj hn hg hd hD hdT hcomp hc hT hg'
  obtain ⟨h₁,h₂,h₃⟩ := partner_probability h.pos h.lt_one h.rows h.cols
  rw [show 640/D = 160*(4/D) by ring]
  refine ⟨I,inferInstance,inferInstance,inferInstance,l,r,partnerLaw P,
    hsep,hcover,h₁,h₂,fun σ => (h₃ σ).trans (forall_congr' fun i => hpos i (σ i)),?_,
    fun S hs => h.partner S (local_sparse hs),
    fun R S hd hs f => h.extension f hd (local_sparse hs)⟩
  rintro S f ⟨σ,hσ,hJ⟩
  apply history_pos h.pos h.lt_one h.rows h.cols
  exact ⟨σ,mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hσ).2,fun i => (hpos i _).mpr (hJ i)⟩⟩

#print axioms lemma61
end
end Erdos585.Switching
