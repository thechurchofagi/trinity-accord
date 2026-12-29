/- Apache-2.0. Expand each permutation position to a matched right-left pair. -/
import OrbitCut
namespace Erdos585.Switching
open Finset Function
noncomputable section
variable {I V : Type} {σ : Equiv.Perm I} {cut : Finset I} {n : ↥cut → ℕ}
    {l r : I ↪ V}

def runVertex (l r : I ↪ V) (σ : Equiv.Perm I) (i : I) (s : ℕ) :=
  if s % 2 = 0 then r (slot σ i (s/2)) else l (slot σ i (s/2))

def runList (l r : I ↪ V) (σ : Equiv.Perm I) (i : I) (k : ℕ) : List V :=
  List.ofFn (fun s : Fin (2*(k+1)) => runVertex l r σ i s.val)

theorem run_size (l r : I ↪ V) (σ : Equiv.Perm I) (i : I) (k : ℕ) :
    (runList l r σ i k).length = 2*(k+1) := List.length_ofFn

theorem run_mem {i : I} {k : ℕ} {v : V} :
    v ∈ runList l r σ i k ↔
      ∃ j ≤ k, v = r (slot σ i j) ∨ v = l (slot σ i j) := by
  rw [runList,List.mem_ofFn]
  constructor
  · rintro ⟨⟨s,hs⟩,rfl⟩
    refine ⟨s/2,by omega,?_⟩
    simp only [runVertex]
    split <;> simp
  · rintro ⟨j,hj,rfl|rfl⟩
    · refine ⟨⟨2*j,by omega⟩,?_⟩
      simp only [runVertex,ite_eq_left (show 2*j%2 = 0 by omega),show 2*j/2 = j by omega]
    · refine ⟨⟨2*j+1,by omega⟩,?_⟩
      simp only [runVertex,ite_eq_right (show ¬ (2*j+1)%2 = 0 by omega),
        show (2*j+1)/2 = j by omega]

theorem CutRuns.vertex_unique (h : CutRuns σ cut n) (hsep : ∀ i j, l i ≠ r j)
    (i j : ↥cut) (s t : ℕ) (hs : s < 2*(n i+1)) (ht : t < 2*(n j+1))
    (he : runVertex l r σ i s = runVertex l r σ j t) : i = j ∧ s = t := by
  have hu := h.unique i j (s/2) (t/2) (by omega) (by omega)
  unfold runVertex at he
  split_ifs at he
  · obtain ⟨hij,hst⟩ := hu (r.injective he)
    exact ⟨hij,by omega⟩
  · exact (hsep _ _ he.symm).elim
  · exact (hsep _ _ he).elim
  · obtain ⟨hij,hst⟩ := hu (l.injective he)
    exact ⟨hij,by omega⟩

theorem CutRuns.nodup (h : CutRuns σ cut n) (hsep : ∀ i j, l i ≠ r j) (i : ↥cut) :
    (runList l r σ i (n i)).Nodup := by
  rw [runList,List.nodup_ofFn]
  intro s t he
  exact Fin.ext (h.vertex_unique hsep i i s t s.isLt t.isLt he).2

theorem CutRuns.disjoint (h : CutRuns σ cut n) (hsep : ∀ i j, l i ≠ r j)
    {i j : ↥cut} (hne : i ≠ j) :
    (runList l r σ i (n i)).Disjoint (runList l r σ j (n j)) := by
  intro v hv hw
  obtain ⟨s,hs⟩ := List.mem_ofFn.mp hv
  obtain ⟨t,ht⟩ := List.mem_ofFn.mp hw
  exact hne (h.vertex_unique hsep i j s t s.isLt t.isLt (hs.trans ht.symm)).1

theorem CutRuns.all_pairs (h : CutRuns σ cut n) (l r : I ↪ V) (x : I) :
    ∃ i : ↥cut, l x ∈ runList l r σ i (n i) ∧ r x ∈ runList l r σ i (n i) := by
  obtain ⟨i,k,hk,rfl⟩ := h.cover x
  exact ⟨i,run_mem.mpr ⟨k,hk,.inr rfl⟩,run_mem.mpr ⟨k,hk,.inl rfl⟩⟩

#print axioms CutRuns.vertex_unique
#print axioms CutRuns.all_pairs
end
end Erdos585.Switching
