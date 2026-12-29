/- Apache-2.0. Three obstructed classes in any failed host.
   The cut, weight and Poincaré information is kept on the same vertices. -/
import Collision
import Moderate
namespace Erdos585.Dense
open Finset SimpleGraph Energy Common Router
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
  [DecidableRel G.Adj] {h g : ℕ} {T : ℝ}

def Wired (R : Ed V) : Prop :=
  ∃ D X R₀ P : Ed V, Panel D R₀ P ∧ D ⊆ X ∧ Disjoint X P ∧ X ∪ P ⊆ R ∧
    RegularEdges (X ∪ R₀) 2 ∧ (Split.sub (X ∪ P)).Connected

/-- Wires can lie along paths. The starting factor may be disconnected. -/
theorem Wired.hamilton {R : Ed V} (h : Wired R) (hs : R ⊆ G.edgeFinset) :
    (Split.sub R).IsHamiltonian := by
  classical
  obtain ⟨D,X,R₀,P,hp,hd,hx,hu,hr,hc⟩ := h
  refine hp.hamilton hd hx ?_ hr hc
  intro e he
  rw [mem_edgeFinset,Split.sub,edgeSet_fromEdgeSet]
  exact ⟨hu he,no_diag hs _ (hu he)⟩

def Three (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ (W : Type) (_ : Fintype W) (_ : DecidableEq W) (_ : Nontrivial W)
    (J : SimpleGraph W) (_ : DecidableRel J.Adj), J ⊑ G ∧
    (Fintype.card W : ℝ) ≤ Real.exp T ∧
    ∃ (p : W → Prop) (_ : DecidablePred p) (x y : Sym2 W → W)
      (L : Finset (Ed W)),
      (∀ i j, J.Adj i j → (p i ↔ ¬p j)) ∧
      L.card = 3 ∧ (∀ R ∈ L, ∀ S ∈ L, R ≠ S → Disjoint R S) ∧
      ∀ R ∈ L,
        Ready J x y (side p) R (gapCost*T^2) (target h) (tau (target h)) g ∧
        (∃ w : Sym2 W → ℝ, (∀ i ∈ R, |w i - 1| ≤ tau (target h)) ∧
          ∀ z, (∑ i ∈ R.filter (fun i => x i = z ∨ y i = z), w i) = target h) ∧
        (∀ P ⊆ R, P.card ≤ 2 → ∃ E ⊆ R, P ⊆ E ∧ RegularEdges E 2) ∧
        (∀ f, Flat R f → ∀ u v, f u = f v) ∧
        Conflict R ∧ ¬Wired R ∧ ¬ (Split.sub R).IsHamiltonian

omit [Fintype V] [DecidableEq V] in
theorem packed_conflict (hpack : Packed G (target h) gapCost T 2 g)
    (hd : 2^3000 ≤ target h) : Three G h T g := by
  obtain ⟨W,fw,eqw,nw,J,ej,hj,hc,p,dp,x,y,L,hb,hn,hsep,hgood⟩ := hpack
  refine ⟨W,fw,eqw,nw,J,ej,hj,hc,p,dp,x,y,L,hb,by norm_num at hn; omega,hsep,?_⟩
  intro R hR
  obtain ⟨_,hr,hw,_,_,hnr⟩ := hgood R hR
  exact ⟨hr,hw,extend_two hr hd,fun _ hf => no_flat hr hd hf,
    conflict hr hd hnr,fun hs => hnr (hs.hamilton hr.1),hnr⟩

private lemma large_target (M : ℝ) : ∃ n : ℕ, ∀ h : ℕ, n ≤ h → M ≤ target h := by
  obtain ⟨n,hn⟩ := exists_nat_gt (M*512/9)
  refine ⟨n,?_⟩
  intro h hh
  have ht : (n:ℝ) ≤ h := Nat.cast_le.mpr hh
  unfold target
  linarith only [hn,ht]

theorem host_conflict :
    ∃ H : ℕ, 256 ≤ H ∧ ∀ h : ℕ, H ≤ h →
    ∃ A L : ℝ, 0 < A ∧ 1 ≤ L ∧ ∀ T : ℝ, L ≤ T →
    ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj],
    HostCopy G h T g → ¬HasTwoEdgeDisjointCyclesSameVertexSet G → Three G h T g := by
  obtain ⟨H,_,hp⟩ := host_packing.{0}
  obtain ⟨n,hn⟩ := large_target (2^3000)
  refine ⟨max 256 (max H n),le_max_left _ _,?_⟩
  intro h hh
  obtain ⟨hH,hnh⟩ := max_le_iff.mp ((le_max_right _ _).trans hh)
  have hd : 2^3000 ≤ target h := hn h hnh
  obtain ⟨A,L,ha,hl,hm⟩ := hp h hH
  refine ⟨A,L,ha,hl,?_⟩
  intro T ht g hg V _ _ G _ host hnG
  exact packed_conflict ((hm T ht g hg G host).resolve_left hnG) hd

#print axioms Wired.hamilton
#print axioms packed_conflict
#print axioms host_conflict
end
end Erdos585.Dense
