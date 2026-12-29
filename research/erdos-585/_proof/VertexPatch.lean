/- Apache-2.0. Support of vertex tests in the compressed third form. -/
import Patches
import MatTests

namespace Erdos585.Bands
open Rademacher Finset SimpleGraph Matrix Energy
variable {V I J B : Type*} [Fintype V] [DecidableEq V]
    {G : SimpleGraph V} [DecidableRel G.Adj]

private lemma v_ball_cap (N : ℕ) (hd : ∀ v, G.degree v ≤ N) (u : V) (n : ℕ) :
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

private lemma v_shift_ball {u v w : V} (ha : G.Adj u v) {n : ℕ}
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

private lemma v_reverse_ball {u v : V} {n : ℕ} (h : v ∈ ball G u n) :
    u ∈ ball G v n := by
  induction n generalizing v with
  | zero =>
    rw [ball,mem_singleton] at h
    simp [ball,h]
  | succ n ih =>
    rw [ball] at h
    rcases (mem_filter.mp h).2 with h | ⟨z,hz,he⟩
    · exact grow G v _ (ih h)
    · exact v_shift_ball he (ih hz)

private lemma v_walk_zero {u v : V} {n t : ℕ} (h : v ∉ ball G u n) (ht : t ≤ n) :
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

/-- A tag covers at most two balls. In the reverse direction we only need
    to count the tags of vertices near one endpoint of the edge. -/
theorem Host.vpatch (H : Host G x y right b k r d D C)
    (tag : V → J) (N n : ℕ) (hN : D ≤ (N : ℝ))
    (htag : ∀ j, #(univ.filter (fun v => tag v = j)) ≤ 2) :
    ∃ S : J → Finset I, (∀ j, #(S j) ≤ 4*2*N*(N+1)^n) ∧
      (∀ z, #(univ.filter (fun j => z ∈ S j)) ≤ 4*N*(N+1)^n) ∧
      (∀ j z, z ∉ S j → ∀ u, tag u = j → ∀ v, v = x z ∨ v = y z →
        ∀ t ≤ n, (W G ^ t) v u = 0) := by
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
  let P (u : V) := (ball G u n).biUnion inc
  have hp (u : V) : #(P u) ≤ 4*N*(N+1)^n := by
    apply (card_biUnion_le_card_mul _ inc N (fun v _ => hc v)).trans
    calc
      _ ≤ (N+1)^n * N := Nat.mul_le_mul_right _ (v_ball_cap N hd u n)
      _ = N * (N+1)^n := Nat.mul_comm _ _
      _ ≤ _ := Nat.mul_le_mul_right _ (by omega)
  let S (j : J) := (univ.filter (fun u => tag u = j)).biUnion P
  refine ⟨S,?_,?_,?_⟩
  · intro j
    apply (card_biUnion_le_card_mul _ P _ (fun u _ => hp u)).trans
    exact (Nat.mul_le_mul_right _ (htag j)).trans_eq (by ring)
  · intro z
    let R := ball G (x z) n ∪ ball G (y z) n
    have hsub : univ.filter (fun j => z ∈ S j) ⊆ R.image tag := by
      intro j hj
      obtain ⟨u,hu,hz⟩ := mem_biUnion.mp (mem_filter.mp hj).2
      obtain ⟨v,hv,he⟩ := mem_biUnion.mp hz
      refine mem_image.mpr ⟨u,?_,(mem_filter.mp hu).2⟩
      rcases (mem_filter.mp he).2 with rfl | rfl
      · exact mem_union.mpr (.inl (v_reverse_ball hv))
      · exact mem_union.mpr (.inr (v_reverse_ball hv))
    apply (card_le_card hsub).trans
    apply card_image_le.trans
    apply (card_union_le _ _).trans
    have hpos := (H.positive (x z)).trans_le (hd _)
    apply (Nat.add_le_add (v_ball_cap N hd (x z) n) (v_ball_cap N hd (y z) n)).trans
    rw [← two_mul]
    exact Nat.mul_le_mul_right _ (by omega)
  · intro j z hz u hu v hv t ht
    apply v_walk_zero _ ht
    intro h
    exact hz (mem_biUnion.mpr ⟨u,mem_filter.mpr ⟨mem_univ _,hu⟩,
      mem_biUnion.mpr ⟨v,h,mem_filter.mpr ⟨mem_univ _,hv⟩⟩⟩)

theorem Host.vlocal (H : Host G x y right b k r d D C)
    (tag : V → J) (N n : ℕ) (hN : D ≤ (N : ℝ))
    (htag : ∀ j, #(univ.filter (fun v => tag v = j)) ≤ 2)
    (U : V → J → ℝ)
    (hU : ∀ v j, (∀ u, tag u = j → ∀ t ≤ n, (W G ^ t) v u = 0) → U v j = 0)
    (hb : ∀ w v, |run U w v| ≤ n)
    (P : Matrix I I ℝ) (hP : ∀ i, ∑ z, (P i z)^2 ≤ loss k r d D C)
    (hc : ∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) :
    LocalControl (press P (thirdForm x y U)) I
      ((↑(4*2*N*(N+1)^n : ℕ) : ℝ) * (↑(4*N*(N+1)^n : ℕ) : ℝ) *
        ((2+(n:ℝ)^2)^2 * loss k r d D C)) := by
  obtain ⟨S,hs,ht,hz⟩ := H.vpatch tag N n hN htag
  refine press_local P _ _ _ H.nonneg hP hc S _ _ hs ht ?_ ?_
  · intro w j i z hout
    exact third_zero x y U w j i z
      (hU _ j (fun u hu => hz j z hout u hu _ (.inl rfl)))
      (hU _ j (fun u hu => hz j z hout u hu _ (.inr rfl)))
  · intro w j z
    exact (third_columns x y U n hb w j z).trans (le_add_of_nonneg_left (by norm_num))

#print axioms Host.vpatch
#print axioms Host.vlocal
end Erdos585.Bands
