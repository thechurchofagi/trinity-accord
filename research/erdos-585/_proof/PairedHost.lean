/- Apache-2.0. Derive an actual disjoint base matching and a weighted
   spanning second class from two children of the split. -/
import HamStart
namespace Erdos585.Switching
open Energy Posa SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}

variable {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V} {F U : Finset (Sym2 V)}

def PairedHost (H : SimpleGraph V) (d C T : ℝ) : Prop :=
  ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I)
    (l r : I ↪ V) (J : SimpleGraph V) (_ : DecidableRel J.Adj)
    (p : V → Prop) (_ : DecidablePred p) (w : Sym2 V → ℝ),
    J ≤ H ∧ (∀ v, (∃ i, l i = v) ↔ ¬ p v) ∧ (∀ v, (∃ i, r i = v) ↔ p v) ∧
    (∀ i, H.Adj (l i) (r i)) ∧ (∀ i, ¬J.Adj (l i) (r i)) ∧
    (∀ i j, J.Adj i j → (p i ↔ ¬p j)) ∧ Gap J p (C*T^2) ∧
    (∀ f ∈ J.edgeFinset, |w f - 1| ≤ 1/2) ∧
    ∀ v, ∑ v' ∈ J.neighborFinset v, w s(v,v') = d

omit [DecidableEq V] [Fintype V] [DecidableRel H.Adj] in
theorem labels_of_mate [Nonempty V]
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) (m : Mate H) :
    ∃ (I : Type) (_ : Nonempty I) (l r : I ↪ V),
    (∀ v, (∃ i, l i = v) ↔ ¬ p v) ∧ (∀ v, (∃ i, r i = v) ↔ p v) ∧
    ∀ i, H.Adj (l i) (r i) := by
  let I := {v // ¬p v}
  have h (v) := hb v _ (m.edge v)
  have hn : Nonempty I := by
    obtain ⟨v⟩ := ‹Nonempty V›
    by_cases hv : p v
    · exact ⟨m.m v,(h v).mp hv⟩
    exact ⟨v,hv⟩
  let l : I ↪ V := ⟨Subtype.val,Subtype.val_injective⟩
  let r : I ↪ V := ⟨fun i => m.m i.val,fun i j hij =>
    Subtype.ext ((m.inv i.val).symm.trans ((congrArg m.m hij).trans (m.inv j.val)))⟩
  refine ⟨I,hn,l,r,?_,?_,fun i => m.edge _⟩
  · exact fun v => ⟨by rintro ⟨i,rfl⟩; exact i.property,fun hv => ⟨⟨v,hv⟩,rfl⟩⟩
  · intro v
    refine ⟨?_,fun hv => ⟨⟨m.m v,(h v).mp hv⟩,m.inv v⟩⟩
    rintro ⟨i,rfl⟩
    exact Classical.byContradiction (fun hx => i.property ((h i.val).mpr hx))

theorem paired_of_split [Nonempty V] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hd : 2^3000 ≤ d)
    (hr : Ready H x y (side p) F (C*T^2) d (tau d) g)
    (hu : Ready H x y (side p) U (C*T^2) d (tau d) g)
    (hdis : Disjoint F U) : PairedHost H d C T := by
  classical
  let J := Split.sub U
  have hs : Split.sub F ≤ H := Split.sub_le hr.1
  have hle : J ≤ H := Split.sub_le hu.1
  have hj (i j : V) (ha : J.Adj i j) := hb i j (hle ha)
  obtain ⟨m⟩ := ready_mate hr hd (le_refl _)
  obtain ⟨I,_,l,r,hl,hr',hm⟩ := labels_of_mate (p:=p) (fun i j h => hb i j (hs h)) m
  let _ : Fintype I := Fintype.ofInjective l l.injective
  have hd' : 2^400 ≤ d :=
    (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 400 ≤ 3000)).trans hd
  have ht : 0 ≤ tau d := Real.rpow_nonneg (le_trans (by positivity) hd') _
  obtain ⟨_,w,hw,hw'⟩ := weighted_of_ready hb hu ht ((tau_small hd').trans (by norm_num))
  refine ⟨I,inferInstance,inferInstance,inferInstance,l,r,J,inferInstance,p,inferInstance,
    w,hle,hl,hr',fun i => hs (hm i),fun i hi => Finset.disjoint_left.mp hdis (hm i).1 hi.1,
    hj,?_,hw,hw'⟩
  have he : J.edgeFinset = U := by
    ext i
    induction i using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet]
      change (Split.sub U).Adj v u ↔ _
      rw [Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(H.mem_edgeSet.mp (mem_edgeFinset.mp (hu.1 hi))).ne⟩⟩
  apply (gap_links_iff J p hj x y (by rw [he];exact hu.2.1)).mp
  rw [he]
  exact hu.2.2.2.1

#print axioms paired_of_split
end
end Erdos585.Switching
