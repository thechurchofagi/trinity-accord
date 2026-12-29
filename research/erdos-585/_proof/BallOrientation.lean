/- Apache-2.0. Local orientations from the short-cycle block condition. -/
import WalkDecay

namespace Erdos585.Bands
open Energy SimpleGraph Finset
variable {V B : Type*} [DecidableEq V] (G : SimpleGraph V)

/-- A neighbor occurring on a shortest walk must be the first step.
Otherwise the edge to that neighbor shortens the walk. -/
private lemma first_neighbor {x o v : V} (p : G.Walk x o)
    (hmin : ∀ q : G.Walk x o, p.length ≤ q.length)
    (hadj : G.Adj x v) (hv : v ∈ p.support) : v = p.snd := by
  cases p with
  | nil => exact (hadj.ne' (Walk.mem_support_nil_iff.mp hv)).elim
  | cons e q =>
    rw [Walk.snd_cons]
    rw [Walk.support_cons, List.mem_cons] at hv
    have hq := hv.resolve_left hadj.ne'
    by_contra h
    have hl := Walk.length_dropUntil_lt_length hq h
    have hs := hmin (Walk.cons hadj (q.dropUntil v hq))
    rw [Walk.length_cons, Walk.length_cons] at hs
    omega

variable [Fintype V] [DecidableRel G.Adj]

private lemma ball_walk (o : V) {x : V} {k : ℕ} (hx : x ∈ ball G o k) :
    ∃ p : G.Walk x o, p.length ≤ k := by
  induction k generalizing x with
  | zero =>
    rw [ball, mem_singleton] at hx
    subst x
    exact ⟨Walk.nil, le_rfl⟩
  | succ k ih =>
    rw [ball] at hx
    rcases (mem_filter.mp hx).2 with h | ⟨u, hu, he⟩
    · obtain ⟨p, hp⟩ := ih h
      exact ⟨p, Nat.le_succ_of_le hp⟩
    · obtain ⟨p, hp⟩ := ih hu
      exact ⟨Walk.cons he p, Nat.succ_le_succ hp⟩

private lemma shortest_in_ball (o : V) {x : V} {k : ℕ} (hx : x ∈ ball G o k) :
    ∃ p : G.Walk x o, p.length ≤ k ∧ ∀ q : G.Walk x o, p.length ≤ q.length := by
  classical
  obtain ⟨p, hp⟩ := ball_walk G o hx
  have h : ∃ n : ℕ, ∃ q : G.Walk x o, q.length = n := ⟨p.length, p, rfl⟩
  obtain ⟨q, hq⟩ := Nat.find_spec h
  have hm (s : G.Walk x o) : q.length ≤ s.length :=
    hq.le.trans (Nat.find_min' h ⟨s, rfl⟩)
  exact ⟨q, (hm p).trans hp, hm⟩

/-- For a right vertex, orient toward those neighbors which can reach the
center in at most k steps without returning through that vertex. They have
one common label. Every other edge points toward the right vertex, and
each left vertex in the ball has at most one such edge. -/
theorem ball_orientation [DecidableEq B] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (k : ℕ) (r : ℝ)
    (hb : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (hr : 1 ≤ r)
    (hsize : ∀ v, right v → ∀ c,
      (↑((G.neighborFinset v).filter (fun u => b v u = c)).card : ℝ) ≤ r)
    (hshort : ∀ v, right v → ∀ x y, G.Adj v x → G.Adj v y → ∀ p : G.Walk x y,
      v ∉ p.support → p.length ≤ 2*k → b v x = b v y) :
    OrientedBalls G k r := by
  classical
  intro o
  let good (v x : V) := ∃ p : G.Walk x o, v ∉ p.support ∧ p.length ≤ k
  let R (v : V) := (G.neighborFinset v).filter (good v)
  let L (x : V) := (G.neighborFinset x).filter fun v => x ∈ ball G o k ∧ ¬ good v x
  let out (v : V) := if right v then R v else L v
  have boundR (v : V) (hv : right v) : (↑(R v).card : ℝ) ≤ r := by
    rcases (R v).eq_empty_or_nonempty with h | ⟨y, hy⟩
    · rw [h, card_empty, Nat.cast_zero]
      exact zero_le_one.trans hr
    obtain ⟨hy', q, hq, hqy⟩ := mem_filter.mp hy
    apply le_trans _ (hsize v hv (b v y))
    apply Nat.cast_le.mpr
    apply card_le_card
    intro x hx
    obtain ⟨hx', p, hp, hpx⟩ := mem_filter.mp hx
    refine mem_filter.mpr ⟨hx', hshort v hv x y ((G.mem_neighborFinset v x).mp hx')
      ((G.mem_neighborFinset v y).mp hy') (p.append q.reverse) ?_ ?_⟩
    · simp [Walk.mem_support_append_iff, Walk.support_reverse, hp, hq]
    · rw [Walk.length_append, Walk.length_reverse]
      omega
  have boundL (x : V) : #(L x) ≤ 1 := by
    apply card_le_one_iff.mpr
    intro v u hv hu
    obtain ⟨_, hx, _⟩ := mem_filter.mp hv
    obtain ⟨p, hp, hm⟩ := shortest_in_ball G o hx
    have hfirst (z : V) (hz : z ∈ L x) : z = p.snd := by
      obtain ⟨ha, _, hn⟩ := mem_filter.mp hz
      apply first_neighbor G p hm ((G.mem_neighborFinset x z).mp ha)
      by_contra h
      exact hn ⟨p, h, hp⟩
    exact (hfirst v hv).trans (hfirst u hu).symm
  refine ⟨out, ?_, ?_, ?_⟩
  · intro v
    unfold out
    split
    · exact boundR v ‹right v›
    · exact le_trans (by exact_mod_cast boundL v) hr
  · intro v u hu
    apply (G.mem_neighborFinset v u).mp
    unfold out at hu
    split at hu <;> exact (mem_filter.mp hu).1
  · have cover (v x : V) (hv : right v) (hx : x ∈ ball G o k) (he : G.Adj v x) :
        x ∈ out v ∨ v ∈ out x := by
      have hl := (hb v x he).mp hv
      simp only [out, ite_eq_left hv, ite_eq_right hl]
      by_cases h : good v x
      · exact .inl (mem_filter.mpr ⟨(G.mem_neighborFinset v x).mpr he, h⟩)
      · exact .inr (mem_filter.mpr ⟨(G.mem_neighborFinset x v).mpr he.symm, hx, h⟩)
    intro v hv u hu he
    by_cases h : right v
    · exact cover v u h hu he
    · exact (cover u v ((hb u v he.symm).mpr h) hv he.symm).symm

#print axioms ball_orientation

end Erdos585.Bands
