/- Apache-2.0. True endpoints, actual graph paths, and an optional-cut
   bound assuming only that short cycles are hit by the forced cuts. -/
import OrbitCutEdges
import OrbitCutMarkers
namespace Erdos585.Switching
open SimpleGraph Finset
noncomputable section
variable {I V K : Type} {σ : Equiv.Perm I} {cut : Finset I} {n : ↥cut → ℕ}
    {l r : I ↪ V} [DecidableEq V]

theorem CutRuns.endpoints (h : CutRuns σ cut n) (l r : I ↪ V) (v : V) :
    v ∈ ExpCut.ends l (σ.toEmbedding.trans r) cut ↔
      ∃ i : ↥cut, v = r (σ i) ∨ v = l (slot σ i (n i)) := by
  simp only [ExpCut.ends,mem_union,mem_image]
  constructor
  · rintro (⟨x,hx,rfl⟩|⟨x,hx,rfl⟩)
    · obtain ⟨i,k,hk,rfl⟩ := h.cover x
      rcases hk.eq_or_lt with h'|h'
      · subst k
        exact ⟨i,.inr rfl⟩
      · exact (h.early i k h' hx).elim
    · exact ⟨⟨x,hx⟩,.inl rfl⟩
  · rintro ⟨i,rfl|rfl⟩
    · exact .inr ⟨i,i.property,rfl⟩
    · exact .inl ⟨_,h.stop i,rfl⟩

def RunCover (H : SimpleGraph V) (l r : I ↪ V) (σ : Equiv.Perm I) (cut : Finset I)
    (n : ↥cut → ℕ) : Prop :=
  ∃ q : ∀ i : ↥cut, H.Walk (r (σ i)) (l (slot σ i (n i))),
    (∀ i, (q i).IsPath ∧ (q i).support = runList l r σ i (n i) ∧
      (q i).support.length = 2*(n i+1) ∧ (q i).support.IsChain (runStep l r σ cut)) ∧
    (∀ i j, i ≠ j → (q i).support.Disjoint (q j).support) ∧
    (∀ x, ∃ i, l x ∈ (q i).support ∧ r x ∈ (q i).support) ∧
    ∀ v, v ∈ ExpCut.ends l (σ.toEmbedding.trans r) cut ↔
      ∃ i : ↥cut, v = r (σ i) ∨ v = l (slot σ i (n i))

theorem CutRuns.path_cover (h : CutRuns σ cut n) (hsep : ∀ i j, l i ≠ r j)
    {H : SimpleGraph V} (hm : ∀ x, H.Adj (l x) (r x))
    (hl : ∀ x ∉ cut, H.Adj (l x) (r (σ x))) :
    RunCover H l r σ cut n := by
  choose q hq he using h.walk hsep hm hl
  refine ⟨q,?_,?_,?_,h.endpoints _ _⟩
  · intro i
    exact ⟨hq i,he i,by rw [he,run_size],by rw [he]; exact h.steps _ _ _⟩
  · intro i j hne
    rw [he,he]
    exact h.disjoint hsep hne
  · intro x
    obtain ⟨i,hx,hx'⟩ := h.all_pairs l r x
    exact ⟨i,by rw [he]; exact hx,by rw [he]; exact hx'⟩

variable [Fintype I] [DecidableEq I] [Fintype V] {L : ℕ} {T : ℝ}

theorem optional_cover {H : SimpleGraph V} (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ x, H.Adj (l x) (r x)) (hl : ∀ x ∉ cut, H.Adj (l x) (r (σ x)))
    (hit : ShortHit σ cut L)
    (hL : 0 < L) (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (ht : 2 ≤ T) (hn : (tests.card:ℝ) ≤ 2 * Real.exp T) :
    ∃ D : Finset I, Disjoint cut D ∧
      (∀ x, ∃ j < 4*L, σ^[j] x ∈ cut ∪ D) ∧
      (∃ m : ↥(cut ∪ D) → ℕ, CutRuns σ (cut ∪ D) m ∧ (∀ i, m i + 1 ≤ 4*L) ∧
         RunCover H l r σ (cut ∪ D) m) ∧
      (∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) D, W k v ≤
        2 * (∑ v, W k v) / L + 2*T^2*B k) ∧
      ∀ k ∈ tests, ∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) (cut ∪ D), W k v ≤
        (∑ v ∈ ExpCut.ends l (σ.toEmbedding.trans r) cut, W k v) +
          (2 * (∑ v, W k v) / L + 2*T^2*B k) := by
  obtain ⟨U,hu,n,h,hmk⟩ := markers hit
  obtain ⟨D,hD,_,hwin,hc⟩ := ExpCut.cut_paths l (σ.toEmbedding.trans r)
    (fun i j => hsep i (σ j)) n (fun i => slot σ i)
    (fun i j s t hs ht' => h.unique i j s t hs.le ht'.le)
    hL tests W B hb hw ht hn
  have hh := cross_marker h hmk hwin
  obtain ⟨m,hm'⟩ := cut_runs (σ:=σ) (cut:=cut ∪ D) (fun x => by
    obtain ⟨j,_,hj⟩ := hh x
    exact ⟨j,hj⟩)
  have hd : Disjoint cut D := by
    refine disjoint_left.mpr ?_
    intro u hcu hd
    obtain ⟨i,t,he,rfl⟩ := hD u hd
    exact h.early i t he (hu hcu)
  refine ⟨D,hd,hh,⟨m,hm',?_,hm'.path_cover hsep hm ?_⟩,hc,?_⟩
  · intro i
    obtain ⟨j,hj,hx⟩ := hh (σ i)
    by_contra! he
    exact hm'.early i j (by omega) hx
  · intro x hx
    exact hl x (fun he => hx (mem_union_left _ he))
  · intro k hk
    have sep (i j : I) : l i ≠ σ.toEmbedding.trans r j := hsep _ _
    rw [ExpCut.ends_sum l _ sep, sum_union hd, ← ExpCut.ends_sum l _ sep,
      ← ExpCut.ends_sum l _ sep]
    exact add_le_add le_rfl (hc k hk)

#print axioms CutRuns.endpoints
#print axioms CutRuns.path_cover
#print axioms optional_cover
end
end Erdos585.Switching
