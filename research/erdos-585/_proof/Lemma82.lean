/- Apache-2.0. Simultaneous alternating connections. -/
import SpanGraph
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]
variable [Fintype I] [DecidableEq I] [Nonempty I]

set_option maxRecDepth 32000 in
set_option maxHeartbeats 1600000 in
theorem lemma82
    (hd : 2^400 ≤ d) (ht : 100 ≤ T) (hu : 0 < u) (hk : T^10000 ≤ d^u)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H (4*(10000000*u)+4))
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hl : ∀ i, ¬p (l i)) (hr : ∀ i, p (r i))
    (hs : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hcov : WalkCover H l r σ Z (d^u) u)
    (hres : Reserve H U p l r σ Z d T)
    (hdis : Disjoint W U) (hw : Level W p)
    (hreach : ∀ v ∈ W, ∃ z ∈ U, H.Adj v z)
    (hturn : Turns H W (d^u)) :
    Forest H (ExpCut.ends l (σ.toEmbedding.trans r) Z) (univ \ (W ∪ U)) := by
  classical
  have hsep (i j) : l i ≠ r j := fun he => hl i (he.symm ▸ hr j)
  obtain ⟨P,α,A,hP,hα,hscale,ha,hstep,hA,hA',hgap⟩ := kernel hres hb hl hr hs
  have hi : (Fintype.card I:ℝ) ≤ Real.exp T :=
    (Nat.cast_le.mpr (Fintype.card_le_of_injective l l.injective)).trans hn
  obtain ⟨k,N,hkN,hmix,hbudget⟩ := law_scale hd hu ht hk hA hA' hi
  have ht' := law_mix hP.nn hP.row hP.col hA hgap hmix (show k ≤ N by omega)
  have hcopy := hcov
  obtain ⟨m,hm,hc,hsz,hball,_⟩ := hcopy
  have hmatch := (run_edges hm hc).1
  obtain ⟨q,hq,hqd,_⟩ := hc
  have hbound : ∀ v, (#(Jumps q v):ℝ) ≤ (d^u)^9 := by
    have hK : 1 ≤ d^u := (one_le_pow₀ (by linarith only [ht] : 1 ≤ T)).trans hk
    refine jumps_size q hqd (one_le_pow₀ hK) ?_
    intro z
    rw [(hq z).2.2.1]
    exact hsz z
  obtain ⟨D,hD,hf,_,hspace,_,J,_,y,x,hxy,hde⟩ :=
    space hd hmax hturn p hb hw (fun i => (mem_Jumps q i i).mpr (.inl rfl)) (jumps_symm q) hbound
  have hx (j) := (hde _).mpr (.inr ⟨j,rfl⟩)
  have hy (j) := (hde _).mpr (.inl ⟨j,rfl⟩)
  have hne (i j) : x i ≠ y j := fun he => (hxy j).1 (he ▸ (hxy i).2)
  obtain ⟨a,b,hxa,hyb⟩ := plug hb hl hr hs hreach hxy (fun i => hD (hx i)) (fun i => hD (hy i))
  obtain ⟨c,hc'⟩ := run_color hsep hm
  have hleft (i) : l i ∈ (q (c i)).support := by
    rw [(hq _).2.1]
    exact ((hc' i _).1).mpr rfl
  have hright (i) : r i ∈ (q (c i)).support := by
    rw [(hq _).2.1]
    exact ((hc' i _).2).mpr rfl
  have hav (i j) (he : 0 < P i j) (z) : s(r i,l j) ∉ (q z).edges :=
    avoid_run hsep (hstep _ _ he).2.1 (hstep _ _ he).2.2 _ (hq z).2.2.2
  have hint (z) : PrismInterval H u (q z).support := by
    rw [(hq z).2.1]
    exact prism_runInterval (hball z)
  obtain ⟨F,frame⟩ := geometry hd hu hmax hsep hmatch hg hP
    (fun i j h => ⟨(hstep i j h).1,(hstep i j h).2.1⟩) ha hα hscale
    (fun z => (hq z).1) hleft hright hav hint hbound hxa hyb hx hy
    x.injective y.injective hne hspace hkN ht'
  have hj : (Fintype.card J:ℝ) ≤ Real.exp T :=
    (Nat.cast_le.mpr (Fintype.card_le_of_injective x x.injective)).trans hn
  obtain ⟨ω,hω,hall⟩ := frame.rainbow ht hj hbudget
  refine swap_routes (ω:=ω) hcov hsep hs hdis hD hf hm (fun i z => (hc' i z).1)
    (fun v => (hde v).trans or_comm) hne ?_ ?_ ?_ ?_ hall
  · intro j
    rw [(hω j).1]
    exact hxa j
  · intro j
    rw [(hω j).2.1]
    exact hyb j
  · exact fun j t => (hstep _ _ ((hω j).2.2 t)).1
  · exact fun j t => (hstep _ _ ((hω j).2.2 t)).2.2

#print axioms lemma82

end
end Erdos585.Weave
