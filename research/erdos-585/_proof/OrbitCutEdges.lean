/- Apache-2.0. Exact ordered edge pattern and real graph paths. -/
import OrbitCutPairs
namespace Erdos585.Switching
open Finset Function SimpleGraph
noncomputable section
variable {I V : Type} {σ : Equiv.Perm I} {cut : Finset I} {n : ↥cut → ℕ}
    {l r : I ↪ V}

def runStep (l r : I ↪ V) (σ : Equiv.Perm I) (cut : Finset I) (u v : V) : Prop :=
  (∃ x, u = r x ∧ v = l x) ∨ (∃ x ∉ cut, u = l x ∧ v = r (σ x))

theorem CutRuns.steps (h : CutRuns σ cut n) (l r : I ↪ V) (i : ↥cut) :
    (runList l r σ i (n i)).IsChain (runStep l r σ cut) := by
  apply List.isChain_iff_getElem.mpr
  intro k hk
  rw [run_size] at hk
  simp only [runList,List.getElem_ofFn,runVertex]
  by_cases he : k % 2 = 0
  · rw [ite_eq_left he,ite_eq_right (show ¬ (k+1)%2 = 0 by omega),
      show (k+1)/2 = k/2 by omega]
    exact .inl ⟨_,rfl,rfl⟩
  · rw [ite_eq_right he,ite_eq_left (show (k+1)%2 = 0 by omega),
      show (k+1)/2 = k/2+1 by omega,slot_next]
    exact .inr ⟨_,h.early i (k/2) (by omega),rfl,rfl⟩

theorem run_begin {i : I} {k : ℕ} (hne : runList l r σ i k ≠ []) :
    (runList l r σ i k).head hne = r (σ i) := by
  unfold runList at *
  rw [List.head_ofFn]
  simp [runVertex]

theorem run_final {i : I} {k : ℕ} (hne : runList l r σ i k ≠ []) :
    (runList l r σ i k).getLast hne = l (slot σ i k) := by
  unfold runList at *
  rw [List.getLast_ofFn]
  simp only [runVertex,ite_eq_right (show ¬ (2*(k+1)-1)%2 = 0 by omega),
    show (2*(k+1)-1)/2 = k by omega]

theorem CutRuns.walk (h : CutRuns σ cut n) (hsep : ∀ i j, l i ≠ r j)
    {H : SimpleGraph V} (hm : ∀ x, H.Adj (l x) (r x))
    (hl : ∀ x ∉ cut, H.Adj (l x) (r (σ x))) (i : ↥cut) :
    ∃ q : H.Walk (r (σ i)) (l (slot σ i (n i))),
      q.IsPath ∧ q.support = runList l r σ i (n i) := by
  have hn : runList l r σ i (n i) ≠ [] := by
    intro he
    have hz := run_size l r σ i (n i)
    rw [he,List.length_nil] at hz
    omega
  have hc : (runList l r σ i (n i)).IsChain H.Adj := by
    apply List.isChain_iff_getElem.mpr
    intro k hk
    rcases List.isChain_iff_getElem.mp (h.steps l r i) k hk with
      ⟨x,he,he'⟩|⟨x,hx,he,he'⟩
    · rw [he,he']
      exact (hm _).symm
    · rw [he,he']
      exact hl _ hx
  let q := (Walk.ofSupport _ hn hc).copy (run_begin hn) (run_final hn)
  have he : q.support = runList l r σ i (n i) := by
    unfold q
    rw [Walk.support_copy,Walk.support_ofSupport]
  exact ⟨q,by rw [Walk.isPath_def,he]; exact h.nodup hsep i,he⟩

#print axioms CutRuns.steps
#print axioms CutRuns.walk
end
end Erdos585.Switching
