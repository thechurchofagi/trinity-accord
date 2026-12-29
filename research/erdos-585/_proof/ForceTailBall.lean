/- Apache-2.0. The price of discarding records too close to a chosen record. -/
import ForceTailFamily
import TraceClass

namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V}
    {u N M : ℕ} {n : Equiv.Perm I → I → ℕ} {bad : Equiv.Perm I → Finset I}

def FarRecords (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V) (u : ℕ)
    (n : Equiv.Perm I → I → ℕ) (σ : Equiv.Perm I) (x y : I) : Prop :=
  ∀ a < n σ x, ∀ b < n σ y, l ((σ^[b]) y) ∉ Energy.ball H (l ((σ^[a]) x)) (2*u)

instance (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V) (u : ℕ)
    (n : Equiv.Perm I → I → ℕ) (σ : Equiv.Perm I) : DecidableRel (FarRecords H l u n σ) := by
  intro x y
  unfold FarRecords
  infer_instance

variable [DecidableEq I]

/-- For each pair of indices the forbidden starts inject into the radius-2u
    ball around the first record's indicated position. -/
theorem farRecords_card (hn : ∀ σ, ∀ x ∈ bad σ, n σ x ≤ N)
    (hm : ∀ v, #(Energy.ball H v (2*u)) ≤ M) (σ : Equiv.Perm I) (x : I) (hx : x ∈ bad σ) :
    #((bad σ).filter fun y => ¬FarRecords H l u n σ x y) ≤ N^2*M := by
  let A (k : ℕ × ℕ) := (bad σ).filter fun y =>
    l ((σ^[k.2]) y) ∈ Energy.ball H (l ((σ^[k.1]) x)) (2*u)
  have ha (k : ℕ × ℕ) : (A k).card ≤ M := by
    refine le_trans ?_ (hm (l ((σ^[k.1]) x)))
    apply card_le_card_of_injOn (fun y => l ((σ^[k.2]) y))
    · exact fun y hy => (mem_filter.mp hy).2
    · exact (l.injective.comp (σ.injective.iterate k.2)).injOn
  have hs : (bad σ).filter (fun y => ¬FarRecords H l u n σ x y) ⊆
      (range N ×ˢ range N).biUnion A := by
    intro y hy
    obtain ⟨hy,hh⟩ := mem_filter.mp hy
    unfold FarRecords at hh
    push Not at hh
    obtain ⟨a,ha,b,hb,hball⟩ := hh
    exact mem_biUnion.mpr ⟨(a,b),mem_product.mpr ⟨mem_range.mpr (ha.trans_le (hn σ x hx)),
      mem_range.mpr (hb.trans_le (hn σ y hy))⟩,mem_filter.mpr ⟨hy,hball⟩⟩
  refine (card_le_card hs).trans ((card_biUnion_le_card_mul _ A M (fun k _ => ha k)).trans ?_)
  rw [card_product,card_range,sq]

theorem farRecords_blocked {w : I → ℝ} {W : ℝ}
    (hn : ∀ σ, ∀ x ∈ bad σ, n σ x ≤ N)
    (hm : ∀ v, #(Energy.ball H v (2*u)) ≤ M)
    (hW : 0 ≤ W) (hw : ∀ i, w i ≤ W) :
    BlockedWeight bad (FarRecords H l u n) w ((N:ℝ)^2*M*W) := by
  intro σ x hx
  refine (sum_le_card_nsmul _ _ W (fun y _ => hw y)).trans ?_
  rw [nsmul_eq_mul]
  apply mul_le_mul_of_nonneg_right _ hW
  exact_mod_cast farRecords_card (l:=l) hn hm σ x hx

#print axioms farRecords_card
#print axioms farRecords_blocked
end
end Erdos585.Switching
