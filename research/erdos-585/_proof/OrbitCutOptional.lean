/- Apache-2.0. Uniformly bounded runs after the optional cuts.
   The tests are charged on the actual deleted matching edges. -/
import OrbitCut
namespace Erdos585.Switching
open Finset Function
noncomputable section
variable {I V K : Type} [Fintype I] [DecidableEq I] [Fintype V] [DecidableEq V]
    {σ : Equiv.Perm I} {cut D : Finset I} {n : ↥cut → ℕ} {L : ℕ} {T : ℝ}

omit [Fintype I] in
theorem CutRuns.window (h : CutRuns σ cut n)
    (hh : ∀ (i : ↥cut) (s : ℕ), s+2*L ≤ n i →
      ∃ t, s ≤ t ∧ t < s+2*L ∧ slot σ i t ∈ D) (x : I) :
    ∃ j < 2*L+1, σ^[j] x ∈ cut ∪ D := by
  obtain ⟨i,s,hs,rfl⟩ := h.cover x
  by_cases ha : s+2*L ≤ n i
  · obtain ⟨t,ht,hu,hD⟩ := hh i s ha
    refine ⟨t-s,by omega,mem_union_right _ ?_⟩
    rw [slot_shift,Nat.add_sub_of_le ht]
    exact hD
  · refine ⟨n i-s,by omega,mem_union_left _ ?_⟩
    rw [slot_shift,Nat.add_sub_of_le hs]
    exact h.stop i

omit [Fintype I] [DecidableEq I] in
theorem CutRuns.bound (h : CutRuns σ cut n)
    (hit : ∀ x, ∃ j < 2*L+1, σ^[j] x ∈ cut) (i : ↥cut) : n i + 1 ≤ 2*L+1 := by
  obtain ⟨j,hj,hx⟩ := hit (σ i)
  by_contra! he
  exact h.early i j (by omega) hx

/-- Start at forced cuts. Apply optional cuts only at surviving links,
    then take the first return times for the enlarged cut set. -/
theorem optional_runs (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hit : ∀ x, ∃ j : ℕ, σ^[j] x ∈ cut)
    (hL : 0 < L) (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (ht : 2 ≤ T) (hn : (tests.card:ℝ) ≤ 2 * Real.exp T) :
    ∃ D : Finset I, Disjoint cut D ∧
      (∀ x, ∃ j < 2*L+1, σ^[j] x ∈ cut ∪ D) ∧
      (∃ m : ↥(cut ∪ D) → ℕ, CutRuns σ (cut ∪ D) m ∧ ∀ i, m i + 1 ≤ 2*L+1) ∧
      ∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) D, W k v ≤
        2 * (∑ v, W k v) / L + 2*T^2*B k := by
  obtain ⟨n,h⟩ := cut_runs hit
  obtain ⟨D,hD,_,hu,hcost⟩ := ExpCut.cut_paths l (σ.toEmbedding.trans r)
    (fun i j => hsep i (σ j)) n (fun i => slot σ i)
    (fun i j s t hs ht' => h.unique i j s t hs.le ht'.le)
    hL tests W B hb hw ht hn
  have hit' := h.window hu
  obtain ⟨m,hm⟩ := cut_runs (σ:=σ) (cut:=cut ∪ D) (fun x => by
    obtain ⟨j,_,hj⟩ := hit' x
    exact ⟨j,hj⟩)
  refine ⟨D,disjoint_left.mpr ?_,hit',⟨m,hm,hm.bound hit'⟩,hcost⟩
  intro u hc hd
  obtain ⟨i,t,he,rfl⟩ := hD u hd
  exact h.early i t he hc

#print axioms CutRuns.window
#print axioms CutRuns.bound
#print axioms optional_runs
end
end Erdos585.Switching
