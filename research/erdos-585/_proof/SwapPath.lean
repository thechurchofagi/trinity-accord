/- Apache-2.0. The actual edges of a walk cover and propagation from the
   terminal vertices after removing one matching edge per run at most. -/
import SwapRun
namespace Erdos585.Weave
open SimpleGraph Finset Switching Wiring Router
variable {V I : Type} {H : SimpleGraph V} {l r : I ↪ V}
    {σ : Equiv.Perm I} {Z A : Finset I} {m : ↥Z → ℕ}

theorem run_edges [DecidableEq V] (hm : CutRuns σ Z m) (hc : RunCover H l r σ Z m) :
    (∀ i, H.Adj (l i) (r i)) ∧ (∀ i ∉ Z, H.Adj (l i) (r (σ i))) := by
  obtain ⟨q,hq,_⟩ := hc
  have adj (z : ↥Z) (a : ℕ) (ha : a+1 < 2*(m z+1)) :
      H.Adj (runVertex l r σ z a) (runVertex l r σ z (a+1)) := by
    have h := (q z).isChain_adj_support
    rw [(hq z).2.1] at h
    simpa only [runList,List.getElem_ofFn] using
      List.isChain_iff_getElem.mp h a (by rw [run_size]; exact ha)
  constructor
  · intro i
    obtain ⟨z,k,hk,rfl⟩ := hm.cover i
    have e := (adj z (2*k) (by omega)).symm
    simpa only [runVertex,ite_eq_left (show 2*k%2 = 0 by omega),
      ite_eq_right (show ¬ (2*k+1)%2 = 0 by omega),show (2*k+1)/2 = k by omega,
      show 2*k/2 = k by omega] using e
  · intro i hi
    obtain ⟨z,k,hk,rfl⟩ := hm.cover i
    have hlt : k < m z := lt_of_le_of_ne hk fun he => hi (he.symm ▸ hm.stop z)
    have e := adj z (2*k+1) (by omega)
    simpa only [runVertex,ite_eq_right (show ¬ (2*k+1)%2 = 0 by omega),
      ite_eq_left (show (2*k+1+1)%2 = 0 by omega),show (2*k+1)/2 = k by omega,
      show (2*k+1+1)/2 = k+1 by omega,slot_next] using e

theorem run_terminal [DecidableEq V] (hm : CutRuns σ Z m)
    (huniq : ∀ i ∈ A, ∀ j ∈ A, ∀ z : ↥Z,
      l i ∈ runList l r σ z (m z) → l j ∈ runList l r σ z (m z) → i = j)
    (p : V → Bool) (hp : ∀ i ∉ A, p (l i) = p (r i))
    (hq : ∀ i ∉ Z, p (l i) = p (r (σ i)))
    (z : ↥Z) (v : V) (hv : v ∈ runList l r σ z (m z)) :
    ∃ w ∈ ExpCut.ends l (σ.toEmbedding.trans r) Z, p w = p v := by
  let L (k : ℕ) := p (l (slot σ z k))
  let R (k : ℕ) := p (r (slot σ z k))
  have link (k : ℕ) (hk : k < m z) : L k = R (k+1) := by
    unfold L R
    rw [slot_next]
    exact hq _ (hm.early z k hk)
  have pair (k : ℕ) (hk : slot σ z k ∉ A) : L k = R k := hp _ hk
  -- A selected slot forces all later pairs to remain intact.
  have tail (k : ℕ) (hk : k ≤ m z) (ha : slot σ z k ∈ A) : L (m z) = L k := by
    have same (j : ℕ) (hj : k ≤ j) (hb : j ≤ m z) : L j = L k := by
      induction j, hj using Nat.le_induction with
      | base => rfl
      | succ j hj ih =>
        have hn : slot σ z (j+1) ∉ A := by
          intro hh
          have e := huniq _ ha _ hh z (run_mem.mpr ⟨k,hk,.inr rfl⟩)
            (run_mem.mpr ⟨j+1,hb,.inr rfl⟩)
          have := (hm.unique z z k (j+1) hk hb e).2
          omega
        rw [pair _ hn,← link j hb,ih (by omega)]
    exact same _ hk le_rfl
  let covered (b : Bool) := R 0 = b ∨ L (m z) = b
  have step (k : ℕ) (hk : k ≤ m z) (h : covered (R k)) : covered (L k) := by
    by_cases ha : slot σ z k ∈ A
    · exact .inr (tail k hk ha)
    rw [pair _ ha]
    exact h
  have right (k : ℕ) (hk : k ≤ m z) : covered (R k) := by
    induction k with
    | zero => exact .inl rfl
    | succ k ih =>
      rw [← link k hk]
      exact step k (by omega) (ih (by omega))
  have h : covered (p v) := by
    obtain ⟨k,hk,rfl|rfl⟩ := run_mem.mp hv
    · exact right k hk
    · exact step k hk (right k hk)
  rcases h with h|h
  · exact ⟨_,(hm.endpoints l r _).mpr ⟨z,.inl rfl⟩,h⟩
  · exact ⟨_,(hm.endpoints l r _).mpr ⟨z,.inr rfl⟩,h⟩

#print axioms run_edges
#print axioms run_terminal
end Erdos585.Weave
