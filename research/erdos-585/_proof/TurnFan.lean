/- Apache-2.0. Two-edge fan growth with distinct first neighbours. -/
import TurnBranch

namespace Erdos585.Separate
open SimpleGraph Finset Switching
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {C : V → Prop} {D : Finset V} {b t k h : ℕ}

/-- The first edge of a short path rules out the other neighbours of
    its start: a prefix to any such neighbour would be a second path. -/
private lemma avoid_neighbor (hg : Split.NoShort H (4*h+4))
    {z x y w : V} (hx : H.Adj z x) (hy : H.Adj z y) (hne : x ≠ y)
    (p : H.Walk x w) (hp : p.IsPath) (hz : z ∉ p.support) (hl : p.length ≤ 4*h+2) :
    y ∉ p.support := by
  intro hm
  have hp' : ((p.takeUntil y hm).cons hx).IsPath :=
    (hp.takeUntil hm).cons (fun he => hz (p.support_takeUntil_subset_support hm he))
  have heq := arc_unique hg _ hy.toWalk hp' hy.isPath_toWalk (by
    rw [Walk.length_cons,hy.length_toWalk]
    have := p.length_takeUntil_le_length hm
    omega)
  apply hne
  simpa only [Adj.toWalk,Walk.snd_cons] using congrArg Walk.snd heq

theorem fan_step (hg : Split.NoShort H (4*h+4)) (hb : Branch H b C)
    (ht : t+1 ≤ h) (hf : Fan H C D b t k) : Fan H C D b (t+1) k := by
  intro x hx a
  obtain ⟨P,hP,hxP⟩ := hb x hx a
  have hex (v : ↥P) :
      ∃ F : Finset V, b^t ≤ k * #F ∧ ∀ y ∈ F, C y ∧ y ∉ D ∧
        ∃ p : H.Walk x y, p.IsPath ∧ p.length = 2*(t+1) ∧ p.snd = v.val ∧
          (H.Adj x a → a ∉ p.support) := by
    obtain ⟨hxv,hva,z,hvz,hxz,hz⟩ := hxP v v.property
    obtain ⟨F,hF,hpF⟩ := hf z hz v
    refine ⟨F,hF,?_⟩
    intro y hy
    obtain ⟨hcy,hdy,p,hp,hl,hskip⟩ := hpF y hy
    have hv := hskip hvz.symm
    have hn := avoid_neighbor hg hvz hxv.symm hxz.symm p hp hv (by omega)
    let q := p.cons hvz
    have hq : q.IsPath := hp.cons hv
    have hxq : x ∉ q.support := by simp [q,hxv.ne,hn]
    have hlq : q.length = 2*t+1 := by simp only [q,Walk.length_cons,hl]
    refine ⟨hcy,hdy,q.cons hxv,hq.cons hxq,?_,Walk.snd_cons _ _,?_⟩
    · rw [Walk.length_cons,hlq]
      omega
    · intro hxa
      rw [Walk.support_cons,List.mem_cons,not_or]
      exact ⟨hxa.ne.symm,avoid_neighbor hg hxv hxa hva q hq hxq (by omega)⟩
  choose F hF hpaths using hex
  have hd : (↑(univ : Finset ↥P) : Set ↥P).PairwiseDisjoint F := by
    intro i _ j _ hne
    apply Finset.disjoint_left.mpr
    intro y hi hj
    obtain ⟨p,hp,hl,hpi,_⟩ := (hpaths i y hi).2.2
    obtain ⟨q,hq,hm,hqj,_⟩ := (hpaths j y hj).2.2
    have heq := arc_unique hg p q hp hq (by omega)
    exact hne (Subtype.ext (hpi.symm.trans ((congrArg Walk.snd heq).trans hqj)))
  refine ⟨univ.biUnion F,?_,?_⟩
  · rw [card_biUnion hd,mul_sum,pow_succ']
    calc
      b * b^t ≤ #P * b^t := Nat.mul_le_mul_right _ hP
      _ = ∑ _ : ↥P, b^t := by simp
      _ ≤ ∑ i : ↥P, k * #(F i) := sum_le_sum fun i _ => hF i
  · intro y hy
    obtain ⟨i,_,hi⟩ := mem_biUnion.mp hy
    obtain ⟨hcy,hdy,p,hp,hl,_,hskip⟩ := hpaths i y hi
    exact ⟨hcy,hdy,p,hp,hl,hskip⟩

#print axioms fan_step
end Erdos585.Separate
