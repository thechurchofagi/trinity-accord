/- Apache-2.0. Simultaneous control of actual forced endpoints. -/
import AnomalyRecord
import OrbitCutBall
namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I : Type} [DecidableEq I] {s : ℕ}
variable [Fintype I] {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V} {u h N M : ℕ}
    {law : Equiv.Perm I → ℝ} {δ : ℝ} {z : Fin s → I} {n : Fin s → ℕ}

variable {r : I ↪ V} {R A F L : ℕ} {K : Type} {q T : ℝ}


def forceRisk (N A R h : ℕ) (δ : ℝ) : ℝ := ((N+1)*A^R:ℕ) * δ^h

def forceCost (s N A u : ℕ) (q B mass : ℝ) : ℝ :=
  s*(N:ℝ)^2*((A^(2*u):ℕ):ℝ)*A*B + q*A*mass

theorem PairLaw.select (a : PairLaw H l r u h law δ)
    (hR : 2*u ≤ R) (hu : 2*u ≤ h) (hh : 0 < h)
    (hA : ∀ v, H.degree v ≤ A) (hq : 0 < q)
    (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (hsmall : (tests.card:ℝ)*(forceRisk (4*L) (A+1) R h δ/q)^s < 1) :
    ∃ (σ : Equiv.Perm I) (Z : Finset I), 0 < law σ ∧ RecordCut H l σ Z h L R ∧
      ∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) Z, W k v ≤
        forceCost s (4*L) (A+1) u q (B k) (∑ v, W k v) := by
  have cap := Common.zone_ball_cap H A hA
  obtain ⟨n,hn,hr⟩ := a.records hR hu (fun v => cap v R) (4*L) s
  have h1 (v : V) : #(Energy.ball H v 1) ≤ A+1 := by simpa using cap v 1
  have hδ := a.low
  obtain ⟨σ,hσ,hf⟩ := hr.forced a.nn a.total (by positivity) hq hn
    (fun v => cap v (2*u)) (fun x => Energy.ball H (l x) 1) (fun i => h1 _)
    (ball_load l h1) tests W B hb hw hsmall
  let Z := forcedSet H l h R (4*L) σ
  refine ⟨σ,Z,hσ,anomaly_recordCut hh le_rfl
    (fun _ k hk => mem_forced.mpr ⟨k,hk⟩),hf _ ?_⟩
  intro v hv
  rcases mem_union.mp hv with hl | hr'
  · obtain ⟨x,hx,rfl⟩ := mem_image.mp hl
    exact mem_biUnion.mpr ⟨x,hx,arc_ball_in Walk.nil (by simp)⟩
  · obtain ⟨x,hx,rfl⟩ := mem_image.mp hr'
    exact mem_biUnion.mpr ⟨x,hx,arc_ball_in (a.step σ hσ x).symm.toWalk (by simp)⟩

#print axioms PairLaw.select
end
end Erdos585.Switching
