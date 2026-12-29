/- Apache-2.0. A degree sample subject to an additional test on its repair envelope. -/
import PickBoth
open Erdos585.Pick
namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph
noncomputable section


theorem guarded_degree (D : ℝ) (m : ℕ) (hd : (2:ℝ)^2000 ≤ D) (hm : 1 ≤ m)
    (hbase : 20000*(m:ℝ) ≤ D) (c : ℝ) (hc : 1 ≤ c)
    {T : ℝ} (h : 1 ≤ T) {g₀ s n : ℕ} (hn : D ≤ (2:ℝ)^n)
    (hC : c*T^2 ≤ ((2:ℝ)^s)^3) (hlen : 2*(16*s)+2 ≤ g₀)
    (hv : ∀ m : ℕ, (m:ℝ) ≤ Real.exp T → 8*(m*m) ≤ 2^(2^(s+4)))
    (hb : 3*width D n ≤ 2^s)
    (hcost : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost (width D n) (width D n)
      (4/((2:ℝ)^s)^13) ≤ allowance (width D n) ^ 2)
    {V B R : Type} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (H : Context G right b m g₀ T)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D) (hp : Gap G right (c*T^2))
    [Fintype R] [DecidableEq R] (N : R → Finset V)
    (hrows : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (hself : ∀ i, ∃ r, N r = G.neighborFinset i)
    (R₀ : Finset V → Prop)
    (ha : ∀ U : ((V × Fin n) → Bool) → Finset V,
      (∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (U w) v = bit (U w') v) →
      (∀ v, |(∑ w, bit (U w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
        (G.degree v:ℝ)/D| ≤ 1/D) →
      (∀ i, (∑ w, bit (patch G D N (U w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D) →
        Cheap (fun w => R₀ (U w))) :
    ∃ S : Finset V, S.Nonempty ∧
      (∀ r, |(∑ i ∈ (N r).filter (· ∈ S), invRate G D i) - (#(N r):ℝ)| ≤
        D^(-(1:ℝ)/16)*(#(N r):ℝ)) ∧
      Gap (G.induce (↑S : Set V)) (fun v => right v.val) ((216*c)*T^2) ∧
      ∃ X, R₀ X ∧ ∀ i, i ∉ patch G D N X → bit S i = bit X i := by
  have hm' : 1 ≤ (m:ℝ) := by exact_mod_cast hm
  have hd' : 1 ≤ D/3 := by linarith only [hm',hbase]
  have hc' : 1 ≤ c*T^2 := one_le_mul_of_one_le_of_one_le hc (one_le_pow₀ h)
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
  obtain ⟨X,hX,hguard⟩ := guarded_trial (L:=L) H.sides hd hn hdeg N hrows hcol P hfix
      (fun i => (hrow i).trans hsmall) hcontract hsize hb hcost R₀ ha
  obtain ⟨S,hw,hz⟩ := local_repair G hd hdeg N hrows hcol X
  have hr : Rows G S D := by
    intro v
    obtain ⟨r,heq⟩ := hself v
    have hx := hw r
    rw [heq,card_neighborFinset_eq_degree] at hx
    exact hx
  have hne : S.Nonempty := by
    obtain ⟨v⟩ := ‹Nonempty V›
    have hf : 0 < (↑((G.neighborFinset v).filter (· ∈ S)).card:ℝ) :=
      lt_of_lt_of_le (by linarith only [hd',(hdeg v).1]) (hr.retained hd hdeg v)
    obtain ⟨i,hi⟩ := card_pos.mp (Nat.cast_pos.mp hf)
    exact ⟨i,(mem_filter.mp hi).2⟩
  have hq := fun i => (inv_bounds G hd hdeg i).2
  have hrep : Repaired G D N X S :=
    ⟨hne,hr,sample_rows G S hd hdeg hr,hz,trial_change G hq hz,drift_change G hq hz⟩
  refine ⟨S,hne,hw,?_,X,hguard,hz⟩
  rw [mul_assoc]
  exact hrep.gap hl hX hd hdeg H.sides hp hc'

#print axioms guarded_degree
end
end Erdos585.Extra

