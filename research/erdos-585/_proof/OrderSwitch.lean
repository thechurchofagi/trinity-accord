/- Apache-2.0. A counterexample must obstruct forest attachment,
   even with an automatically chosen network of switches. -/
import OrderRoutes
import WireEdge
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585
open Erdos585.Dense Common Switching Link Wiring
noncomputable section

def SwitchFailure (d C T : ℝ) (g : ℕ) (η δ : ℝ) : Prop :=
  ∃ (V : Type) (_ : Fintype V) (_ : DecidableEq V) (_ : Nonempty V)
    (G : SimpleGraph V) (_ : DecidableRel G.Adj),
    HamInput G d C T g ∧ WalkGap G (C⁻¹/T^2) ∧ Covered G d T ∧
      Validated G d C T η δ ∧ Obstruction G d C T η δ ∧ ¬Attachment G d C T η δ ∧
      (∀ (p : V → Prop) [DecidablePred p], (∀ i j, G.Adj i j → (p i ↔ ¬p j)) →
        ∀ x y, G.Adj x y → ∃ B Y, Leftover G d C T η δ p {x,y} B ∧ s(x,y) ∈ Y ∧
          OneCycle G ({x,y} ∪ B) Y ∧ ¬Forest G {x,y} B) ∧ ¬G.IsHamiltonian

def SwitchSequence (k : ℕ) (η δ : ℝ) : Prop :=
  ∃ (T : ℕ → ℝ) (g : ℕ → ℕ), Tendsto T atTop atTop ∧
    Tendsto (fun i => (g i : ℝ) / Real.log (T i)) atTop atTop ∧
    ∀ᶠ i in atTop, SwitchFailure (9*k) gapCost (T i) (g i) η δ

theorem switch_sequence (hbad : ¬SharpOrder) {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/40000) :
    ∃ η : ℝ, 0 < η ∧ η ≤ δ ∧ ∀ᶠ k : ℕ in atTop, SwitchSequence k η δ := by
  obtain ⟨η,D,hη,hle,_,h⟩ := matching_supply hδ hδ'
  obtain ⟨N,hN⟩ := exists_nat_gt D
  refine ⟨η,hη,hle,?_⟩
  filter_upwards [cover_sequence hbad,eventually_ge_atTop N] with k hk h₁
  have hd : D ≤ 9*(k:ℝ) := by
    have hn : (N:ℝ) ≤ k := by exact_mod_cast h₁
    linarith only [hn,hN,Nat.cast_nonneg (α:=ℝ) k]
  obtain ⟨A,L,_,_,hr⟩ := h _ hd gapCost
  obtain ⟨T,g,ht,hg,hj⟩ := hk
  refine ⟨T,g,ht,hg,?_⟩
  filter_upwards [ht.eventually (eventually_gt_atTop 1),ht.eventually (eventually_ge_atTop L),
    hg.eventually (eventually_ge_atTop A),hj] with i hi hl ha hj'
  have hu : A*Real.log (T i) ≤ (g i:ℝ) := (le_div_iff₀ (Real.log_pos hi)).mp ha
  obtain ⟨V,_,_,_,G,_,a,hg',hc,hf⟩ := hj'
  have hx := hr _ hl _ hu G a
  have hm := hx.1.2.2.2
  refine ⟨V,inferInstance,inferInstance,inferInstance,G,inferInstance,a,hg',hc,hx,
    hm.obstruction hf,fun ha => hf (hm.hamilton ha),?_,hf⟩
  intro p inst hb x y hxy
  obtain ⟨B,Y,hB,he,hy,hc'⟩ := hx.edge p hb hxy
  exact ⟨B,Y,hB,he,hy,fun h => hf (hc' h)⟩

/-- A sufficient missing statement. All finite graph inputs are listed
    explicitly. No switches, cables, or exterior pairings need be guessed. -/
def AttachAt (k : ℕ) (η δ : ℝ) : Prop :=
  ∃ A : ℝ, ∀ᶠ T : ℝ in atTop, ∀ g : ℕ, A*Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
      (G : SimpleGraph V) [DecidableRel G.Adj],
      HamInput G (9*k) gapCost T g → WalkGap G (gapCost⁻¹/T^2) → Covered G (9*k) T →
      Validated G (9*k) gapCost T η δ → Attachment G (9*k) gapCost T η δ

theorem order_of_attachment {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/40000)
    (attach : ∀ η : ℝ, 0 < η → η ≤ δ → ∃ᶠ k : ℕ in atTop, AttachAt k η δ) :
    (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) := by
  by_contra h
  obtain ⟨η,he,hle,hk⟩ := switch_sequence h hδ hδ'
  obtain ⟨k,⟨A,hA⟩,T,g,ht,hg,hbad⟩ := ((attach η he hle).and_eventually hk).exists
  obtain ⟨i,⟨⟨hi,hf⟩,ha⟩,hi'⟩ :=
    ((((ht.eventually (eventually_gt_atTop 1)).and (ht.eventually hA)).and
      (hg.eventually (eventually_ge_atTop A))).and hbad).exists
  obtain ⟨V,_,_,_,G,_,a,hw,hc,hv,_,hn,_⟩ := hi'
  exact hn (hf _ ((le_div_iff₀ (Real.log_pos hi)).mp ha) G a hw hc hv)

#print axioms switch_sequence
#print axioms order_of_attachment
end
end Erdos585
