/- Apache-2.0. The same graph admits both the basic connection
   and the augmented connection theorem with uniform thresholds. -/
import JointRoutes
namespace Erdos585.Link
open Common Finset
noncomputable section

theorem lemma71_joint {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/4) :
    ∃ η D : ℝ, 0 < η ∧ 2^400 ≤ D ∧
      ∀ d : ℝ, D ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 4 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj], HamInput H d C T g →
          Routable H d T η δ ∧ Joint H d T η δ := by
  obtain ⟨η,D,hη,hD,h⟩ := lemma71 hδ hδ'
  refine ⟨η,max D (144^1000000),hη,hD.trans (le_max_left ..),?_⟩
  intro d hd C
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  obtain ⟨A,T₀,ha,ht₀,hr⟩ := h d hd₁ C
  refine ⟨A,max T₀ (max d (16*max 1 C/η)),ha,ht₀.trans (le_max_left ..),?_⟩
  intro T ht g hg V _ _ _ H _ a
  obtain ⟨ht₁,ht₂⟩ := max_le_iff.mp ht
  obtain ⟨ht₃,ht₄⟩ := max_le_iff.mp ht₂
  have hroute := hr T ht₁ g hg H a
  exact ⟨hroute,hroute.joint (enlarge_cost a) hη (zero_lt_one.trans_le (le_max_left ..))
    hd₂ (hD.trans hd₁) ht₃ ht₄⟩

#print axioms lemma71_joint
end
end Erdos585.Link
