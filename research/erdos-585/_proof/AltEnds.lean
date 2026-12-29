/- Apache-2.0. Opposite-side Pósa endpoint pairs, for every prescribed perfect matching. -/
import AltPairs

namespace Erdos585.Posa
open Finset SimpleGraph Common Energy Router Bands
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {k g : ℕ}

omit [DecidableRel G.Adj] in
theorem MaxPairs.neighbors {M : Mate G} {a b x y : V} {p : G.Walk a b} (hp : MaxPairs M p)
    (hx : x ∈ ends p) (ha : G.Adj x y) : y ∈ zone p := by
  obtain ⟨q,hq⟩ := mem_ends.mp hx
  have hy := (hp.turn hq).neighbor_mem ha
  obtain ⟨z,r,hr,he⟩ := hq.rotate ha.symm hy
  exact (hq.cover he).elim (old_zone (mem_ends.mpr ⟨r,hr⟩)) And.left

theorem MaxPairs.many {H : SimpleGraph V} {M : Mate H} {a b : V} {q : H.Walk a b} (hle : G ≤ H) (hp : MaxPairs M q) (hd : ∀ x, 16 ≤ G.degree x)
    (right : V → Prop) [DecidablePred right] (hb : ∀ x y, G.Adj x y → (right x ↔ ¬right y))
    (hg : Split.NoShort G g) (hk : 2*k+2 ≤ g) :
    2^k ≤ 3 * (ends q).card := by
  have ho : OrientedBalls G k 1 := by
    apply ball_orientation G right (fun _ y => y) k 1 hb le_rfl
    · intro x _ c
      have hs : ((G.neighborFinset x).filter (fun y => y = c)) ⊆ {c} :=
        fun _ hi => mem_singleton.mpr (mem_filter.mp hi).2
      exact_mod_cast (card_le_card hs).trans_eq (card_singleton _)
    · apply short_block
      intro x _ q hq hl
      exact ((hg _ q hq).not_ge (hl.trans hk)).elim
  have hi := local_lower (ends q) (zone q) (fun _ he => end_zone he)
    (G:=G) (fun _ he _ ha => hp.neighbors he (hle ha)) hd
  have hu := zone_bound hp.path
  apply le_trans _ hu
  by_contra! h
  have hs := small_sets G (by norm_num : (0:ℝ) < 1) (oriented_sparse G k 1 ho) (zone q) h
  have h₁ : (0:ℝ) < (ends q).card := by
    exact_mod_cast card_pos.mpr (show (ends q).Nonempty from ⟨b,mem_ends.mpr ⟨q,.start hp.path⟩⟩)
  have h₂ : ((zone q).card:ℝ) ≤ 3 * ((ends q).card:ℝ) := by exact_mod_cast hu
  linarith

variable {F : Finset (Sym2 V)} {x y : Sym2 V → V} {C d : ℝ} {right : V → Prop}
    [DecidablePred right]

theorem MaxPairs.ready_many (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    (hk : 2*k+2 ≤ g) {H : SimpleGraph V} (hs : Split.sub F ≤ H) {a b : V} {q : H.Walk a b} {M : Mate H} (hq : MaxPairs M q) :
    2^k ≤ 3 * (ends q).card := by
  classical
  have h16 : (2:ℝ)*(↑(16:ℕ):ℝ) ≤ d := (show (2:ℝ)*(↑(16:ℕ):ℝ) ≤ 2^5 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 5 ≤ 3000)).trans hd)
  obtain ⟨U,hu,hu'⟩ := regular_factor hr hd 16 h16
  have hle : Split.sub U ≤ Split.sub F := by
    intro i j h
    exact ⟨hu h.1,h.2⟩
  apply MaxPairs.many hs hq _ right (fun i j hij => hb i j (Split.sub_le hr.1 hij)) hr.2.2.2.2.2 hk
  intro i
  have hi : (Split.sub U).degree i = 16 := hu' i
  exact hi.ge.trans (degree_le_of_le hle)


omit [DecidableEq V] in
lemma mate_of_one (hr : G.IsRegularOfDegree 1) {H : SimpleGraph V} (hle : G ≤ H) :
    Nonempty (Mate H) := by
  have hi (v : V) : ∃ x, G.neighborFinset v = {x} := card_eq_one.mp
    ((G.card_neighborFinset_eq_degree v).trans (hr v))
  choose m hm using hi
  have he (v : V) : G.Adj v (m v) := by
    rw [← mem_neighborFinset,hm];exact mem_singleton_self _
  refine ⟨⟨m,fun v => ?_,fun v => hle (he v)⟩⟩
  have h := (G.mem_neighborFinset (m v) v).mpr (he v).symm
  rw [hm,mem_singleton] at h
  exact h.symm

theorem ready_mate (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) {H : SimpleGraph V} (hs : Split.sub F ≤ H) :
    Nonempty (Mate H) := by
  classical
  obtain ⟨U,hu,_,R,hr',he,_⟩ := cycle_cover hr hd
  exact mate_of_one (G:=Split.sub R) he (fun _ _ h => hs ⟨hu (hr' h.1),h.2⟩)

/-- Every prescribed matching works. Endpoint sets lie in opposite parts.
    Every endpoint has all its neighbors inside the common support. -/
def Across (H : SimpleGraph V) (right : V → Prop) (g : ℕ) :=
  Nonempty (Mate H) ∧ ∀ M : Mate H, ∃ S : Finset V,
    (∀ i ∈ S, M.m i ∈ S) ∧ ∀ k : ℕ, 2*k+2 ≤ g →
    ∃ A ⊆ S, 2^k ≤ 3*A.card ∧ ∀ x ∈ A, (∀ z, H.Adj x z → z ∈ S) ∧
      ∃ B ⊆ S, 2^k ≤ 3*B.card ∧
      ∀ y ∈ B, (∀ z, H.Adj y z → z ∈ S) ∧ (right x ↔ ¬right y) ∧ ¬ H.Adj x y ∧
        ∃ r : H.Walk x y, MaxPairs M r ∧ r.support.toFinset = S

theorem across [Nonempty V] (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    {H : SimpleGraph V} (hs : Split.sub F ≤ H) (hH : H ≤ G) (hn : ¬H.IsHamiltonian) :
    Across H right g := by
  classical
  have hc : H.Connected :=
    (connected_of_cuts fun _ h => no_flat hr hd h).mono hs
  refine ⟨ready_mate hr hd hs,?_⟩
  intro M
  obtain ⟨a,b,q,hl⟩ := M.exists_max
  have hlen : 2 ≤ q.length := by
    obtain ⟨U,hu,hreg⟩ := regular_factor hr hd 3
      ((show (2:ℝ)*(↑(3:ℕ):ℝ) ≤ 2^3 by norm_num).trans
        ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 3 ≤ 3000)).trans hd))
    have hU : Split.sub U ≤ Split.sub F := fun _ _ h => ⟨hu h.1,h.2⟩
    have hdeg : (Split.sub U).degree b = 3 := hreg b
    have hsub : (Split.sub U).neighborFinset b ⊆ q.support.toFinset := fun _ hi =>
      List.mem_toFinset.mpr (hl.neighbor_mem (hs (hU ((mem_neighborFinset ..).mp hi))))
    have hh := card_le_card hsub
    rw [card_neighborFinset_eq_degree,hdeg,List.toFinset_card_of_nodup hl.path.support_nodup,
      Walk.length_support] at hh
    omega
  refine ⟨q.support.toFinset,fun i hi => List.mem_toFinset.mpr
    (hl.pairs i (List.mem_toFinset.mp hi)),fun k hk =>
    ⟨ends q,?_,MaxPairs.ready_many hr hd hb hk hs hl,?_⟩⟩
  · intro i hi
    obtain ⟨r,hr'⟩ := mem_ends.mp hi
    exact List.mem_toFinset.mpr ((hr'.same i).mp r.end_mem_support)
  intro i hi
  obtain ⟨r,hr'⟩ := mem_ends.mp hi
  have ht := (hl.turn hr').reverse
  have same (j : V) : j ∈ r.reverse.support ↔ j ∈ q.support := by
    rw [Walk.support_reverse,List.mem_reverse,hr'.same]
  refine ⟨fun z hz => List.mem_toFinset.mpr ((hr'.same _).mp ((hl.turn hr').neighbor_mem hz)),
    ends r.reverse,?_,MaxPairs.ready_many hr hd hb hk hs ht,?_⟩
  · intro j hj
    obtain ⟨s,hs'⟩ := mem_ends.mp hj
    exact List.mem_toFinset.mpr ((same j).mp ((hs'.same j).mp s.end_mem_support))
  intro j hj
  obtain ⟨s,hs'⟩ := mem_ends.mp hj
  have hu := ht.turn hs'
  have hz : 2 ≤ s.length := by rw [hs'.len,Walk.length_reverse,hr'.len]; exact hlen
  refine ⟨fun z h => List.mem_toFinset.mpr ((same z).mp
      ((hs'.same z).mp (hu.neighbor_mem h))),
    hu.other_side (fun _ _ h => hb _ _ (hH h)),fun ha => hn (hu.close hc hz ha),s,hu,?_⟩
  ext z
  simp only [List.mem_toFinset,hs'.same,same]

#print axioms MaxPairs.ready_many
#print axioms ready_mate
#print axioms across
end Erdos585.Posa
