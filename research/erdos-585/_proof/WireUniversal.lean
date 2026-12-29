/- Apache-2.0. A common cycle support for all matchings of a sparse set. -/
import WireResult
namespace Erdos585.Wiring
open Router Finset Link Common Bands Switching Extra
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {S : Finset V} {η d T C δ : ℝ} {g : ℕ}

def Universal (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ) :=
  ∀ S : Finset V, Sparse H d T η S → S.Nonempty → Even #S →
    ∃ B : Finset V, Disjoint B S ∧
      (∀ i, load (W H i) B ≤ η/2 + δ ∧
        load ((W H ^ (100*pairRadius d T)) i) B ≤ 2/T^10) ∧
      (∀ M, Pairs S M → M ⊆ H.edgeFinset →
        ∃ Y, M ⊆ Y ∧ OneCycle H (S ∪ B) Y) ∧
      (Forest H S B → H.IsHamiltonian)

theorem universal (h : FreeEnds H d T η δ) : Universal H d T η δ := by
  intro S hs hn he
  obtain ⟨L,Z,X,_,hI⟩ := h S hs hn he
  refine ⟨sites L ∪ Z,hI.2.1,fun i => (hI.2.2.2.2 i).2.2,?_,hI.finish Subset.rfl⟩
  intro M hm hM
  obtain ⟨E,_,hc⟩ := hI.2.2.1.1 M hm
  rw [sup_eq_left.mpr (Split.sub_le hM),union_assoc S] at hc
  exact ⟨_,subset_union_right.trans subset_union_left,hc⟩

theorem sparse_of_size (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hg : 2*(100*pairRadius d T)+2 ≤ g) (he : 0 < η)
    (h₁ : (#S:ℝ) ≤ η*d/4) (h₂ : (#S:ℝ) ≤ (d^pairRadius d T)^36) :
    Sparse H d T η S := by
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  constructor
  · intro i
    have hl := (ham_degrees a hd i).1
    have hp : 0 < (H.degree i:ℝ) := lt_of_lt_of_le (by positivity) hl
    rw [pool_load,div_le_iff₀ hp]
    apply le_trans (Nat.cast_le.mpr (card_le_card inter_subset_right))
    exact h₁.trans (by linarith only [mul_le_mul_of_nonneg_left hl he.le])
  · intro i
    let K := d^pairRadius d T
    have hk : 0 < K := by unfold K; positivity
    have hw := (ham_walk (enlarge_cost a) hd (zero_lt_one.trans_le (le_max_left ..)) hg).2
    unfold load
    apply le_trans (sum_le_sum (g:=fun _ => 1/K^43) (fun v _ => (hw i v).2))
    rw [sum_const,nsmul_eq_mul]
    apply le_trans (mul_le_mul_of_nonneg_right h₂ (by positivity))
    change K^36*(1/K^43) ≤ 1/K^7
    rw [mul_one_div,div_le_div_iff₀ (by positivity) (by positivity),one_mul,← pow_add]

theorem matching_cycle (h : Universal H d T η δ) {M : Ed V}
    (hm : Pairs S M) (hM : M ⊆ H.edgeFinset) (hn : M.Nonempty) (hs : Sparse H d T η S) :
    ∃ B Y, Disjoint B S ∧ M ⊆ Y ∧ OneCycle H (S ∪ B) Y := by
  obtain ⟨z,_⟩ := hm.index
  have hc := Fintype.card_congr z
  simp only [Fintype.card_prod,Fintype.card_coe,Fintype.card_bool,mul_two] at hc
  have hpos := card_pos.mpr hn
  obtain ⟨B,hd,_,hw,_⟩ := h S hs (card_pos.mp (by omega)) ⟨#M,hc.symm⟩
  obtain ⟨Y,hY,hc'⟩ := hw M hm hM
  exact ⟨B,Y,hd,hY,hc'⟩

#print axioms universal
#print axioms sparse_of_size
#print axioms matching_cycle
end
end Erdos585.Wiring
