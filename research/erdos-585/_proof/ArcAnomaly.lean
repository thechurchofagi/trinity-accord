/- Apache-2.0. The shortest long near-return inside a time interval
   determines a forced cut whose queried prefix has sparse local history. -/
import ArcLocalTuple
namespace Erdos585.Switching
open SimpleGraph Finset
variable {I V : Type} [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj] {h R N : ℕ}

def Anomaly (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (h R N : ℕ) (σ : Equiv.Perm I) (x : I) (j : ℕ) : Prop :=
  h ≤ j ∧ j ≤ N ∧ l ((σ^[j]) x) ∈ Energy.ball H (l x) R ∧
    ∀ a b : ℕ, a+h ≤ b → b < j →
      l ((σ^[b]) x) ∉ Energy.ball H (l ((σ^[a]) x)) R

variable {l : I ↪ V} {σ : Equiv.Perm I} {x : I} {a b : ℕ}

/-- It suffices that the interval have length at most N. The initial
    index and even the final index may be arbitrarily far along the orbit. -/
theorem anomaly_window (hh : 0 < h) (hab : a+h ≤ b) (hb : b ≤ a+N)
    (hc : l ((σ^[b]) x) ∈ Energy.ball H (l ((σ^[a]) x)) R) :
    ∃ i, a ≤ i ∧ i < b ∧ ∃ k, i+k ≤ b ∧ Anomaly H l h R N σ ((σ^[i]) x) k := by
  classical
  let P (k : ℕ) := h ≤ k ∧ ∃ i, a ≤ i ∧ i+k ≤ b ∧
    l ((σ^[k]) ((σ^[i]) x)) ∈ Energy.ball H (l ((σ^[i]) x)) R
  have hex : ∃ k, P k := by
    refine ⟨b-a,by omega,a,le_rfl,by omega,?_⟩
    rwa [← Function.iterate_add_apply,Nat.sub_add_cancel (by omega : a ≤ b)]
  let k := Nat.find hex
  obtain ⟨hk,i,hi,hib,hw⟩ := (show P k from Nat.find_spec hex)
  refine ⟨i,hi,by omega,k,hib,hk,by omega,hw,?_⟩
  intro c d hcd hd hnear
  apply Nat.find_min hex (show d-c < k by omega)
  refine ⟨by omega,c+i,by omega,by omega,?_⟩
  rw [Function.iterate_add_apply (f:=⇑σ) c i,← Function.iterate_add_apply (f:=⇑σ) (d-c) c,
    Nat.sub_add_cancel (by omega : c ≤ d)]
  exact hnear

theorem anomaly_of_close (hh : 0 < h) (hab : a+h ≤ b) (hb : b ≤ N)
    (hc : l ((σ^[b]) x) ∈ Energy.ball H (l ((σ^[a]) x)) R) :
    ∃ i, a ≤ i ∧ i < b ∧ ∃ k, Anomaly H l h R N σ ((σ^[i]) x) k := by
  obtain ⟨i,hi,hb',k,_,h⟩ := anomaly_window hh hab (by omega : b ≤ a+N) hc
  exact ⟨i,hi,hb',k,h⟩

theorem anomaly_of_return (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ i, H.Adj (l i) (r i)) (hg : Split.NoShort H (4*h+4))
    (σ : Equiv.Perm I) (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)
    (x : I) {j : ℕ} (hj : 0 < j) (hN : j ≤ N) (hr : (σ^[j]) x = x) :
    ∃ i < j, ∃ k, Anomaly H l h R N σ ((σ^[i]) x) k := by
  have hself : l x ∈ Energy.ball H (l x) R := arc_ball_in .nil (by simp)
  by_cases hh : 0 < h
  · have hlt : h < j :=
      lt_of_not_ge (fun hs => arc_no_return l r hsep hm hg σ he hf x hj hs hr)
    have hc : l ((σ^[j]) x) ∈ Energy.ball H (l ((σ^[0]) x)) R := by rw [hr]; exact hself
    obtain ⟨i,_,hi,k,hk⟩ := anomaly_of_close hh (by omega : 0+h ≤ j) hN hc
    exact ⟨i,hi,k,hk⟩
  · exact ⟨0,hj,0,by omega,Nat.zero_le _,hself,fun _ _ _ hlt => by omega⟩

theorem separated_of_no_anomaly (hh : 0 < h)
    (hfree : ∀ i < N, ∀ k, ¬ Anomaly H l h R N σ ((σ^[i]) x) k)
    (hab : a+h ≤ b) (hb : b ≤ N) :
    l ((σ^[b]) x) ∉ Energy.ball H (l ((σ^[a]) x)) R := by
  intro hc
  obtain ⟨i,_,hi,k,hk⟩ := anomaly_of_close hh hab hb hc
  exact hfree i (hi.trans_le hb) k hk

#print axioms anomaly_window
#print axioms anomaly_of_close
#print axioms anomaly_of_return
#print axioms separated_of_no_anomaly
end Erdos585.Switching
