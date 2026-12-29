/- Apache-2.0. Simultaneous signing, following the statement of Wang and Yu,
   Hexagon 2612.05410v1, Lemma 5.4. The proof uses two different walk radii.
   The first cut estimate drops the logarithm. The second matches (5.4)
   with absolute constant one. -/
import Literal

namespace Erdos585.Bands
open Energy Finset SimpleGraph
universe u v w

/-- A sufficient finite threshold for the short-cycle condition is A log T.
    M is chosen before the degree, block size, and Poincaré constant.
    All the witnesses for the proof are internal to the theorem. -/
theorem lemma54 {ε : ℝ} (he : 0 < ε) :
    ∃ M : ℝ, 4 ≤ M ∧ ∀ D r : ℝ, 1 ≤ r → M*r ≤ D →
    ∀ c : ℝ, 0 ≤ c → ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {I : Type v} {B : Type w} [Fintype V] [DecidableEq V]
      [Fintype I] [DecidableEq B] (G : SimpleGraph V) [DecidableRel G.Adj]
      (x y : I → V) (right : V → Prop) [DecidablePred right] (b : V → V → B),
    (Fintype.card V:ℝ) ≤ Real.exp T →
    (∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i) = s(v,u)) →
    Function.Injective (fun i => s(x i,y i)) →
    (∀ i, ¬right (x i) ∧ right (y i)) →
    (∀ v, D/4 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ 4*D) →
    (∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ r) →
    (∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ g₀ →
      ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z) →
    (∀ f : V → ℝ, ∃ a : ℝ, (∑ v, (G.degree v:ℝ)*(f v-a)^2) ≤
      c*T^2 * ∑ i, (f (x i) - f (y i))^2) →
    ∀ F : Finset I, ∃ σ : I → ℝ,
      Signing54 G x y right b F ε (D^(-(1:ℝ)/20)) (D^(-(1:ℝ)/20)) σ ∧
      Signing54 G x y right b F ε (D^(-(1:ℝ)/20)) (D^(-(1:ℝ)/20) * Real.log D) σ := by
  obtain ⟨M,hM,hm⟩ := degree_rate he
  refine ⟨M,hM,?_⟩
  intro D r hr hD c hc
  have hd : 4 ≤ D := hM.trans ((le_mul_of_one_le_right (by linarith only [hM]) hr).trans hD)
  have hd' : 0 < D := by linarith
  obtain ⟨q,N,t,β,ξ,α,R,hp,ho,hx,ha,hR,hu,hbase,hmix,hbox,hhigh,ht,hbuck,hrect,hb,hε,hδ⟩ :=
    hm D r hr hD
  obtain ⟨A,T₀,hA,hT₀,hs⟩ := scale_radius t (2*2^q) c
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V I B _ _ _ _ G _ x y right _ b hv hedges hinj hside hdeg hsize hcyc hgap F
  classical
  obtain ⟨j,hj,hl,hC,hk,hcard⟩ := hs T hT
  have hshort : 2*((32*t+64)*j)+2 ≤ g₀ := by exact_mod_cast hk.trans hg
  have H : Host G x y right b ((32*t+64)*j) r (D/4) (4*D) (c*T^2) :=
    ⟨hedges,hinj,hside,hr,by positivity,by positivity,fun v => (hdeg v).1,fun v => (hdeg v).2,
     hsize,fun v hv' p hp' hlen => hcyc v hv' p hp' (hlen.trans hshort),
     by positivity,from_degrees hedges hinj hgap⟩
  have plan := H.dyadic_plan hd hj hl hC (hcard _ hv) hp ho hx ha hR hu hbase hmix hbox
    hhigh ht hbuck hrect hb
  obtain ⟨σ,hσ,_⟩ := H.sign_subset F q hb plan
  have hlog : 1 ≤ Real.log D := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < (2:ℝ)⁻¹)
    rw [Real.log_inv] at h
    apply le_trans _ (Real.log_le_log (by norm_num : (0:ℝ) < 4) hd)
    rw [show (4:ℝ) = 2*2 by norm_num,Real.log_mul (by norm_num) (by norm_num)]
    linarith only [h]
  exact ⟨σ,H.translate hσ hε hδ hδ,
    H.translate hσ hε hδ (hδ.trans (le_mul_of_one_le_right (by positivity) hlog))⟩

#print axioms lemma54
end Erdos585.Bands
