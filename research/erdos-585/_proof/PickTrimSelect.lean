/- Apache-2.0. Ambient row control for the deletion pool. -/
import PickTrimMean
namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph Matrix
noncomputable section


theorem ambient_buffer_selection (D η : ℝ) (hη : 0 < η) (m : ℕ) (hd : (2:ℝ)^2000 ≤ D) (hm : 1 ≤ m)
    (hbase : 20000*(m:ℝ) ≤ D) (c : ℝ) (hc : 1 ≤ c) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type} {B : Type} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
      (b : V → V → B), Context G right b m g₀ T →
    (∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D) → Gap G right (c*T^2) →
    (∀ v, 1 - (G.degree v:ℝ)/D + 2/D ≤ 16*η) →
    ∀ {R : Type} [Fintype R] [DecidableEq R] (N : R → Finset V),
    (∀ i, ∃ r, N r = G.neighborFinset i) →
    (∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D) →
    (∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2) →
    ∃ L S, Band G L ∧ Rows G S D ∧ (∀ r, (N r ∩ S).Nonempty) ∧ ∀ Z ⊆ univ \ S, ∀ a,
      zoneMass G Z (L a) ≤ 33*η*baseEn G right (L a) := by
  obtain ⟨n,hn⟩ := pow_unbounded_of_one_lt D (by norm_num : (1:ℝ)<2)
  obtain ⟨ℓ,hℓ⟩ := Accurate.cost (width D n) (width D n) hη
  obtain ⟨A,T₀,hA,hT₀,hT⟩ := scale_radius 0 ℓ c
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T h g₀ hg V B _ _ _ _ G _ right _ b H hdeg hp hlim R _ _ N hself hrowN hcolN

  obtain ⟨s,_,hℓ',hC,hg',hv⟩ := hT T h
  obtain ⟨hb,hcost⟩ := hℓ s hℓ'
  have hlen : 2*(16*s)+2 ≤ g₀ := by
    have h₀ : 2*((32*0+64)*s)+2 ≤ g₀ := by exact_mod_cast hg'.trans hg
    omega
  have hm' : 1 ≤ (m:ℝ) := by exact_mod_cast hm
  have hd' : 1 ≤ D/3 := by linarith only [hm',hbase]
  have hc' : 1 ≤ c*T^2 := one_le_mul_of_one_le_of_one_le hc (one_le_pow₀ (hT₀.trans h))
  obtain ⟨he,hi⟩ := links_exact H.sides
  let x : Links G right → V := Bands.leftEnd
  let y : Links G right → V := Bands.rightEnd
  have hp' : Poincare univ x y (c*T^2) := by
    intro f
    obtain ⟨a,ha⟩ := hp f
    refine ⟨a,?_⟩
    have hpos (v) : 0 < G.degree v := by exact_mod_cast (zero_lt_one.trans_le (hd'.trans (hdeg v).1))
    rw [(graph_norm G x y he hi (fun i => i.property.1.ne) hpos _).1]
    simp only [dotProduct,scale, ←sq,mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)]
    exact ha
  have host : Host G x y right b (16*s) m (D/3) D (c*T^2) :=
    ⟨he,hi,fun i=>i.property.2,hm',zero_lt_one.trans_le hd',by linarith only [hd'],
      fun v => (hdeg v).1,fun v => (hdeg v).2,H.blocks,
      fun v hv p hh hl => H.cycle v hv p hh (hl.trans hlen), zero_le_one.trans hc',hp'⟩
  obtain ⟨L,P,hl,_,_,hfix,hrow,hcontract⟩ := host.sample_projector
  have hsize : 8*Fintype.card (Links G right) ≤ 2^(2^(s+4)) := by
    apply le_trans _ (hv _ H.size)
    apply Nat.mul_le_mul_left
    simpa only [Fintype.card_prod] using Fintype.card_le_of_injective (fun i : Links G right => i.val) Subtype.val_injective
  have hsmall := sampleLoss_le hd' hm' hbase (zero_le_one.trans hc') hC
  have hD : 0 < D := by linarith only [hd']
  have hpos (v) : 0 < G.degree v := by exact_mod_cast (zero_lt_one.trans_le (hd'.trans (hdeg v).1))
  have he' (i) : 1/3 ≤ (G.degree i:ℝ)/D ∧ (G.degree i:ℝ)/D ≤ 1 :=
    ⟨(le_div_iff₀ hD).mpr (by linarith only [(hdeg i).1]),(inv_bounds G hd hdeg i).1.2⟩
  obtain ⟨U,hu,hm⟩ := cube_sample hd (fun i => (G.degree i:ℝ)/D) he' n hn.le
  have hz := patch_bound G hd hdeg N hrowN hcolN U hu hm
  obtain ⟨Q,hq,hmat⟩ := ambient_buffer_local G right H.sides hd hdeg N hrowN hcolN U hu
  obtain ⟨w,hw⟩ := Accurate.simultaneous hη (fun _ => fun w => ambientArray G right D N (U w))
    (fun _ => hmat) hq (fun i => (hrow i).trans hsmall) hcontract hsize hb hcost
  obtain ⟨S,hr,hh⟩ := local_repair G hd hdeg N hrowN hcolN (U w)
  refine ⟨L,S,hl,?_,?_,?_⟩
  · intro i
    obtain ⟨r,hr'⟩ := hself i
    have h := hr r
    rw [hr',card_neighborFinset_eq_degree] at h
    exact h
  · intro r
    have h := hr r
    rw [filter_mem_eq_inter] at h
    by_contra! hn
    rw [hn,sum_empty,zero_sub,abs_neg,Nat.abs_cast] at h
    have hx := zero_lt_one.trans_le (hd'.trans (hrowN r).1)
    have hi : D^(-(1:ℝ)/16) < 1 := Real.rpow_lt_one_of_one_lt_of_neg
      (by linarith only [hd']) (by norm_num)
    exact (mul_lt_of_lt_one_left hx hi).not_ge h
  intro Z hZ a
  let f := L a
  let v := grad x y f
  have hv : v ⬝ᵥ v = baseEn G right f := by simp only [v,x,y,dotProduct,grad,baseEn,sq]
  have htest := (abs_le.mp (hw 0 v (hfix a))).2
  have heval (u) : v ⬝ᵥ (ambientArray G right D N (U u) *ᵥ v) =
      zoneMass G (ambientZone G D N (U u)) f := ambient_buffer_eval G right H.sides hpos D N (U u) f
  simp only [heval,hv] at htest
  have hbnd : zoneMass G (ambientZone G D N (U w)) f ≤ 33*η*baseEn G right f := by
    linarith only [htest,ambient_buffer_mean G right H.sides N hlim U hm hz f]
  apply le_trans _ hbnd
  have hsub := hZ.trans (ambient_buffer_subset hh)
  apply sum_le_sum
  intro i _
  apply sum_le_sum
  intro j _
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  by_cases hj : j ∈ Z
  · simp [bit,hj,hsub hj]
  · simp [bit,hj]; split <;> norm_num

#print axioms ambient_buffer_selection
end
end Erdos585.Extra
