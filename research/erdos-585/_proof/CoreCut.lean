/- Apache-2.0. Remove all small cuts of the initial regular host under a
   local edge-count hypothesis. No assertion about later sampling is made. -/
import Threshold
namespace Erdos585.Energy
open Finset SimpleGraph
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V]
  (G : SimpleGraph V) [DecidableRel G.Adj]

lemma in_A (A : Finset V) : InSet (edgesOn G A) firstEnd lastEnd A :=
  fun _ he => (mem_filter.mp he).2

lemma cut_complement {A B : Finset V} (h : B ⊆ A) :
    cut (edgesOn G A) firstEnd lastEnd (A \ B) =
    cut (edgesOn G A) firstEnd lastEnd B := by
  unfold edgesOn
  rw [cut_eq (show A \ B ⊆ A from sdiff_subset),cut_eq h]
  have he : A \ (A \ B) = B := by
    ext v
    have hv : v ∈ B → v ∈ A := fun hm => h hm
    simp only [mem_sdiff]
    tauto
  rw [he]
  ring

/-- Sparsity is needed only up to k+1 vertices. Retain the dyadic core's
    density, Poincaré and expansion bounds along with the new cut bound. -/
theorem regular_core_mincut {d k : ℕ} (hd : 0 < d) (hne : Nonempty V)
    (hn : Fintype.card V ≤ 2^k) (h : G.IsRegularOfDegree d)
    (sparse : ∀ B : Finset V, #B ≤ k+1 → ((edgesOn G B).card:ℝ) ≤ (d:ℝ)/6 * #B) :
    ∃ A : Finset V, A.Nonempty ∧ (∀ v ∈ A, (d : ℝ)/3 ≤ localDeg G A v) ∧
      Expands (edgesOn G A) firstEnd lastEnd A ((d:ℝ)/(6*((k:ℝ)+1))) ∧
      Poincare (edgesOn G A) firstEnd lastEnd (72*((k:ℝ)+1)^2) ∧
      ∀ B ⊆ A, B.Nonempty → B ≠ A →
        (d:ℝ)/6 ≤ cut (edgesOn G A) firstEnd lastEnd B := by
  have hdens : (d:ℝ) / 2 * #(univ : Finset V) ≤ internal G.edgeFinset firstEnd lastEnd univ := by
    have hh := G.sum_degrees_eq_twice_card_edges
    simp only [h.degree_eq,sum_const,smul_eq_mul] at hh
    have hh' : (#(univ : Finset V):ℝ) * d = 2 * (G.edgeFinset.card:ℝ) := by exact_mod_cast hh
    simp only [internal,bit,mem_univ,ite_true,sum_const,nsmul_eq_mul,mul_one]
    linarith only [hh']
  obtain ⟨A,_,hnA,_,hdel,he,hp⟩ := expanding_core G.edgeFinset firstEnd lastEnd
    (show 0 < (d:ℝ) by exact_mod_cast hd) univ_nonempty (by simpa using hn)
    hdens (fun B _ => graph_cap G h B)
  have hh : ∀ B ⊆ A, B.Nonempty → 2 * #B ≤ #A →
      (d:ℝ)/6 ≤ cut (edgesOn G A) firstEnd lastEnd B := by
    intro B hb hneB hl
    rcases Nat.le_total #B (k+1) with hsmall|hlarge
    · have h₁ := hdel B hb
      have h₂ := sparse B hsmall
      have h₃ : (1:ℝ) ≤ (B.card:ℝ) := by exact_mod_cast (show 1 ≤ #B from card_pos.mpr hneB)
      rw [edgesOn,cut_eq hb]
      rw [← internal_eq] at h₂
      linarith only [h₁,h₂,mul_le_mul_of_nonneg_left h₃ (Nat.cast_nonneg (α := ℝ) d)]
    · apply le_trans _ (he B hb hl)
      rw [div_mul_eq_mul_div,le_div_iff₀ (by positivity)]
      have hs : (k:ℝ)+1 ≤ B.card := by exact_mod_cast hlarge
      linarith only [mul_le_mul_of_nonneg_left hs (Nat.cast_nonneg (α := ℝ) d)]
  refine ⟨A,hnA,?_,he,hp,?_⟩
  · intro v hv
    have hlow := hdel {v} (singleton_subset_iff.mpr hv)
    rw [erase_degree]
    simpa only [card_singleton,Nat.cast_one,mul_one,internal_eq] using hlow
  · intro B hb hnB hneB
    by_cases hle : 2 * #B ≤ #A
    · exact hh B hb hnB hle
    rw [← cut_complement G hb]
    have hs := card_sdiff_add_card_eq_card hb
    have ht := card_lt_card (show B ⊂ A from ⟨hb,fun h' => hneB (Subset.antisymm hb h')⟩)
    exact hh _ sdiff_subset (card_pos.mp (by omega)) (by omega)

#print axioms regular_core_mincut
end
end Erdos585.Energy
