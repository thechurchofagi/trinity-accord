/- Apache-2.0. Expand every prescribed pair into two sets of leaves,
   then connect using a common meeting point. -/
import GrowTree
import MeetPaths
import GrowPool

namespace Erdos585.Link
open Common Bands Finset Switching Coupling
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T δ θ : ℝ} {u g b k : ℕ}
    {S D J B : Finset V} [Nonempty ↥J] {P : Matrix ↥J ↥J ℝ}

set_option maxRecDepth 5000 in
set_option maxHeartbeats 800000 in
theorem grow_connect (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 0 < C)
    (hg : 2*(100*u)+2 ≤ g) (ht : 2 ≤ T) (hu : u = pairRadius d T)
    (hS : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    (hSB : S ⊆ B) (hBD : Disjoint B D) (hBJ : Disjoint B J) (hDJ : Disjoint D J)
    (hθ : 0 < θ) (hD : ∀ v, θ*d ≤ (#(H.neighborFinset v ∩ D):ℝ))
    (hJ : ∀ v, θ*d ≤ (#(H.neighborFinset v ∩ J):ℝ))
    (hlocal : ∀ v, load (W H v) (D ∪ J) ≤ δ)
    (hb : 1 ≤ b) (hr : (8*(b:ℝ)/θ)^100 < d^3) (hn : T^80 ≤ ((b^u:ℕ):ℝ))
    (h : Spread P k) (he : ∀ i j, 0 < P i j → i = j ∨ H.Adj i.val j.val)
    (hk : ((2*(k+1)+1:ℕ):ℝ) ≤ T^4) (z : I × Bool ↪ ↥S) :
    Connections H (fun i => (z (i,false)).val) (fun i => (z (i,true)).val) B u T δ := by
  have hu' : 0 < u := by
    have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2)
      (by decide : (400:ℕ) ≠ 0)).trans hd
    rw [hu,pairRadius,Nat.ceil_pos]
    exact div_pos (mul_pos (by norm_num) (Real.log_pos (by linarith only [ht])))
      (Real.log_pos (by linarith only [hd₂]))
  obtain ⟨f,hf⟩ := grow_hall a hd ht hu hu' hS D hθ hD hb hr
  obtain ⟨r,hg'⟩ := grow_hall a hd ht hu hu' hS J hθ hJ hb hr
  obtain ⟨X,l,hx,hdis,hl⟩ := grow_tree hu' (hBD.mono_left hSB) f r hf hg'
  let Y := fun i => X (z (i,false)) ∪ X (z (i,true))
  let L := fun (s : Bool) (i : I) (j : Fin (b^u)) =>
    (⟨l (z (i,s),j),(hl _).1⟩ : ↥J)
  have hL (s : Bool) : Function.Injective (fun a : I × Fin (b^u) => L s a.1 a.2) := by
    intro a b e
    obtain ⟨h₁,h₂⟩ := Prod.mk.inj (l.injective (congrArg Subtype.val e))
    exact Prod.ext (Prod.mk.inj (z.injective h₁)).1 h₂
  have hi : (Fintype.card I:ℝ) ≤ Real.exp T := by
    refine le_trans (Nat.cast_le.mpr (Fintype.card_le_of_injective
      (fun i => (z (i,false)).val) ?_)) a.1
    exact fun _ _ he => (Prod.mk.inj (z.injective (Subtype.ext he))).1
  have hy (i) : Y i ⊆ D := union_subset (hx _).1 (hx _).1
  have hdis' : (Set.univ : Set I).PairwiseDisjoint Y := by
    intro i _ j _ hij
    have h₀ (s t : Bool) : Disjoint (X (z (i,s))) (X (z (j,t))) :=
      hdis (Set.mem_univ _) (Set.mem_univ _) fun e => hij (Prod.mk.inj (z.injective e)).1
    simp only [Y,disjoint_union_left,disjoint_union_right,h₀,and_self]
  have hloc (v) : load (W H v) (univ.biUnion Y ∪ J) ≤ δ := by
    refine le_trans ?_ (hlocal v)
    apply sum_le_sum_of_subset_of_nonneg
      (union_subset_union (biUnion_subset_iff_forall_subset.mpr fun i _ => hy i) Subset.rfl)
    intro i _ _
    simp only [W,Matrix.of_apply]
    split <;> positivity
  have hpos : 0 < b := hb
  let : Nonempty (Fin (b^u)) := ⟨⟨0,by positivity⟩⟩
  refine meet_paths a hd hc hg ht hu hi hS Y ?_ hdis' (fun i => hDJ.mono_left (hy i))
    (fun i => hBD.symm.mono_left (hy i)) hBJ.symm hloc h he hk (by simpa using hn)
    (L false) (L true) (hL false) (hL true) ?_ (fun _ => hSB (Subtype.property _))
    (fun _ => hSB (Subtype.property _)) ?_ ?_
  · exact biUnion_subset_iff_forall_subset.mpr fun i _ => union_subset (hx _).2 (hx _).2
  · intro i hxy
    exact Bool.false_ne_true (Prod.mk.inj (z.injective (Subtype.ext hxy))).2
  · intro i j
    obtain ⟨p,hp⟩ := (hl (z (i,false),j)).2
    exact ⟨p,fun v hv => (hp v hv).imp_right (Or.imp_right (mem_union_left _))⟩
  · intro i j
    obtain ⟨p,hp⟩ := (hl (z (i,true),j)).2
    exact ⟨p,fun v hv => (hp v hv).imp_right (Or.imp_right (mem_union_right _))⟩

#print axioms grow_connect
end
end Erdos585.Link
