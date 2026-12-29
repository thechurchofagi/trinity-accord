/- Apache-2.0. Short walk estimates from the Hamiltonicity hypotheses. -/
import PairLawGraph
namespace Erdos585.Switching
open SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}


omit [DecidableEq V] in
lemma ham_degrees (a : HamInput H d C T g) (hd : 2^400 ≤ d) (v : V) :
    d/2 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 2*d := by
  obtain ⟨w,hw,hs⟩ := a.2.2.2
  have hc : ∀ f ∈ H.edgeFinset, |w f - 1| ≤ 1/2 :=
    fun f hf => (hw f hf).trans ((tau_small hd).trans (by norm_num))
  refine ⟨edgeP_degree (lt_of_lt_of_le (by positivity) hd) hc hs v,?_⟩
  have hh : (∑ _ ∈ H.neighborFinset v, (1:ℝ)/2) ≤ ∑ x ∈ H.neighborFinset v, w s(v,x) := by
    apply sum_le_sum
    intro x hx
    have h := (abs_le.mp (hc _ (mem_edgeFinset.mpr (H.mem_edgeSet.mpr
      ((H.mem_neighborFinset v x).mp hx))))).1
    linarith only [h]
  rw [hs,sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree] at hh
  linarith only [hh]

lemma vector_decay (hd : 2^400 ≤ d) (u : ℕ) :
    (Real.sqrt (128/d))^(100*u) ≤ 1/(d^u)^43 := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have h1 : 1 ≤ d := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hh : (128:ℝ)^50 ≤ d^7 := by
    have he : (128:ℝ)^50 = 2^(7*50) := by rw [pow_mul]; norm_num
    rw [he]
    exact ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2)
      (by decide : 7*50 ≤ 400)).trans hd).trans (le_self_pow₀ h1 (by decide))
  rw [pow_mul,show 100 = 2*50 by decide,pow_mul,Real.sq_sqrt (by positivity),div_pow]
  have hi : (128:ℝ)^50 / d^50 ≤ 1/d^43 := by
    rw [div_le_div_iff₀ (by positivity) (by positivity),one_mul]
    apply (mul_le_mul_of_nonneg_right hh (by positivity : 0 ≤ d^43)).trans
    rw [← pow_add]
  apply (pow_le_pow_left₀ (by positivity) hi u).trans
  rw [div_pow,one_pow,← pow_mul,mul_comm 43,pow_mul]

theorem ham_walk (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 0 < C)
    (hg : 2*(100*u)+2 ≤ g) :
    (∀ x, ∑ v, (W H ^ (100*u)) x v = 1) ∧
    ∀ x v, 0 ≤ (W H ^ (100*u)) x v ∧ (W H ^ (100*u)) x v ≤ 1/(d^u)^43 := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  obtain ⟨p,_,hb,hgap⟩ := a.2.2.1
  obtain ⟨he,hi⟩ := links_exact hb
  have b : Host H (I:=Links H p) leftEnd rightEnd p (fun _ x => x) (100*u) 1 (d/2) (2*d) (C*T^2) := by
    refine ⟨he,hi,fun i => i.property.2,le_rfl,by positivity,by positivity,
      fun v => (ham_degrees a hd v).1,fun v => (ham_degrees a hd v).2,?_,?_,
      by positivity,from_degrees he hi hgap⟩
    · intro v _ c
      have h : #((H.neighborFinset v).filter (fun x => x = c)) ≤ 1 := by
        apply card_le_one_iff.mpr
        intro i j hi hj
        exact (mem_filter.mp hi).2.trans (mem_filter.mp hj).2.symm
      exact_mod_cast h
    · intro v _ P hp hl
      exact ((not_lt_of_ge (hl.trans hg)) (a.2.1 v P hp)).elim
  refine ⟨b.walk_sum _,fun x v => ⟨walk_nonneg _ _ _ _,?_⟩⟩
  refine le_trans (b.walk_max _ (Real.sqrt_nonneg _) ?_ _ le_rfl x v) (vector_decay hd u)
  rw [Real.sq_sqrt (by positivity)]
  apply le_of_eq
  field_simp
  ring

#print axioms ham_walk
end
end Erdos585.Switching
