/- Apache-2.0. A path partition containing the base matching. Each path
   has at most 8 L vertices and meets all indicated balls in intervals. -/
import AnomalySelect
namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I : Type} [DecidableEq I] {s : ℕ}
variable [Fintype I] {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V} {u h N M : ℕ}
    {law : Equiv.Perm I → ℝ} {δ : ℝ} {z : Fin s → I} {n : Fin s → ℕ}

variable {r : I ↪ V} {R A F L : ℕ} {K : Type} {q T : ℝ}


def CoverWitness (H : SimpleGraph V) [DecidableRel H.Adj] (l r : I ↪ V)
    (σ : Equiv.Perm I) (U : Finset I) (L h R : ℕ) : Prop :=
  ∃ m : ↥U → ℕ, CutRuns σ U m ∧ RunCover H l r σ U m ∧ (∀ i, m i+1 ≤ 4*L) ∧
    ∀ (i : ↥U) (v : V) (ρ : ℕ), 2*(ρ+1) ≤ h → 2*(ρ+1) ≤ R →
      ∀ a b c : ℕ, a ≤ c → c ≤ b → b < 2*(m i+1) →
      runVertex l r σ i a ∈ Energy.ball H v ρ →
      runVertex l r σ i b ∈ Energy.ball H v ρ →
      runVertex l r σ i c ∈ Energy.ball H v ρ

theorem PairLaw.cover (a : PairLaw H l r u h law δ)
    (hR : 2*u ≤ R) (hu : 2*u ≤ h) (hh : 0 < h)
    (hA : ∀ v, H.degree v ≤ A) (hq : 0 < q)
    (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (hsmall : (tests.card:ℝ)*(forceRisk (4*L) (A+1) R h δ/q)^s < 1)
    (hL : 0 < L) (ht : 2 ≤ T) (hn : (tests.card:ℝ) ≤ 2 * Real.exp T) :
    ∃ (σ : Equiv.Perm I) (Z Y : Finset I), 0 < law σ ∧ Disjoint Z Y ∧
      CoverWitness H l r σ (Z ∪ Y) L h R ∧
      (∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) Z, W k v ≤
        forceCost s (4*L) (A+1) u q (B k) (∑ v, W k v)) ∧
      (∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) Y, W k v ≤
        2 * (∑ v, W k v) / L + 2*T^2*B k) ∧
      ∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) (Z ∪ Y), W k v ≤
        forceCost s (4*L) (A+1) u q (B k) (∑ v, W k v) +
        (2 * (∑ v, W k v) / L + 2*T^2*B k) := by
  obtain ⟨σ,Z,hσ,hc,hf⟩ := a.select hR hu hh hA hq tests W B hb hw hsmall
  have he := a.step σ hσ
  have hx := a.flip σ hσ
  have hit := record_hit hc a.sep a.base a.girth he hx
  obtain ⟨Y,hd,_,⟨m,hm,hb',hc'⟩,hy,hz⟩ :=
    optional_cover a.sep a.base (fun x _ => he x) hit hL tests W B hb hw ht hn
  refine ⟨σ,Z,Y,hσ,hd,⟨m,hm,hc',hb',?_⟩,hf,hy,fun k hk =>
    (hz k hk).trans (add_le_add_left (hf k hk) _)⟩
  intro i v ρ hρ hρ' x y z
  exact record_interval hc a.sep a.base a.girth he hx subset_union_left hm hb' i hρ hρ'

#print axioms PairLaw.cover
end
end Erdos585.Switching
