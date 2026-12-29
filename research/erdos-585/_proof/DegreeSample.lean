/- Apache-2.0. Vertex selection at the parameters used before bisection. -/
import SampleInitial

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w

theorem degree_sample (D : ℝ) (m : ℕ) (hd : (2:ℝ)^2000 ≤ D) (hm : 1 ≤ m)
    (hbase : 20000*(m:ℝ) ≤ D) (c : ℝ) (hc : 1 ≤ c) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
      (b : V → V → B), Context G right b m g₀ T →
    (∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D) → Gap G right (c*T^2) →
    ∃ L X S, Band G L ∧ Initial G right L D X ∧ Repaired G D X S ∧
      Gap (G.induce (↑S : Set V)) (fun v => right v.val) ((216*c)*T^2) := by
  obtain ⟨n,hn⟩ := pow_unbounded_of_one_lt D (by norm_num : (1:ℝ)<2)
  obtain ⟨ℓ,hℓ⟩ := walsh_cost (width D n) (width D n)
  obtain ⟨A,T₀,hA,hT₀,hT⟩ := scale_radius 0 ℓ c
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T h g₀ hg V B _ _ _ _ G _ right _ b H hdeg hp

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
  obtain ⟨X,hX⟩ := initial_trial (L:=L) H.sides hd hn.le hdeg P hfix
      (fun i => (hrow i).trans hsmall) hcontract hsize hb hcost
  obtain ⟨S,hr⟩ := repair_joint G hd hdeg X
  exact ⟨L,X,S,hl,hX,hr,by rw [mul_assoc]; exact hr.gap hl hX hd hdeg H.sides hp hc'⟩

#print axioms degree_sample
end
end Erdos585.Common
