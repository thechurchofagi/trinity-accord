/- Apache-2.0. The interface for adding switch vertices to the forbidden
   set before joining the prescribed pairs. No assumption of switch existence. -/
import LightTest
namespace Erdos585.Link
open Common Energy Bands Switching Finset
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    {H : SimpleGraph V} [DecidableRel H.Adj] {U R S : Finset V} {η d C T δ : ℝ} {g u : ℕ}

theorem two_budgets {K : ℝ} (ht : 2 ≤ T) (hk : T^10000 ≤ K) :
    1/K^7 + 2/K^6 ≤ 1/K^5 ∧ 2/K^6 ≤ 1/T^10 := by
  have ht₁ : 1 ≤ T := by linarith only [ht]
  have h₄ : 4 ≤ K := le_trans (by nlinarith only [ht,sq_nonneg (T-2)] : 4 ≤ T^2)
    ((pow_le_pow_right₀ ht₁ (by decide : 2 ≤ 10000)).trans hk)
  have ht₀ : 0 < T := zero_lt_one.trans_le ht₁
  have hK : 0 < K := by linarith only [h₄]
  have hK' : 2 ≤ K^5 := (by linarith only [h₄] : 2 ≤ K).trans
    (le_self_pow₀ (by linarith only [h₄]) (by decide))
  constructor
  · field_simp
    nlinarith only [h₄,sq_nonneg (K-2)]
  · rw [div_le_div_iff₀ (by positivity) (by positivity),one_mul,pow_succ K 5]
    exact mul_le_mul hK' ((pow_le_pow_right₀ ht₁ (by decide : 10 ≤ 10000)).trans hk)
      (by positivity) (by positivity)

/-- A union of base ends S and extra vertices R may be routed together.
    Paths for all the pairs are chosen at once. -/
def Joint (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ) :=
  let u := pairRadius d T
  ∃ L, InvertibleBand H L ∧ ∀ U R S : Finset V, S ⊆ U →
    (∀ i, load (W H i) U ≤ η/2) → (∀ i, load (W H i) R ≤ η/2) →
    (∀ f, zoneMass H U (L f) ≤ η/2 * massEn H (L f)) →
    (∀ i, load ((W H ^ (100*u)) i) S ≤ 1/(d^u)^7) →
    (∀ i, load ((W H ^ (100*u)) i) R ≤ 2/(d^u)^6) →
    ∀ {I : Type} [Fintype I] [DecidableEq I] (z : I × Bool ↪ ↥(S ∪ R)),
      ∃ Q : ∀ i, H.Walk (z (i,false)).val (z (i,true)).val,
        (∀ i, (Q i).IsPath ∧ Disjoint (interior (Q i)) (U ∪ R) ∧ (interior (Q i)).Nonempty) ∧
        (Set.univ : Set I).PairwiseDisjoint (fun i => interior (Q i)) ∧
        let Z := univ.biUnion fun i => interior (Q i)
        ∀ v, load (W H v) Z ≤ δ ∧ load ((W H ^ (100*u)) v) Z ≤ 1/T^10 ∧
          load (W H v) (R ∪ Z) ≤ η/2 + δ ∧ load ((W H ^ (100*u)) v) (R ∪ Z) ≤ 2/T^10

theorem Routable.joint (h : Routable H d T η δ) (a : HamInput H d C T g)
    (he : 0 < η) (hc : 0 < C) (hd : (144:ℝ)^1000000 ≤ d)
    (hd' : 2^400 ≤ d) (ht : d ≤ T) (hb : 16*C/η ≤ T) : Joint H d T η δ := by
  have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : (400:ℕ) ≠ 0)).trans hd'
  have hd₀ : 0 < d := by linarith only [hd₂]
  have hp (v) : 0 < H.degree v :=
    Nat.cast_pos.mp (lt_of_lt_of_le (by positivity) (pool_degrees a hd' v).1)
  obtain ⟨L,hL,hl⟩ := light_test a hp he hc hd ht hb
  obtain ⟨hpair,hcost⟩ := two_budgets (hd₂.trans ht) (pair_radius_lower hd₂ (hd₂.trans ht))
  refine ⟨L,hL,?_⟩
  intro U R S hs hu hr hU h₁ h₂ I _ _ z
  have ht₀ := hd₀.trans_le ht
  have hR := fun i => (h₂ i).trans hcost
  have ha := hl U R hu hr hU (fun i => (hR i).trans
    (div_le_div_of_nonneg_right (by norm_num) (by positivity)))
  obtain ⟨Q,hQ,hdis,hm⟩ := h (U ∪ R) ha (S ∪ R) (union_subset_union hs Subset.rfl)
    (fun i => (load_sub S R (walk_nonneg H _ i)).trans ((add_le_add (h₁ i) (h₂ i)).trans hpair)) z
  refine ⟨Q,hQ,hdis,?_⟩
  intro Z v
  have hw (j) : 0 ≤ W H v j := by
    simp only [W,Matrix.of_apply]
    split <;> positivity
  exact ⟨(hm v).1,(hm v).2,(load_sub R _ hw).trans (add_le_add (hr v) (hm v).1),
    (load_sub R _ (walk_nonneg H _ v)).trans
      ((add_le_add (hR v) (hm v).2).trans_eq (by ring))⟩

#print axioms two_budgets
#print axioms Routable.joint
end
end Erdos585.Link
