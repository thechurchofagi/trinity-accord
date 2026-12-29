/- Apache-2.0. A forced collision inside one old component of a minimum
   cycle cover whenever an alternative would cross its component cut. -/
import Locked
namespace Erdos585.Router
open SimpleGraph Finset Energy Common
variable {V : Type*} [DecidableEq V] [Fintype V] {G : SimpleGraph V}
  [DecidableRel G.Adj] {right : V → Prop} [DecidablePred right]
  {x y : Sym2 V → V} {C d : ℝ} {g : ℕ} {R E F : Ed V}

def Clash (E F : Ed V) : Prop :=
  ∃ q : V → Bool, Flat F q ∧ ∃ i ∈ E \ F, ∃ j ∈ E \ F, i ≠ j ∧
    (Split.sub E).Reachable (firstEnd i) (firstEnd j) ∧
    q (firstEnd i) ≠ q (lastEnd i) ∧ q (firstEnd j) ≠ q (lastEnd j)

omit [Fintype V] [DecidableEq V] in
private lemma travel (hnd : ∀ e ∈ E, ¬e.IsDiag) (u : V) {i j : V}
    (h : s(i,j) ∈ E) :
    (Split.sub E).Reachable u i ↔ (Split.sub E).Reachable u j := by
  have adj : (Split.sub E).Adj i j :=
    ⟨h,fun he => hnd _ h (Sym2.mk_isDiag_iff.mpr he)⟩
  exact ⟨fun a => a.trans adj.reachable,fun a => a.trans adj.reachable.symm⟩

theorem Locked.clash (hl : Locked R E) (hs : R ⊆ G.edgeFinset)
    (hf : F ⊆ R) (hfr : RegularEdges F 2)
    (hcut : ∃ p, Flat E p ∧ ¬Flat F p) : Clash E F := by
  classical
  obtain ⟨q,hq,hne⟩ := hl.2.2.2 F hf hfr hcut
  have hn := no_diag (hl.1.trans hs)
  unfold Flat at hne
  push Not at hne
  obtain ⟨u,v,h,hu⟩ := hne
  let i := s(u,v)
  have hi : i ∈ E \ F := mem_sdiff.mpr ⟨h,fun hv => hu (hq u v hv)⟩
  have hq' : q (firstEnd i) ≠ q (lastEnd i) := by
    rcases Sym2.eq_iff.mp (show s(firstEnd i,lastEnd i) = s(u,v) from ends_eq i)
      with ⟨ha,hb⟩ | ⟨ha,hb⟩ <;> rw [ha,hb]
    · exact hu
    · exact hu.symm
  let a := firstEnd i
  let p := fun w => decide ((Split.sub E).Reachable a w) && q w
  have hp : Flat (E ∩ F) p := by
    intro w z hw
    obtain ⟨hw,hz⟩ := mem_inter.mp hw
    simp only [p,travel hn a hw,hq w z hz]
  let f (e : Sym2 V) := (p (firstEnd e)).toNat + (p (lastEnd e)).toNat
  have even : Even (∑ e ∈ E \ F, f e) := even_diff (F:=F) hl.2.1 hn p hp
  have hw : f i = 1 := by
    have h₁ : (Split.sub E).Reachable a (firstEnd i) := Reachable.refl a
    have h₂ := (travel hn a (i:=firstEnd i) (j:=lastEnd i)
      (by rw [ends_eq]; exact (mem_sdiff.mp hi).1)).mp h₁
    simp only [f,p,h₁,h₂,decide_true,Bool.true_and]
    revert hq'
    cases q (firstEnd i) <;> cases q (lastEnd i) <;> simp
  rw [← add_sum_erase _ _ hi,hw,Nat.even_add] at even
  have ex : ∃ j ∈ (E \ F).erase i, ¬ Even (f j) := by
    by_contra! h'
    exact (by decide : ¬Even (1:ℕ)) (even.mpr (even_sum f h'))
  obtain ⟨j,hj,hodd⟩ := ex
  obtain ⟨hne',hj'⟩ := mem_erase.mp hj
  have he := travel hn a (i:=firstEnd j) (j:=lastEnd j)
    (by rw [ends_eq]; exact (mem_sdiff.mp hj').1)
  refine ⟨q,hq,i,hi,j,hj',hne'.symm,?_,hq',?_⟩
  · change (Split.sub E).Reachable a (firstEnd j)
    by_contra ha
    have hb := mt he.mpr ha
    exact hodd (by simp [f,p,ha,hb])
  · intro hh
    apply hodd
    unfold f p
    simp only [he,hh]
    exact Even.add_self _

/-- Outputs the crossing edge. Every second edge can be prescribed with it.
    All factors using this crossing edge necessarily have a collision. -/
def Conflict (R : Ed V) : Prop :=
  ∃ E, Locked R E ∧ ∃ (p : V → Bool) (u v : V), Flat E p ∧ s(u,v) ∈ R ∧ p u ≠ p v ∧
    (∀ i ∈ R, ∃ F ⊆ R, RegularEdges F 2 ∧ s(u,v) ∈ F ∧ i ∈ F) ∧
    (∀ F ⊆ R, RegularEdges F 2 → s(u,v) ∈ F → Clash E F)

theorem conflict [Nonempty V] (hr : Ready G x y (side right) R C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hn : ¬ (Split.sub R).IsHamiltonian) : Conflict R := by
  obtain ⟨E,hl⟩ := optimal hr hd hn
  obtain ⟨p,hp,hnot⟩ := hl.2.2.1
  unfold Flat at hnot
  push Not at hnot
  obtain ⟨u,v,h,hu⟩ := hnot
  refine ⟨E,hl,p,u,v,hp,h,hu,?_,?_⟩
  · intro i hi
    obtain ⟨F,hf,hsub,hreg⟩ := extend_two hr hd {s(u,v),i}
      (insert_subset h (singleton_subset_iff.mpr hi)) (card_le_two)
    exact ⟨F,hf,hreg,hsub (mem_insert_self ..),hsub (mem_insert_of_mem (mem_singleton_self _))⟩
  · exact fun F hf hreg he => hl.clash hr.1 hf hreg ⟨p,hp,fun hh => hu (hh _ _ he)⟩

#print axioms Locked.clash
#print axioms conflict
end Erdos585.Router
