/- Apache-2.0. The jump relation supplied by the walk cover. -/
import Lemma81

namespace Erdos585.Separate
open Finset Switching
variable {V J : Type} [DecidableEq V] {H : SimpleGraph V}
    [Fintype J] {a b : J → V}

/-- A vertex can stay put or move anywhere along a path containing it. -/
def Jumps (q : ∀ i, H.Walk (a i) (b i)) (v : V) : Finset V :=
  insert v ((univ.filter fun i => v ∈ (q i).support).biUnion fun i => (q i).support.toFinset)

theorem mem_Jumps (q : ∀ i, H.Walk (a i) (b i)) (x v : V) :
    x ∈ Jumps q v ↔ x = v ∨ ∃ i, v ∈ (q i).support ∧ x ∈ (q i).support := by
  simp [Jumps]

theorem jumps_symm (q : ∀ i, H.Walk (a i) (b i)) (x v : V) :
    x ∈ Jumps q v ↔ v ∈ Jumps q x := by
  rw [mem_Jumps,mem_Jumps]
  exact or_congr eq_comm (exists_congr fun _ => and_comm)

theorem jumps_size (q : ∀ i, H.Walk (a i) (b i))
    (hd : ∀ i j, i ≠ j → (q i).support.Disjoint (q j).support)
    {M : ℝ} (hm : 1 ≤ M) (hs : ∀ i, ((q i).support.length : ℝ) ≤ M)
    (v : V) : (#(Jumps q v):ℝ) ≤ M := by
  by_cases h : ∃ i, v ∈ (q i).support
  · obtain ⟨i,hi⟩ := h
    have hsub : Jumps q v ⊆ (q i).support.toFinset := by
      intro x hx
      rw [List.mem_toFinset]
      rcases (mem_Jumps q x v).mp hx with rfl|⟨j,hj,hxj⟩
      · exact hi
      · have hij : i = j := by
          by_contra hne
          exact hd i j hne hi hj
        rw [hij]
        exact hxj
    exact (Nat.cast_le.mpr ((card_le_card hsub).trans (List.toFinset_card_le _))).trans (hs i)
  · have he : Jumps q v = {v} := by
      ext x
      rw [mem_Jumps,mem_singleton]
      exact ⟨fun hx => hx.resolve_right (fun ⟨i,hi,_⟩ => h ⟨i,hi⟩),Or.inl⟩
    rw [he,card_singleton,Nat.cast_one]
    exact hm

variable [Fintype V] [DecidableRel H.Adj] {I : Type} {l r : I ↪ V} {σ : Equiv.Perm I}
    {Z : Finset I} {K : ℝ} {u : ℕ}

theorem jump_cover (h : Switching.WalkCover H l r σ Z K u) (hk : 1 ≤ K) :
    ∃ m : ↥Z → ℕ, ∃ q : ∀ i : ↥Z, H.Walk (r (σ i)) (l (slot σ i (m i))),
      (∀ i, (q i).IsPath ∧ (q i).support = runList l r σ i (m i)) ∧
      (∀ i, i ∈ Jumps q i) ∧ (∀ i j, i ∈ Jumps q j ↔ j ∈ Jumps q i) ∧
      ∀ i, (#(Jumps q i):ℝ) ≤ K^9 := by
  obtain ⟨m,_,⟨q,hq,hd,_⟩,hs,_⟩ := h
  refine ⟨m,q,fun i => ⟨(hq i).1,(hq i).2.1⟩,
    fun i => (mem_Jumps q i i).mpr (.inl rfl),jumps_symm q,jumps_size q hd (one_le_pow₀ hk) ?_⟩
  intro i
  rw [(hq i).2.2.1]
  exact hs i

#print axioms mem_Jumps
#print axioms jump_cover
end Erdos585.Separate
