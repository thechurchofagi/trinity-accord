/- Apache-2.0. The first path cover of Lemma 6.2, with all short
   walk rows tested at once on the actual endpoint set. -/
import CoverScale
namespace Erdos585.Switching
open SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}


variable {I : Type} [Fintype I] [DecidableEq I] {l r : I ↪ V} {law : Equiv.Perm I → ℝ}
    {A s : ℕ} {K δ : ℝ}

def WalkCover (H : SimpleGraph V) [DecidableRel H.Adj] (l r : I ↪ V)
    (σ : Equiv.Perm I) (Z : Finset I) (K : ℝ) (u : ℕ) : Prop :=
  ∃ m : ↥Z → ℕ, CutRuns σ Z m ∧ RunCover H l r σ Z m ∧
    (∀ i, ((2*(m i+1):ℕ):ℝ) ≤ K^9) ∧
    (∀ (i : ↥Z) (v : V) (a b c : ℕ), a ≤ c → c ≤ b → b < 2*(m i+1) →
      runVertex l r σ i a ∈ Energy.ball H v (2000*u) →
      runVertex l r σ i b ∈ Energy.ball H v (2000*u) →
      runVertex l r σ i c ∈ Energy.ball H v (2000*u)) ∧
    ∀ x, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) Z, (W H ^ (100*u)) x v ≤ 1/K^7

theorem PairLaw.walk_cover (a : PairLaw H l r u (10000000000*u) law δ)
    (h : CoverScale T K δ u s A) (hA : ∀ v, H.degree v ≤ A)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hw : ∀ x, ∑ v, (W H ^ (100*u)) x v = 1)
    (hw' : ∀ x v, 0 ≤ (W H ^ (100*u)) x v ∧ (W H ^ (100*u)) x v ≤ 1/K^43) :
    ∃ σ Z, 0 < law σ ∧ WalkCover H l r σ Z K u := by
  have hu := h.radius
  have hk : 0 < K := lt_of_lt_of_le (by norm_num) h.large
  have hn' : ((univ : Finset V).card:ℝ) ≤ 2*Real.exp T := by
    rw [card_univ]
    linarith only [hn,Real.exp_pos T]
  have hr := h.risk a.low (Nat.cast_nonneg _) hn' (by decide : 8 ≤ 500000)
  obtain ⟨σ,Z,Y,hσ,_,⟨m,hcut,hcov,hlen,hball⟩,_,_,ht⟩ :=
    a.cover (by omega : 2*u ≤ 4002*u) (by omega) (by omega) hA
      (by positivity : 0 < 1/K^100000000) univ
      (fun x v => (W H ^ (100*u)) x v) (fun _ => 1/K^43)
      (fun _ _ => by positivity) (fun x _ => hw' x) hr (by positivity) h.time hn'
  have hs := cover_one h.large h.time hu h.bounded (h.trials.trans h.bounded) h.cap h.cap'
  refine ⟨σ,Z ∪ Y,hσ,m,hcut,hcov,?_,fun i v => hball i v (2000*u) (by omega) (by omega),?_⟩
  · intro i
    refine le_trans ?_ hs.2
    exact_mod_cast (show 2*(m i+1) ≤ 8*⌈K^8⌉₊ by have hh := hlen i; omega)
  · intro x
    have hx := ht x (mem_univ _)
    rw [hw] at hx
    exact hx.trans (hs.1 1 zero_le_one le_rfl)

#print axioms PairLaw.walk_cover
end
end Erdos585.Switching
