/- Apache-2.0. Local sparsity on balls implies sparsity on arbitrary small sets.
   Use a minimum violating induced subgraph and expand its intersections with
   balls in the original graph. The ball hypothesis is hereditary. -/
import CoreCut
namespace Erdos585.Energy
open Finset SimpleGraph
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj]

def ball (v : V) : ℕ → Finset V
  | 0 => {v}
  | i+1 => univ.filter fun u => u ∈ ball v i ∨ ∃ w ∈ ball v i, G.Adj u w

lemma grow (v : V) (i : ℕ) : ball G v i ⊆ ball G v (i+1) := by
  intro w hw
  rw [ball]
  exact mem_filter.mpr ⟨mem_univ _, .inl hw⟩

lemma near {v w u : V} {i : ℕ} (h : w ∈ ball G v i) (hu : G.Adj u w) :
    u ∈ ball G v (i+1) := by
  rw [ball]
  exact mem_filter.mpr ⟨mem_univ _, .inr ⟨w,h,hu⟩⟩

lemma engulf (A : Finset V) (v : V) (i : ℕ) :
    ((edgesOn G A).card:ℝ) ≤
      (edgesOn G (A \ (A ∩ ball G v i))).card + ((edgesOn G (A ∩ ball G v (i+1))).card:ℝ) := by
  have hs : edgesOn G A ⊆ edgesOn G (A \ (A ∩ ball G v i)) ∪
      edgesOn G (A ∩ ball G v (i+1)) := by
    intro e he
    obtain ⟨h,ha,hb⟩ := mem_filter.mp he
    have hed : G.Adj (firstEnd e) (lastEnd e) := by
      rw [← G.mem_edgeSet,ends_eq]; exact mem_edgeFinset.mp h
    by_cases ht : firstEnd e ∈ ball G v i
    · exact mem_union.mpr (.inr (mem_filter.mpr ⟨h,mem_inter.mpr ⟨ha,grow G v i ht⟩,
        mem_inter.mpr ⟨hb,near G ht hed.symm⟩⟩))
    by_cases hu : lastEnd e ∈ ball G v i
    · exact mem_union.mpr (.inr (mem_filter.mpr ⟨h,mem_inter.mpr ⟨ha,near G hu hed⟩,
        mem_inter.mpr ⟨hb,grow G v i hu⟩⟩))
    exact mem_union.mpr (.inl (mem_filter.mpr ⟨h,mem_sdiff.mpr ⟨ha,fun g => ht (mem_inter.mp g).2⟩,
      mem_sdiff.mpr ⟨hb,fun g => hu (mem_inter.mp g).2⟩⟩))
  exact_mod_cast (card_le_card hs).trans (card_union_le _ _)

def BallBound (G : SimpleGraph V) [DecidableRel G.Adj] (r : ℕ) (b : ℝ) : Prop :=
  ∀ (v : V) (i : ℕ), i ≤ r → ∀ S ⊆ ball G v i, ((edgesOn G S).card:ℝ) ≤ b * #S

/-- A bound b per vertex on every subgraph of a radius-r ball implies
    at most 2b per vertex in all induced subgraphs smaller than 2^r. -/
theorem small_sets {b : ℝ} {r : ℕ} (hb : 0 < b) (hl : BallBound G r b)
    (S : Finset V) (hs : #S < 2^r) : ((edgesOn G S).card:ℝ) ≤ 2*b * #S := by
  by_contra! h
  let bad := S.powerset.filter (fun A => 2*b * #A < ((edgesOn G A).card:ℝ))
  have hne : bad.Nonempty := ⟨S,mem_filter.mpr ⟨mem_powerset.mpr (by rfl),h⟩⟩
  obtain ⟨A,ha,hmin⟩ := bad.exists_min_image card hne
  obtain ⟨hm,hd⟩ := mem_filter.mp ha
  have haS := mem_powerset.mp hm
  have hn : A.Nonempty := by
    by_contra! h₀
    simp [h₀,edgesOn,inside] at hd
  obtain ⟨v,hv⟩ := hn
  have hsize : ∀ i ≤ r, 2^i ≤ #(A ∩ ball G v i) := by
    intro i
    induction i with
    | zero =>
      intro _
      simp [ball,hv]
    | succ i ih =>
      intro hi
      have hh := ih (by omega)
      let T := A ∩ ball G v i
      have hT : 0 < #T := lt_of_lt_of_le (by positivity) hh
      have hsum : #(A \ T) + #T = #A := card_sdiff_add_card_eq_card inter_subset_left
      have hh' : ((edgesOn G (A \ T)).card:ℝ) ≤ 2*b * #(A \ T) := by
        by_contra! hx
        have hle := hmin (A \ T) (mem_filter.mpr ⟨mem_powerset.mpr (sdiff_subset.trans haS),hx⟩)
        omega
      have hs' : (#(A \ T):ℝ) + #T = #A := by exact_mod_cast hsum
      have hbound := hl v (i+1) hi (A ∩ ball G v (i+1)) inter_subset_right
      have hold := engulf G A v i
      change ((edgesOn G A).card:ℝ) ≤ (edgesOn G (A \ T)).card +
        ((edgesOn G (A ∩ ball G v (i+1))).card:ℝ) at hold
      have he : (2:ℝ) * #T ≤ #(A ∩ ball G v (i+1)) := by
        apply le_of_mul_le_mul_left _ hb
        linarith only [hold,hd,hh',hbound,congrArg (fun z : ℝ => b*z) hs']
      have hz : 2 * #T ≤ #(A ∩ ball G v (i+1)) := by exact_mod_cast he
      rw [pow_succ]
      change 2^i ≤ #T at hh
      omega
  exact hs.not_ge ((hsize r le_rfl).trans (card_le_card (inter_subset_left.trans haS)))

theorem ball_core {d k r : ℕ} (hd : 36 ≤ d) (hne : Nonempty V)
    (hn : Fintype.card V ≤ 2^k) (h : G.IsRegularOfDegree d)
    (hr : k+1 < 2^r) (hl : BallBound G r 3) :
    ∃ A : Finset V, A.Nonempty ∧ (∀ v ∈ A, (d : ℝ)/3 ≤ localDeg G A v) ∧
      Expands (edgesOn G A) firstEnd lastEnd A ((d:ℝ)/(6*((k:ℝ)+1))) ∧
      Poincare (edgesOn G A) firstEnd lastEnd (72*((k:ℝ)+1)^2) ∧
      ∀ B ⊆ A, B.Nonempty → B ≠ A →
        (d:ℝ)/6 ≤ cut (edgesOn G A) firstEnd lastEnd B := by
  apply regular_core_mincut G (by omega) hne hn h
  intro B hB
  apply (small_sets G (by norm_num : (0:ℝ)<3) hl B (hB.trans_lt hr)).trans
  have hd' : (36:ℝ) ≤ d := by exact_mod_cast hd
  exact mul_le_mul_of_nonneg_right (by linarith only [hd']) (by positivity)

#print axioms small_sets
#print axioms ball_core
end
end Erdos585.Energy
