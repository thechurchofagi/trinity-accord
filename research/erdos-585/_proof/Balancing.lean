/- Apache-2.0. General balancing at the parameters required by the common-set construction. -/
import VertexSign
namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
theorem balancing (D : ℝ) (m : ℕ) (hd : (2:ℝ)^3000 ≤ D) (hm : 1 ≤ m)
    (hbase : 65536*(m:ℝ) ≤ D) (c : ℝ) (hc : 1 ≤ c) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
      (b : V → V → B), Context G right b m g₀ T →
      ∀ x y F, Near G x y right b F m D (c*T^2) →
        ∃ Z, LocalChoice F x y right Z D ∧
          Poincare (kept F x y Z) x y (2*(c*T^2)) ∧
          Balance (kept F x y Z) x y (univ \ Z) (side right) D (tau D) ∧
          Prepared G right b x y F Z m D (c*T^2) := by
  have hbase' : 20000*(m:ℝ) ≤ D := (mul_le_mul_of_nonneg_right
      (by norm_num : (20000:ℝ) ≤ 65536) (Nat.cast_nonneg m)).trans hbase
  obtain ⟨A,S,hA,hS,ha⟩ := deletion_pool.{u,w} D m hd hm hbase' c hc
  obtain ⟨E,L,_,_,he⟩ := vertex_signing.{u,w} D m hd hm hbase c hc
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H x y F K
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  obtain ⟨U,hp,hlow,hur⟩ := ha T hs g₀ hA' G right b H x y F K
  obtain ⟨a,hfrac⟩ := fractional_pool K hd hp hlow hur
  obtain ⟨Z,hZ,hz,hcut⟩ := integral_pool hp hfrac (he T hl g₀ hE' G right b H x y F K U hp)
  obtain ⟨herase,hgap⟩ := hp.2.2 Z hZ hz
  have hbal : Balance (kept F x y Z) x y (univ \ Z) (side right) D (tau D) := by
    by_contra hn
    obtain ⟨S',hS'⟩ := narrow_cut hd hz herase hn
    exact hcut S' hS'
  exact ⟨Z,hz,hgap,hbal,restrict_state G x y right b F K.sub K.ends K.sides K.size
    (univ \ Z) hgap hbal⟩

#print axioms balancing
end
end Erdos585.Common
