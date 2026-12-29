/- Apache-2.0. The conditional upper bound after the alternating
   connection lemma. Sampled is a remaining hypothesis. -/
import LoomAssemble
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585.Weave
open Erdos585.Dense Common Switching Link Wiring Separate
noncomputable section
variable {δ : ℝ}
def SampleAt (q : ℝ) (k : ℕ) (η δ : ℝ) : Prop :=
  ∃ A D : ℝ, 1 ≤ D ∧ ∀ᶠ T : ℝ in atTop, ∀ g : ℕ, A*Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
      (G : SimpleGraph V) [DecidableRel G.Adj],
      HamInput G (9*k) gapCost T g → WalkGap G (gapCost⁻¹/T^2) → Covered G (9*k) T →
      Validated G (9*k) gapCost T η δ → Sampled G (9*k) gapCost T η δ (q*(9*k)) D

theorem order_of_sample (hδ : 0 < δ) (hδ' : δ ≤ 1/40000)
    (build : ∀ η : ℝ, 0 < η → η ≤ δ → ∃ q : ℝ, 0 < q ∧ ∃ᶠ k : ℕ in atTop, SampleAt q k η δ) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  apply order_of_attachment hδ hδ'
  intro η he hle
  obtain ⟨q,hq,hb⟩ := build η he hle
  obtain ⟨M,hM⟩ := sizes_large hq
  obtain ⟨N,hN⟩ := exists_nat_gt M
  apply (hb.and_eventually (eventually_ge_atTop N)).mono
  rintro k ⟨⟨A,D,hD,hA⟩,hk⟩
  have hd : M ≤ 9*(k:ℝ) := by
    have hn : (N:ℝ) ≤ k := by exact_mod_cast hk
    linarith only [hn,hN,Nat.cast_nonneg (α:=ℝ) k]
  obtain ⟨L,T₀,_,ht,hs⟩ := hM _ hd gapCost D hD
  refine ⟨max A L,?_⟩
  filter_upwards [hA,eventually_ge_atTop T₀] with T hb hT
  intro g hg V _ _ _ G _ a hw hc hv
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (ht.trans hT)),max_le_iff] at hg
  have hz := hs T hT g hg.2
  exact attach_of_construction a hz.1 (construction a hz.1
    (reserve_sample a hz (hb g hg.1 G a hw hc hv)))

#print axioms order_of_sample

end
end Erdos585.Weave
