/- Apache-2.0. Feed the finite two-budget search back into the asymptotic problem. -/
import HighClosed
import Duel
open Filter Asymptotics
namespace Erdos585.Dense
open Finset SimpleGraph Common Energy Router Posa
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {h g : ℕ} {T : ℝ}

def SparseTrap (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ (W : Type) (_ : Fintype W) (_ : DecidableEq W) (_ : Nontrivial W)
    (J : SimpleGraph W) (_ : DecidableRel J.Adj), J ⊑ G ∧
    (Fintype.card W : ℝ) ≤ Real.exp T ∧
    ∃ (p : W → Prop) (_ : DecidablePred p) (x y : Sym2 W → W)
      (L : Finset (Ed W)),
      (∀ i j, J.Adj i j → (p i ↔ ¬p j)) ∧
      L.card = 4 ∧ (∀ R ∈ L, ∀ S ∈ L, R ≠ S → Disjoint R S) ∧
      (∀ R ∈ L,
        Ready J x y (side p) R (gapCost*T^2) (target h) (tau (target h)) g ∧
        (∃ w : Sym2 W → ℝ, (∀ i ∈ R, |w i - 1| ≤ tau (target h)) ∧
          ∀ z, (∑ i ∈ R.filter (fun i => x i = z ∨ y i = z), w i) = target h) ∧
        (∀ P ⊆ R, P.card ≤ 2 → ∃ E ⊆ R, P ⊆ E ∧ RegularEdges E 2) ∧
        (∀ f, Flat R f → ∀ u v, f u = f v)) ∧
      (∀ R ∈ L, ∀ S ∈ L, R ≠ S → Duel R S J.edgeFinset (side p) g) ∧
      ∀ U ⊆ J.edgeFinset, ∀ B ⊆ J.edgeFinset, Disjoint U B →
        Blocked L U g ∨ Blocked L B g

private lemma large_target (M : ℝ) : ∃ n : ℕ, ∀ h : ℕ, n ≤ h → M ≤ target h := by
  obtain ⟨n,hn⟩ := exists_nat_gt (M*512/9)
  refine ⟨n,?_⟩
  intro h hh
  have ht : (n:ℝ) ≤ h := Nat.cast_le.mpr hh
  unfold target
  linarith only [hn,ht]

omit [Fintype V] [DecidableEq V] [DecidableRel G.Adj] in
theorem sparse_trap (hd : (2:ℝ)^3000 ≤ target h) (ht : Standoff G h T g) :
    SparseTrap G h T g := by
  obtain ⟨W,fw,eqw,nw,J,ej,hj,hc,p,dp,x,y,L,hb,hn,hsep,hgood,hfail⟩ := ht
  refine ⟨W,fw,eqw,nw,J,ej,hj,hc,p,dp,x,y,L,hb,hn,hsep,hgood,?_,hfail⟩
  intro R hr S hs hne
  rcases duel_or_hamilton (hgood R hr).1 (hgood S hs).1 hd hb (hsep R hr S hs hne)
    with h|⟨E,he,F,hf,hdis,hE,hF,_⟩
  · exact h
  · rcases hfail E he F hf hdis with h|h
    · exact (h.1 hE).elim
    · exact (h.1 hF).elim

def NoSparseTrap : Prop :=
  ∀ᶠ h : ℕ in atTop, ∃ A L : ℝ, ∀ n : ℕ, ∀ G : SimpleGraph (Fin n),
    ¬AtScale A L (SparseTrap G h)

theorem no_standoff_of_no_sparse (hs : NoSparseTrap) : NoStandoff := by
  obtain ⟨m,hm⟩ := large_target (2^3000)
  unfold NoSparseTrap at hs
  unfold NoStandoff
  filter_upwards [hs,eventually_ge_atTop m] with h hh hmh
  obtain ⟨A,L,ha⟩ := hh
  refine ⟨A,L,?_⟩
  rintro n G ⟨T,ht,g,hg,hq⟩
  exact ha n G ⟨T,ht,g,hg,sparse_trap (hm h hmh) hq⟩

#print axioms sparse_trap
#print axioms no_standoff_of_no_sparse
end
end Erdos585.Dense

namespace Erdos585
open Erdos585.Dense

theorem order_of_sparse_inputs (low : LowExtraction) (ham : NoSparseTrap) :
    (fun n : ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  order_of_two_inputs low (no_standoff_of_no_sparse ham)

#print axioms order_of_sparse_inputs
end Erdos585
