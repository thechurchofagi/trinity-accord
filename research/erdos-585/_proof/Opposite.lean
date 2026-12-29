/- Apache-2.0. Opposite-side boosters, allowing both parities of longest paths. -/
import ManyFree
namespace Erdos585.Posa
open Finset SimpleGraph Common Energy Router
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
variable [DecidableRel G.Adj] {x y : Sym2 V → V} {right : V → Prop}
  [DecidablePred right] {F : Ed V} {C d : ℝ} {g : ℕ}

theorem boosters [Nonempty V] (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    {H : SimpleGraph V} (hs : Split.sub F ≤ H) (hle : H ≤ G) (hn : ¬H.IsHamiltonian) :
    Opposite H (side right) g := by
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
  have hpm (i : V) : side right i = 1 ∨ side right i = -1 := by
    unfold side
    split <;> simp
  have hsign (i j : V) (ha : H.Adj i j) : side right i = -side right j := by
    have h := hb i j (hle ha)
    by_cases he : right j <;> simp [side,h,he]
  have hz : (∑ i, side right i) = 0 := by
    have h0 := hr.2.2.2.2.1 univ Subset.rfl
    have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
    simp [flow,cut,bit] at h0
    exact abs_nonpos_iff.mp (nonpos_of_mul_nonpos_right h0 (abs_pos.mpr hd'.ne'))
  intro k hk
  refine ⟨ends q,ready_many hr hd hb hk hs hl,?_⟩
  intro i hi
  obtain ⟨r,hr'⟩ := mem_ends.mp hi
  have ht := (hl.turn hr').reverse
  by_cases hxy : side right i = side right a
  · refine ⟨free r.reverse (side right),ready_free hr hd hb hk hs ht _ hsign hpm hz hxy,?_⟩
    intro j hj
    obtain ⟨hj',u,v,f,t,hmove⟩ := mem_free.mp hj
    exact ⟨hj',hmove.duo.boost ht⟩
  · have hb' := ready_many hr hd hb hk hs ht
    refine ⟨ends r.reverse,by omega,?_⟩
    intro j hj
    obtain ⟨s,hs'⟩ := mem_ends.mp hj
    have hu := ht.turn hs'
    have hl' : 2 ≤ s.length := by rw [hs'.len,Walk.length_reverse,hr'.len]; exact hlen
    refine ⟨?_,close_boost hu hc hn hl'⟩
    have he : s.support.toFinset = r.reverse.support.toFinset := by
      ext z
      simp only [List.mem_toFinset,hs'.same]
    have hh := path_sum hu.1 hsign
    rw [he] at hh
    have hia : side right a = -side right i := by
      rcases hpm i with h|h <;> rcases hpm a with h'|h' <;> simp_all only [neg_neg,not_true_eq_false]
    linarith only [hh,hia,path_sum ht.1 hsign]

#print axioms boosters
end Erdos585.Posa
