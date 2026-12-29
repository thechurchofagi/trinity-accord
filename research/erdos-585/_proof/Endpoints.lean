/- Apache-2.0. Exact reduction at the double logarithm scale. The external
   extraction and Hamiltonicity requirements are explicit propositions. -/
import FourClasses
namespace Erdos585.Dense
open Finset SimpleGraph Common Router Filter
noncomputable section

def EdgeInput {V : Type} (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ (W : Type) (_ : Fintype W) (_ : DecidableEq W) (_ : Nonempty W)
    (J : SimpleGraph W) (_ : DecidableRel J.Adj) (r : W → Prop)
    (q : ℕ) (bad : Finset (Finset (Sym2 W))), J ⊑ G ∧
    (Fintype.card W:ℝ) ≤ Real.exp T ∧
    (∀ u v, J.Adj u v → (r u ↔ ¬r v)) ∧ h ≤ q ∧ J.IsRegularOfDegree q ∧
    (∀ B ∈ bad, B ⊆ J.edgeFinset ∧ B.Nonempty) ∧
    (∀ v, ∀ p : J.Walk v v, p.IsCycle → p.length ≤ g →
      ∃ B ∈ bad, ∀ e ∈ B, e ∈ p.edges) ∧
    ∑ B ∈ bad, ((h:ℝ)/q)^B.card ≤ Fintype.card W

def LabelInput {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  (Fintype.card V:ℝ) ≤ Real.exp T ∧
  ∃ (X Y : Finset V) (N : V → Finset V) (B : Type) (_ : DecidableEq B)
    (b : V → V → B) (bad : Finset (Finset V)) (q : ℕ),
    Screen X Y N b bad g ∧ X.Nonempty ∧ Disjoint X Y ∧ h ≤ q ∧
    (∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x) ∧
    (∀ x ∈ X, load Y N x = q) ∧
    ∑ A ∈ bad, ((h:ℝ)/q)^A.card ≤ (X.card:ℝ)/32

def AtScale (A L : ℝ) (Q : ℝ → ℕ → Prop) :=
  ∃ T : ℝ, L ≤ T ∧ ∃ g : ℕ, A * Real.log T ≤ (g:ℝ) ∧ Q T g

/-- Unconditional dichotomy for every failed instance above the explicit
    threshold. Either a degree branch lacks the corresponding extraction,
    or there are four simultaneous classes with the mixed-edge obstruction. -/
theorem reduction :
    ∃ H : ℕ, 256 ≤ H ∧ ∀ h : ℕ, H ≤ h →
    ∀ A₀ L₀ : ℝ, ∃ A L : ℝ, 0 < A ∧ 1 ≤ L ∧ A₀ ≤ A ∧ L₀ ≤ L ∧
    ∀ {n : ℕ}, 0 < n → ∀ G : SimpleGraph (Fin n),
    4*n*width h n ≤ G.edgeSet.ncard → ¬ HasTwoEdgeDisjointCyclesSameVertexSet G →
    ¬ K44 ⊑ G ∧
    ((Low G (width h n) (cutoff h n) ∧ ¬AtScale A L (EdgeInput G h)) ∨
      (Spread G h (groups n) ∧ ¬AtScale A L (LabelInput G h)) ∨
      AtScale A L (Standoff G h)) := by
  classical
  obtain ⟨H,hH,ht⟩ := host_four
  refine ⟨H,hH,?_⟩
  intro h hh
  have hh' := hH.trans hh
  intro A₀ L₀
  obtain ⟨a,l,ha,hl,hf⟩ := ht h hh
  let A := max a A₀
  let L := max l L₀
  refine ⟨A,L,ha.trans_le (le_max_left ..),hl.trans (le_max_left ..),
    le_max_right ..,le_max_right ..,?_⟩
  have down : ∀ T : ℝ, L ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      l ≤ T ∧ a * Real.log T ≤ (g:ℝ) := by
    intro T hT g hg
    have hlT := (le_max_left l L₀).trans hT
    exact ⟨hlT,(mul_le_mul_of_nonneg_right (le_max_left a A₀)
      (Real.log_nonneg (hl.trans hlT))).trans hg⟩
  intro n hn G he hp
  refine ⟨no_K44 hp,?_⟩
  have h0 : 0 < h := by omega
  have hband := dense_bands G (by simpa using hn) h0 (by simpa using he)
  rw [Fintype.card_fin] at hband
  rcases hband with hlow|hhigh
  · by_cases hs : AtScale A L (EdgeInput G h)
    · obtain ⟨T,hT,g,hg,W,_,_,_,J,_,r,q,bad,hj,hv,hb,hq,hr,hu,hc,hw⟩ := hs
      exact .inr (.inr ⟨T,hT,g,hg,hf T (down T hT g hg).1 g (down T hT g hg).2 G
        (edge_to_host hj hv r hb hh' hq hr bad hu hc hw) hp⟩)
    · exact .inl ⟨hlow,hs⟩
  · right
    by_cases hs : AtScale A L (LabelInput G h)
    · obtain ⟨T,hT,g,hg,hv,X,Y,N,B,_,b,bad,q,hsc,hx,hd,hq,hu,hr,hw⟩ := hs
      exact .inr ⟨T,hT,g,hg,hf T (down T hT g hg).1 g (down T hT g hg).2 G
        (screen_to_host hsc hv hx hd (by omega) hq hu hr hw) hp⟩
    · exact .inl ⟨hhigh,hs⟩

/-- These are remaining goals. No proof of these statements is assumed
    outside theorems explicitly taking arguments of the corresponding types. -/
def LowExtraction : Prop :=
  ∀ᶠ h : ℕ in atTop, ∀ A L : ℝ, 0 < A → 1 ≤ L →
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n), ¬ K44 ⊑ G →
      ¬ HasTwoEdgeDisjointCyclesSameVertexSet G →
      Low G (width h n) (cutoff h n) → AtScale A L (EdgeInput G h)

def HighExtraction : Prop :=
  ∀ᶠ h : ℕ in atTop, ∀ A L : ℝ, 0 < A → 1 ≤ L →
    ∀ᶠ n : ℕ in atTop, ∀ G : SimpleGraph (Fin n), ¬ K44 ⊑ G →
      Spread G h (groups n) → AtScale A L (LabelInput G h)

def NoStandoff : Prop :=
  ∀ᶠ h : ℕ in atTop, ∃ A L : ℝ, ∀ n : ℕ, ∀ G : SimpleGraph (Fin n),
    ¬AtScale A L (Standoff G h)

/-- The Hamiltonian part can require larger constants than the extraction
    of the four classes. Increasing both constants is legitimate. -/
lemma AtScale.weaken {Q : ℝ → ℕ → Prop} {A L A' L' : ℝ} (ha : A ≤ A')
    (hl : L ≤ L') (h₁ : 1 ≤ L') (h : AtScale A' L' Q) : AtScale A L Q := by
  obtain ⟨T,ht,g,hg,hq⟩ := h
  exact ⟨T,hl.trans ht,g,(mul_le_mul_of_nonneg_right ha
    (Real.log_nonneg (h₁.trans ht))).trans hg,hq⟩

#print axioms reduction
end
end Erdos585.Dense
