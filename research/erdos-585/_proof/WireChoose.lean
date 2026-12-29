/- Apache-2.0. Turn selected supports into actual switch cycles. -/
import WirePack
import CoverWalk
namespace Erdos585.Wiring
open Finset Link Common Bands Switching
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U S J : Finset V} {η d T C : ℝ} {g s : ℕ}

omit [Fintype V] [DecidableRel H.Adj] in
theorem chosen_cycles (D : I → Finset V) (hd : (Set.univ : Set I).PairwiseDisjoint D)
    (hc : ∀ i, CycleSet H (D i)) (F : Finset I) :
    ∃ L, Rings H L ∧ L.length = #F ∧ sites L = F.biUnion D := by
  classical
  induction F using Finset.induction_on with
  | empty => exact ⟨[],.nil,by simp,by simp [sites]⟩
  | @insert i F hi ih =>
    obtain ⟨L,hL,hn,he⟩ := ih
    obtain ⟨v,q,hq,h₁,h₂,h₃⟩ := hc i
    have hsep : Disjoint q.support.toFinset (sites L) := by
      rw [h₃,he]
      refine disjoint_left.mpr fun x hx hx' => ?_
      obtain ⟨j,hj,hxj⟩ := mem_biUnion.mp hx'
      exact disjoint_left.mp (hd (Set.mem_univ _) (Set.mem_univ _)
        (show i ≠ j from fun h => hi (h.symm ▸ hj))) hx hxj
    exact ⟨_,.add q hq h₁ h₂ hL hsep,by simp [hn,hi],by simp [sites,h₃,he]⟩

theorem select_rings (a : HamInput H d C T g) (hc : 0 < C) (hd : 2^400 ≤ d)
    (ht : 2 ≤ T) (hg : 2*(100*pairRadius d T)+2 ≤ g)
    (hj : Disjoint U J) (hJ : ∀ v, load (W H v) J ≤ η/2)
    (hs : #S = 2*(s+1))
    (D : Fin (s * width (d^pairRadius d T)) → Finset V)
    (hdis : (Set.univ : Set _).PairwiseDisjoint D)
    (hD : ∀ i, CycleSet H (D i) ∧ D i ⊆ J ∧ #(D i) ≤ 2*radius T+2) :
    ∃ L, ReadyRings H d T η U S L := by
  let u := pairRadius d T
  let K := d^u
  have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2) (by decide)).trans hd
  have hd₀ := lt_of_lt_of_le (by norm_num : (0:ℝ) < 2) hd₂
  have ht₀ := lt_of_lt_of_le (by norm_num : (0:ℝ) < 2) ht
  have hk : T^10000 ≤ K := pair_radius_lower hd₂ ht
  have hk' : 0 < K := by unfold K; positivity
  obtain ⟨hm,hcost⟩ := thin_budget ht hk
  obtain ⟨hrow,hw⟩ := ham_walk a hd hc hg
  have hb : ∀ i j, load ((W H ^ (100*u)) i) (D j) ≤ 12*T*(1/K^43) := by
    intro i j
    have hl : (#(D j):ℝ) ≤ 12*T :=
      (Nat.cast_le.mpr (hD j).2.2).trans (rank_radius ht a.1).2
    unfold load
    apply le_trans (sum_le_sum (g := fun _ => 1/K^43) (fun v _ => (hw i v).2))
    rw [sum_const,nsmul_eq_mul]
    exact mul_le_mul_of_nonneg_right hl (by positivity)
  have ha := ExpCut.test_budget ht (a.1.trans
    (by linarith only [Real.exp_pos T] : Real.exp T ≤ 2*Real.exp T))
  obtain ⟨F,hF,hμ⟩ := select_blocks D hdis (W H ^ (100*u))
    (fun i v => (hw i v).1) (fun i => (hrow i).le) (by positivity) hb ha
    (s:=s) hm (by rw [Fintype.card_fin])
  obtain ⟨L,hr,hl,he⟩ := chosen_cycles D hdis (fun i => (hD i).1) F
  have hsub : sites L ⊆ J := he ▸ biUnion_subset.mpr fun j _ => (hD j).2.1
  refine ⟨L,hr,by rw [hl,hF,hs],hj.mono_right hsub,?_,?_⟩
  · intro i
    apply le_trans _ (hJ i)
    refine sum_le_sum_of_subset_of_nonneg hsub fun v _ _ => ?_
    simp only [W,Matrix.of_apply]
    split <;> positivity
  · intro i
    rw [he]
    exact (hμ i).trans hcost

#print axioms chosen_cycles
#print axioms select_rings
end
end Erdos585.Wiring
