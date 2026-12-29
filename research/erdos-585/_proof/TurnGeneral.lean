/- Apache-2.0. Direct form for any initial forest with the two
   endpoint counts, independently of how the forest was obtained. -/
import TurnAmbient
import HamCover
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

variable {d T : ℝ} {u : ℕ} {X Z : Finset V}

set_option maxRecDepth 32000 in
theorem lemma81_general
    (hd : 2^400 ≤ d) (ht : 2 ≤ T) (hu : 0 < u) (hk : T^10000 ≤ d^u)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H (4*(10000000*u)+4))
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ))
    (hdis : Disjoint X Z) (hw : X ∪ Z ⊆ W)
    (hx : ∀ i, (#(X ∩ Energy.ball H i (2*100000*u)):ℝ) ≤ (d^u)^25000)
    (hz : ∀ i, (#(Z ∩ Energy.ball H i (2*10000000*u)):ℝ) ≤ (d^u)^2500000)
    (hf : Shape H W (X ∪ Z) Y₀) (hr : Related W (d^u) R) :
    Result H W R Y₀ ∧ Separated H W R := by
  have hq : 1 ≤ (d^u)^2000 := one_le_pow₀ ((one_le_pow₀ (one_le_two.trans ht)).trans hk)
  obtain ⟨hr',hrefl,hsym⟩ := restrict_valid hq hr.2.2 hr.1 hr.2.1
  have h := (two_depths hd ht hu hk hn hg hmax hmin hr' hrefl hsym hdis rfl hx hz hf hw).restore
  exact ⟨h,h.done⟩

theorem turns_univ {C : ℝ} {g : ℕ} (a : Common.HamInput H d C T g)
    (hc : Covered H d T) (ho : RadiusOK H d T) :
    Turns H univ (d^pairRadius d T) := by
  obtain ⟨I,_,_,_,l,r,J,hsep,hv,_,_,_,hcov⟩ := hc
  obtain ⟨σ,Z,_,hb⟩ := hcov.2
  have hm (i) (_ : i ∈ (univ : Finset V)) :
      d/2 ≤ (#(H.neighborFinset i ∩ univ):ℝ) := by
    rw [inter_univ,card_neighborFinset_eq_degree]
    exact (ham_degrees a ho.1 i).1
  exact turns_of_ball ho hm hb hsep (fun v => iff_of_true (mem_univ v) (hv v))

theorem uniform :
    ∃ M : ℝ, ∀ d : ℝ, M ≤ d → ∀ C : ℝ,
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V] (H : SimpleGraph V)
        [DecidableRel H.Adj], Common.HamInput H d C T g →
          RadiusOK H d T ∧ Covered H d T ∧ Turns H univ (d^pairRadius d T) := by
  obtain ⟨M,hM⟩ := cover_from_input
  refine ⟨max M (2^400),?_⟩
  intro d hd C
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  obtain ⟨A,T₀,ha,ht,hc⟩ := hM d hd₁ (max 1 C) (zero_lt_one.trans_le (le_max_left ..))
  let L := 10000000000*(40000/Real.log d + 16)
  refine ⟨max A L,max T₀ d,ha.trans_le (le_max_left ..),ht.trans (le_max_left ..),?_⟩
  intro T hT g hg V _ _ _ H _ a
  obtain ⟨ht₁,ht₂⟩ := max_le_iff.mp hT
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (ht.trans ht₁)),max_le_iff] at hg
  have ho := radius_ok a hd₂ ht₂ hg.2
  have hv := hc _ ht₁ _ hg.1 H (Link.enlarge_cost a)
  exact ⟨ho,hv,turns_univ a hv ho⟩

#print axioms lemma81_general
#print axioms turns_univ
#print axioms uniform
end
end Erdos585.Separate
