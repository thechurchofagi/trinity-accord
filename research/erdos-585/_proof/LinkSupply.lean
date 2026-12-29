/- Apache-2.0. A sufficient bridge supply for the disjoint connection
   conclusion. The supply itself remains to be proved in general. -/
import LinkTerminals
namespace Erdos585.Link
open Finset SimpleGraph Bands
noncomputable section
variable {V I Ω : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I] [Nonempty Ω]
    {H : SimpleGraph V} [DecidableRel H.Adj] {x y : I → V}
    {A : I → Finset Ω} {p : I → Ω → ℝ} {R ε T C d δ : ℝ} {g u : ℕ}


theorem disjoint_connections (a : Common.HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 0 < C)
    (hg : 2*(100*u)+2 ≤ g) (ht : 2 ≤ T) (hu : u = Switching.pairRadius d T)
    (hi : (Fintype.card I:ℝ) ≤ Real.exp T)
    (P : ∀ i, Ω → H.Walk (x i) (y i)) (X : I → Finset V) (B J S : Finset V)
    (hS : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    (hzone : univ.biUnion X ⊆ zone H S u)
    (hX : (Set.univ : Set I).PairwiseDisjoint X)
    (hJ : ∀ i, Disjoint (X i) J)
    (hP : ∀ i, ∀ t ∈ A i, (P i t).IsPath ∧ Disjoint (interior (P i t)) B ∧
      interior (P i t) ⊆ X i ∪ J ∧ (interior (P i t)).Nonempty)
    (hp : ∀ i, ∀ t ∈ A i, 0 ≤ p i t) (hs : ∀ i, ∑ t ∈ A i, p i t = 1)
    (hy : ∀ i, ∀ t ∈ A i, (#(interior (P i t) ∩ J):ℝ) ≤ T^4)
    (huse : ∀ v, ∑ i, hit (A i) (p i) (fun t => interior (P i t) ∩ J) v ≤ 1/T^18)
    (hlocal : ∀ v, load (W H v) (univ.biUnion X ∪ J) ≤ δ) :
    ∃ Q : ∀ i, H.Walk (x i) (y i),
      (∀ i, (Q i).IsPath ∧ Disjoint (interior (Q i)) B ∧ (interior (Q i)).Nonempty) ∧
      (Set.univ : Set I).PairwiseDisjoint (fun i => interior (Q i)) ∧
      ∀ v, load (W H v) (univ.biUnion fun i => interior (Q i)) ≤ δ ∧
        load ((W H ^ (100*u)) v) (univ.biUnion fun i => interior (Q i)) ≤ 1/T^10 := by
  have ht₁ : 1 ≤ T := by linarith only [ht]
  have ht' : 0 < T := by linarith only [ht]
  have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : (400:ℕ) ≠ 0)).trans hd
  have hk : T^10000 ≤ d^u := by rw [hu];exact Switching.pair_radius_lower hd₂ ht
  have hε : 1/(d^u)^43 ≤ 1/T^18 := one_div_le_one_div_of_le (by positivity)
    (((pow_le_pow_right₀ ht₁ (by decide : 18 ≤ 10000)).trans hk).trans
      (le_self_pow₀ ((one_le_pow₀ ht₁).trans hk) (by decide)))
  have hcst : (T^2+4)*(1/T^18*T^4) ≤ 1/(2*T^10) := by
    have h : 4 ≤ T^2 := by nlinarith only [ht,sq_nonneg (T-2)]
    field_simp
    nlinarith only [h,mul_nonneg (sub_nonneg.mpr h) (sq_nonneg T)]
  obtain ⟨Q,hq,hv,hdis,hm⟩ := choose_paths a hd hc hg ht (one_le_pow₀ ht₁) hε hi P X B J hX hJ
    (fun i t ht => ⟨(hP i t ht).1,(hP i t ht).2.1,(hP i t ht).2.2.1⟩)
    hp hs hy huse hcst hlocal (terminal_budget a hd ht hu hS hzone)
  refine ⟨Q,fun i => ⟨(hv i).1,(hv i).2,?_⟩,hdis,hm⟩
  obtain ⟨t,ht,he⟩ := hq i
  rw [he]
  exact (hP i t ht).2.2.2

#print axioms disjoint_connections
end
end Erdos585.Link
