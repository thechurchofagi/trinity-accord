/- Apache-2.0. Size and overlap of patches supporting short walk kernels. -/
import SmoothWalk

namespace Erdos585.Bands
open Finset SimpleGraph Matrix Energy
variable {V I J B : Type*} [Fintype V] [DecidableEq V]
    {G : SimpleGraph V} [DecidableRel G.Adj]

private lemma ball_cap (N : ℕ) (hd : ∀ v, G.degree v ≤ N) (u : V) (n : ℕ) :
    #(ball G u n) ≤ (N+1)^n := by
  induction n with
  | zero => simp [ball]
  | succ n ih =>
    let T := ball G u n
    have h : ball G u (n+1) ⊆ T ∪ T.biUnion (fun w => G.neighborFinset w) := by
      intro v hv
      rw [ball] at hv
      rcases (mem_filter.mp hv).2 with h | ⟨w,hw,ha⟩
      · exact mem_union.mpr (.inl h)
      · exact mem_union.mpr (.inr (mem_biUnion.mpr
          ⟨w,hw,(G.mem_neighborFinset w v).mpr ha.symm⟩))
    have hb := card_biUnion_le_card_mul T (fun w => G.neighborFinset w) N
      (fun v _ => by rw [card_neighborFinset_eq_degree]; exact hd v)
    apply (card_le_card h).trans
    apply (card_union_le _ _).trans
    apply (Nat.add_le_add_left hb _).trans
    rw [pow_succ, Nat.mul_add, Nat.mul_one, Nat.add_comm #T]
    exact Nat.add_le_add (Nat.mul_le_mul_right _ ih) ih

private lemma shift_ball {u v w : V} (ha : G.Adj u v) {n : ℕ}
    (h : w ∈ ball G v n) : w ∈ ball G u (n+1) := by
  induction n generalizing w with
  | zero =>
    rw [ball,mem_singleton] at h
    subst w
    exact near G (by simp [ball]) ha.symm
  | succ n ih =>
    rw [ball] at h
    rcases (mem_filter.mp h).2 with h | ⟨z,hz,he⟩
    · exact grow G u _ (ih h)
    · exact near G (ih hz) he

private lemma reverse_ball {u v : V} {n : ℕ} (h : v ∈ ball G u n) :
    u ∈ ball G v n := by
  induction n generalizing v with
  | zero =>
    rw [ball,mem_singleton] at h
    simp [ball,h]
  | succ n ih =>
    rw [ball] at h
    rcases (mem_filter.mp h).2 with h | ⟨z,hz,he⟩
    · exact grow G v _ (ih h)
    · exact shift_ball he (ih hz)

private lemma walk_zero {u v : V} {n t : ℕ} (h : v ∉ ball G u n) (ht : t ≤ n) :
    (W G ^ t) v u = 0 := by
  induction n generalizing t v with
  | zero =>
    have hne : v ≠ u := by simpa [ball] using h
    rw [show t = 0 by omega,pow_zero,Matrix.one_apply,ite_eq_right hne]
  | succ n ih =>
    cases t with
    | zero =>
      exact ih (fun hv => h (grow G u n hv)) (Nat.zero_le _)
    | succ t =>
      rw [pow_succ',Matrix.mul_apply]
      apply sum_eq_zero
      intro w _
      by_cases ha : G.Adj v w
      · rw [ih (fun hw => h (near G hw ha)) (Nat.le_of_succ_le_succ ht),mul_zero]
      · simp [W,ha]

variable [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J] [DecidableEq B]
    {x y : I → V} {right : V → Prop} {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

/-- Each tag receives the edges meeting a radius-n ball around one of its
    endpoints. Reversing the distance relation bounds how many tags can
    have patches containing any fixed edge, independently of tag size. -/
theorem Host.patches (H : Host G x y right b k r d D C)
    (tag : I → J) (N ℓ n : ℕ) (hN : D ≤ (N : ℝ))
    (htag : ∀ j, #(univ.filter (fun i => tag i = j)) ≤ ℓ) :
    ∃ S : J → Finset I, (∀ j, #(S j) ≤ 4*ℓ*N*(N+1)^n) ∧
      (∀ z, #(univ.filter (fun j => z ∈ S j)) ≤ 4*N*(N+1)^n) ∧
      (∀ j z, z ∉ S j → ∀ i, tag i = j → ∀ v, v = x z ∨ v = y z →
        ∀ u, u = x i ∨ u = y i → ∀ t ≤ n, (W G ^ t) v u = 0) := by
  classical
  have hd (v : V) : G.degree v ≤ N := by exact_mod_cast (H.upper v).trans hN
  let inc (v : V) := univ.filter fun i => v = x i ∨ v = y i
  have hc (v : V) : #(inc v) ≤ N := by
    apply le_trans _ (hd v)
    rw [← G.card_incidenceFinset_eq_degree v]
    apply card_le_card_of_injOn (fun i => s(x i,y i)) _ H.inj.injOn
    intro i hi
    apply mem_incidenceFinset.mpr
    exact ⟨G.mem_edgeSet.mpr ((H.edges _ _).mpr ⟨i,rfl⟩),Sym2.mem_iff.mpr (mem_filter.mp hi).2⟩
  let R (i : I) := ball G (x i) n ∪ ball G (y i) n
  let P (i : I) := (R i).biUnion inc
  have hp (i : I) : #(P i) ≤ 4*N*(N+1)^n := by
    have hr : #(R i) ≤ 4*(N+1)^n := by
      apply (card_union_le _ _).trans
      have hx := ball_cap N hd (x i) n
      have hy := ball_cap N hd (y i) n
      omega
    apply (card_biUnion_le_card_mul (R i) inc N (fun v _ => hc v)).trans
    exact (Nat.mul_le_mul_right N hr).trans_eq (by ring)
  have hm {i z : I} {v u : V} (hv : v = x z ∨ v = y z)
      (hu : u = x i ∨ u = y i) (h : v ∈ ball G u n) : z ∈ P i := by
    refine mem_biUnion.mpr ⟨v,?_,mem_filter.mpr ⟨mem_univ _,hv⟩⟩
    rcases hu with rfl | rfl
    · exact mem_union.mpr (.inl h)
    · exact mem_union.mpr (.inr h)
  have hrev {i z : I} (h : z ∈ P i) : i ∈ P z := by
    obtain ⟨v,hv,hz⟩ := mem_biUnion.mp h
    rcases mem_union.mp hv with he | he
    · exact hm (.inl rfl) (mem_filter.mp hz).2 (reverse_ball he)
    · exact hm (.inr rfl) (mem_filter.mp hz).2 (reverse_ball he)
  let S (j : J) := (univ.filter (fun i => tag i = j)).biUnion P
  refine ⟨S,?_,?_,?_⟩
  · intro j
    apply (card_biUnion_le_card_mul _ P _ (fun i _ => hp i)).trans
    exact (Nat.mul_le_mul_right _ (htag j)).trans_eq (by ring)
  · intro z
    have hsub : univ.filter (fun j => z ∈ S j) ⊆ (P z).image tag := by
      intro j hj
      obtain ⟨i,hi,hz⟩ := mem_biUnion.mp (mem_filter.mp hj).2
      exact mem_image.mpr ⟨i,hrev hz,(mem_filter.mp hi).2⟩
    exact (card_le_card hsub).trans (card_image_le.trans (hp z))
  · intro j z hz i hi v hv u hu t ht
    exact walk_zero (fun h => hz (mem_biUnion.mpr
      ⟨i,mem_filter.mpr ⟨mem_univ _,hi⟩,hm hv hu h⟩)) ht

#print axioms Host.patches
end Erdos585.Bands
