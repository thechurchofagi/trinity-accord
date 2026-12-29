/- Apache-2.0. Quantitative hitting estimate for spread families.
   The induction uses absolute lost mass relative to the *original* index
   set J. In particular the bound stays valid on empty residual families. -/
import Loss
import RankStep
import Detection

namespace Erdos585.Dense
open Finset
noncomputable section

private lemma split_rate {t d : ℕ} {s : ℝ} (hd : 2 ≤ d)
    (hs : ((t+1:ℕ):ℝ)/d ≤ s) (hs' : s ≤ 1) :
    ∃ a : ℝ, (t:ℝ)/d ≤ a ∧ a ≤ 1 ∧ s = 1/(d:ℝ) + (1-1/(d:ℝ))*a := by
  have h₂ : (1:ℝ) < d := by exact_mod_cast (show 1 < d by omega)
  have hD : 0 < (d:ℝ) := by linarith
  have ho : 0 < 1-1/(d:ℝ) := sub_pos.mpr ((div_lt_one hD).mpr h₂)
  refine ⟨(s-1/d)/(1-1/d),?_,?_,?_⟩
  · rw [le_div_iff₀ ho]
    push_cast at hs
    rw [add_div] at hs
    linarith only [hs,mul_nonneg (show (0:ℝ) ≤ (t:ℝ)/d by positivity)
      (show (0:ℝ) ≤ 1/(d:ℝ) by positivity)]
  · rw [div_le_iff₀ ho]
    linarith
  · rw [mul_div_cancel₀ _ ho.ne']
    ring

variable {V I : Type} [DecidableEq V] [DecidableEq I] {U : Finset V} {J L : Finset I}
  {F R : I → Finset V} {d t : ℕ} {s : ℝ}

theorem miss_rank (hd : 2 ≤ d) (hf : Diffuse J F ((4*d^2)^2))
    (hu : ∀ i ∈ J, F i ⊆ U) (hl : L ⊆ J) (hr : ∀ i ∈ L, R i ⊆ F i)
    (hk : ∀ i ∈ L, (R i).card < 2^t) (hs : (t:ℝ)/d ≤ s) (hs' : s ≤ 1) :
    (∑ X ∈ U.powerset, law U s X * (miss L R X * (L.card:ℝ))) ≤ (t:ℝ)/d * J.card := by
  induction t generalizing L R s with
  | zero =>
    simp only [Nat.pow_zero] at hk
    simp [miss_zero L R hk]
  | succ t ih =>
    obtain ⟨a,ha,ha',rfl⟩ := split_rate hd hs hs'
    have hd₀ : 0 < d := by omega
    have hp : (1:ℝ)/d ≤ 1 := (div_le_one (by positivity : (0:ℝ)<d)).mpr
      (by exact_mod_cast (show 1 ≤ d by omega))
    have ha₀ : 0 ≤ a := le_trans (by positivity) ha
    let k := 2^(t+1)-1
    have hk₀ : 0 < k := by
      have hpow : 0 < (2:ℕ)^t := by positivity
      unfold k
      rw [pow_succ]
      omega
    have hbad := loss_bound hd₀ hk₀ hf hl hr
      (fun i hi => (hr i hi).trans (hu i (hl hi))) (fun i hi => Nat.le_sub_one_of_lt (hk i hi))
    let cost (X : Finset V) : ℝ := ((waste L R k X).card:ℝ)
    have step (X : Finset V) :
        (∑ Y ∈ U.powerset, law U a Y * (miss L R (X ∪ Y) * (L.card:ℝ))) ≤
          (t:ℝ)/d * J.card + cost X := by
      let L' := L \ waste L R k X
      let R' := scraps L R X
      have hl' : L' ⊆ L := sdiff_subset
      have hr' : ∀ i ∈ L', R' i ⊆ F i :=
        fun i hi => (scraps_sub (hl' hi)).trans (hr i (hl' hi))
      have hind := ih (hl'.trans hl) hr' (rank_step hk X) ha ha'
      have hw : waste L R k X ⊆ L := filter_subset _ _
      have hc : (L.card:ℝ) = L'.card + cost X := by
        unfold L' cost
        exact_mod_cast (card_sdiff_add_card_eq_card hw).symm
      refine le_trans ?_ (add_le_add_left hind (cost X))
      conv_rhs =>
        rhs
        rw [← one_mul (cost X),← law_mass U a,sum_mul]
      rw [← sum_add_distrib]
      apply sum_le_sum
      intro Y _
      rw [← mul_add,hc,mul_add]
      apply mul_le_mul_of_nonneg_left _ (law_nonneg ha₀ ha')
      apply add_le_add
      · exact mul_le_mul_of_nonneg_right (miss_step X Y) (Nat.cast_nonneg _)
      · exact mul_le_of_le_one_left (by unfold cost; positivity) (miss_range _ _ _).2
    rw [← law_union]
    refine le_trans (sum_le_sum fun X _ => mul_le_mul_of_nonneg_left
      (step X) (law_nonneg (by positivity) hp)) ?_
    simp only [mul_add,sum_add_distrib,← sum_mul,law_mass,one_mul]
    push_cast
    rw [add_div,add_mul]
    exact add_le_add le_rfl (by rw [one_div,inv_mul_eq_div]; rw [one_div] at hbad; exact hbad)

theorem detection_proof : Detection := by
  intro V I _ _ U J F d t s hJ hd hs hs' hf hu
  have h := miss_rank hd hf (fun i hi => (hu i hi).1) Subset.rfl
    (fun _ _ => Subset.rfl) (fun i hi => (hu i hi).2) hs hs'
  simp only [← mul_assoc,← sum_mul] at h
  exact le_of_mul_le_mul_right h (by exact_mod_cast card_pos.mpr hJ)

#print axioms miss_rank
#print axioms detection_proof
end
end Erdos585.Dense
