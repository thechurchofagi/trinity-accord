/- Apache-2.0. Many missing closing edges on one and the same vertex set. -/
import Fans
namespace Erdos585.Posa
open Finset SimpleGraph Common Energy Router
variable {V : Type*} {G : SimpleGraph V} {u v : V} {p : G.Walk u v}

lemma Longest.reverse (h : Longest p) : Longest p.reverse :=
  ⟨h.1.reverse,fun i j q hq => by rw [Walk.length_reverse]; exact h.2 i j q hq⟩

lemma Longest.turn (h : Longest p) {z : V} {q : G.Walk u z} (ht : Turn p q) :
    Longest q :=
  ⟨ht.path,fun i j r hr => by rw [ht.len]; exact h.2 i j r hr⟩

variable [DecidableEq V]

omit [DecidableEq V] in
private lemma closed_mem {x : V} (c : G.Walk x x) (hc : c.IsCycle)
    (h : Longest p) (hl : c.length = p.length+1) {a b : V}
    (ha : a ∈ c.support) (hab : G.Adj a b) : b ∈ c.support := by
  classical
  have hr : (c.rotate a ha).IsCycle := hc.rotate ha
  by_contra hn
  have hh : b ∉ (c.rotate a ha).tail.support := by
    rw [Walk.support_tail_of_not_nil _ hr.not_nil]
    intro he
    exact hn ((c.mem_support_rotate_iff a ha).mp (List.mem_of_mem_tail he))
  have hh' := h.2 _ _ _ (hr.isPath_tail.concat hh hab)
  rw [Walk.length_concat,Walk.length_tail,Walk.length_rotate,hl] at hh'
  omega

variable [Fintype V]
theorem Longest.close (hp : Longest p) (hc : G.Connected) (hl : 2 ≤ p.length)
    (ha : G.Adj u v) : G.IsHamiltonian := by
  let c := p.cons ha.symm
  have hlen : c.length = p.length + 1 := Walk.length_cons _ _
  have hcy : c.IsCycle := by
    apply Walk.isCycle_iff_isPath_tail_and_le_length.mpr
    refine ⟨?_,by omega⟩
    simpa [c,Walk.tail_cons] using hp.1
  apply Walk.IsHamiltonianCycle.isHamiltonian (p:=c)
  refine Walk.isHamiltonianCycle_iff_isCycle_and_forall_mem_support.mpr ⟨hcy,fun a => ?_⟩
  suffices he : ∀ i j, G.Reachable i j → i ∈ c.support → j ∈ c.support from
    he v a (hc v a) c.start_mem_support
  rintro i j ⟨r⟩
  induction r with
  | nil => exact id
  | cons hadj _ ih => exact fun hi => ih (closed_mem c hcy hp hlen hi hadj)


def Holes (H : SimpleGraph V) (g : ℕ) : Prop :=
  ∃ S : Finset V, ∀ k : ℕ, 2*k+2 ≤ g →
    ∃ A ⊆ S, 2^k ≤ 3*A.card ∧ ∀ x ∈ A, ∃ B ⊆ S, 2^k ≤ 3*B.card ∧
      ∀ y ∈ B, x ≠ y ∧ ¬ H.Adj x y ∧
        ∃ r : H.Walk x y, Longest r ∧ r.support.toFinset = S

variable [DecidableRel G.Adj] {x y : Sym2 V → V} {right : V → Prop}
  [DecidablePred right] {F : Ed V} {C d : ℝ} {g : ℕ}

theorem holes [Nonempty V] (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    {H : SimpleGraph V} (hs : Split.sub F ≤ H) (hn : ¬H.IsHamiltonian) : Holes H g := by
  classical
  have hc : H.Connected :=
    (connected_of_cuts fun _ h => no_flat hr hd h).mono hs
  obtain ⟨a,b,q,hq,hm⟩ := Walk.exists_isPath_forall_isPath_length_le_length H
  have hl : Longest q := ⟨hq,hm⟩
  have hlen : 2 ≤ q.length := by
    obtain ⟨U,hu,hreg⟩ := regular_factor hr hd 3
      ((show (2:ℝ)*(↑(3:ℕ):ℝ) ≤ 2^3 by norm_num).trans
        ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 3 ≤ 3000)).trans hd))
    have hU : Split.sub U ≤ Split.sub F := fun _ _ h => ⟨hu h.1,h.2⟩
    have hdeg : (Split.sub U).degree b = 3 := hreg b
    have hsub : (Split.sub U).neighborFinset b ⊆ q.support.toFinset := by
      intro i hi
      rw [List.mem_toFinset]
      by_contra h
      have hh := hm _ _ _ (hq.concat h (hs (hU ((mem_neighborFinset ..).mp hi))))
      rw [Walk.length_concat] at hh
      omega
    have hh := card_le_card hsub
    rw [card_neighborFinset_eq_degree,hdeg,List.toFinset_card_of_nodup hq.support_nodup,
      Walk.length_support] at hh
    omega
  refine ⟨q.support.toFinset,fun k hk => ⟨ends q,?_,ready_many hr hd hb hk hs hl,?_⟩⟩
  · intro i hi
    obtain ⟨r,hr'⟩ := mem_ends.mp hi
    exact List.mem_toFinset.mpr ((hr'.same i).mp r.end_mem_support)
  intro i hi
  obtain ⟨r,hr'⟩ := mem_ends.mp hi
  have ht := (hl.turn hr').reverse
  have same (j : V) : j ∈ r.reverse.support ↔ j ∈ q.support := by
    rw [Walk.support_reverse,List.mem_reverse,hr'.same]
  refine ⟨ends r.reverse,?_,ready_many hr hd hb hk hs ht,?_⟩
  · intro j hj
    obtain ⟨s,hs'⟩ := mem_ends.mp hj
    exact List.mem_toFinset.mpr ((same j).mp ((hs'.same j).mp s.end_mem_support))
  intro j hj
  obtain ⟨s,hs'⟩ := mem_ends.mp hj
  have hu := ht.turn hs'
  have hz : 2 ≤ s.length := by rw [hs'.len,Walk.length_reverse,hr'.len]; exact hlen
  refine ⟨?_,fun ha => hn (hu.close hc hz ha),s,hu,?_⟩
  · rintro rfl
    have hh := Walk.isPath_iff_nil.mp hu.1
    rw [Walk.length_eq_zero_iff.mpr hh] at hz
    omega
  · ext z
    simp only [List.mem_toFinset,hs'.same,same]

#print axioms Longest.close
#print axioms holes
end Erdos585.Posa
