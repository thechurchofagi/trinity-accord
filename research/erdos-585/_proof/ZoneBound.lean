/- Apache-2.0. Repair is local and a union bound over its possible
   responsible rows controls the chance of touching a given vertex. -/
import RepairJoint

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]

lemma zone_ball_cap (G : SimpleGraph V) [DecidableRel G.Adj] (N : ℕ) (hd : ∀ v, G.degree v ≤ N) (u : V) (n : ℕ) :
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

lemma zone_ball_reverse {u v : V} {n : ℕ} (h : v ∈ ball G u n) :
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

private lemma responsible (G : SimpleGraph V) [DecidableRel G.Adj] (B : Finset V)
    (k : ℕ) (i : V) (hi : i ∈ zone (fun v => G.neighborFinset v) B k) :
    ∃ v ∈ ball G i (2*k+1), v ∈ B ∧
      ∀ B' : Finset V, v ∈ B' → i ∈ zone (fun v => G.neighborFinset v) B' k := by
  induction k generalizing i with
  | zero =>
    rw [zone] at hi
    obtain ⟨v,hv,hiv⟩ := mem_biUnion.mp hi
    refine ⟨v,near G (by simp [ball]) ((G.mem_neighborFinset _ _).mp hiv), hv, ?_⟩
    intro B' hb
    rw [zone]
    exact mem_biUnion.mpr ⟨v,hb,hiv⟩
  | succ k ih =>
    rw [zone] at hi
    rw [show 2*(k+1)+1 = 2*k+1+1+1 by omega]
    rcases mem_union.mp hi with hm|hm
    · obtain ⟨v,hv,hb,ht⟩ := ih _ hm
      refine ⟨v,grow G i _ (grow G i _ hv),hb,?_⟩
      intro B' h
      rw [zone]
      exact mem_union.mpr (.inl (ht _ h))
    · obtain ⟨u,hu,hiu⟩ := mem_biUnion.mp hm
      obtain ⟨j,hj,hz⟩ := (mem_filter.mp hu).2
      obtain ⟨v,hv,hb,ht⟩ := ih _ hz
      have ha := ((G.mem_neighborFinset _ _).mp hiu).symm
      have h' := (G.mem_neighborFinset _ _).mp hj
      refine ⟨v,shift_ball ha (shift_ball h' hv),hb,?_⟩
      intro B' h
      rw [zone]
      exact mem_union.mpr (.inr (mem_biUnion.mpr
        ⟨u,mem_filter.mpr ⟨mem_univ _,j,hj,ht _ h⟩,hiu⟩))

private lemma zone_sum {W : Type*} [Fintype W] (G : SimpleGraph V) [DecidableRel G.Adj]
    (B : W → Finset V) (k : ℕ) (i : V) :
    (∑ w, bit (zone (fun v => G.neighborFinset v) (B w) k) i) ≤
      ∑ v ∈ ball G i (2*k+1), ∑ w, bit (B w) v := by
  rw [sum_comm]
  apply sum_le_sum
  intro w _
  have hp (v : V) (_ : v ∈ ball G i (2*k+1)) : 0 ≤ bit (B w) v := by
    unfold bit
    split <;> norm_num
  by_cases h : i ∈ zone (fun v => G.neighborFinset v) (B w) k
  · obtain ⟨v,hv,hb,_⟩ := responsible G _ _ _ h
    apply le_trans _ (single_le_sum hp hv)
    simp [bit,h,hb]
  · rw [bit,ite_eq_right h]
    exact sum_nonneg hp

theorem zone_bound (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hu : ∀ v, (G.degree v:ℝ) ≤ D)
    {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hbad : ∀ v, (∑ w, bit (badRows (fun v => G.neighborFinset v) (invRate G D)
      (X w) (D^(-(1:ℝ)/16))) v) ≤
        (Fintype.card ((V × Fin n) → Bool):ℝ) / D^(8*(⌈16/D^(-(1:ℝ)/16)⌉₊+1))) (i : V) :
    (∑ w, bit (repairZone G D (X w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D := by
  let k := ⌈16/D^(-(1:ℝ)/16)⌉₊
  let B := fun w => badRows (fun v => G.neighborFinset v) (invRate G D) (X w) (D^(-(1:ℝ)/16))
  let M : ℝ := Fintype.card ((V × Fin n) → Bool)
  have hM : 0 ≤ M := Nat.cast_nonneg _
  have hD : 2 ≤ D := by
    apply le_trans _ hd
    simpa only [pow_one] using pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 1 ≤ 2000)
  have hD' : 0 < D := lt_of_lt_of_le (by norm_num) hD
  have hh : ∀ v, G.degree v ≤ ⌊D⌋₊ := fun v => Nat.le_floor (hu v)
  have hN : (↑(⌊D⌋₊+1:ℕ):ℝ) ≤ D^2 := by
    push_cast
    nlinarith only [hD,Nat.floor_le hD'.le]
  have hsize : (↑(#(ball G i (2*k+1))):ℝ)*D ≤ D^(8*(k+1)) := by
    have hv : (↑(#(ball G i (2*k+1))):ℝ) ≤ (↑(⌊D⌋₊+1:ℕ):ℝ)^(2*k+1) := by
      exact_mod_cast zone_ball_cap G _ hh i (2*k+1)
    have he := hv.trans (pow_le_pow_left₀ (by positivity) hN _)
    apply (mul_le_mul_of_nonneg_right he hD'.le).trans
    rw [← pow_mul,← pow_succ]
    exact pow_le_pow_right₀ (by linarith only [hD]) (by omega)
  apply (zone_sum G B k i).trans
  apply (sum_le_sum (fun j _ => hbad j)).trans
  rw [sum_const,nsmul_eq_mul]
  change (↑(#(ball G i (2*k+1))):ℝ)*(M / D^(8*(k+1))) ≤ M / D
  rw [← mul_div_assoc,div_le_div_iff₀ (by positivity) hD']
  linarith only [mul_le_mul_of_nonneg_left hsize hM]

theorem zone_local (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ)
    {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j) = w' (v,j)) → bit (X w) v = bit (X w') v)
    (i : V) (w w' : (V × Fin n) → Bool)
    (hw : ∀ u ∈ ball G i (2*⌈16/D^(-(1:ℝ)/16)⌉₊+2), ∀ j, w (u,j)=w' (u,j)) :
    bit (repairZone G D (X w)) i = bit (repairZone G D (X w')) i := by
  let k := ⌈16/D^(-(1:ℝ)/16)⌉₊
  let B := fun u => badRows (fun v => G.neighborFinset v) (invRate G D) (X u) (D^(-(1:ℝ)/16))
  have he (v) (hv : v ∈ ball G i (2*k+1)) : v ∈ B w ↔ v ∈ B w' := by
    have hh : (∑ u ∈ G.neighborFinset v, (bit (X w) u * invRate G D u - 1)) =
        ∑ u ∈ G.neighborFinset v, (bit (X w') u * invRate G D u - 1) := by
      apply sum_congr rfl
      intro u hu
      have hb := near G hv ((G.mem_neighborFinset _ _).mp hu).symm
      rw [hx w w' u (hw u hb)]
    simp only [B,badRows,mem_filter,hh]
  have hs : i ∈ repairZone G D (X w) ↔ i ∈ repairZone G D (X w') := by
    constructor
    · intro hi
      obtain ⟨v,hv,hb,ht⟩ := responsible G (B w) k i hi
      exact ht _ ((he _ hv).mp hb)
    · intro hi
      obtain ⟨v,hv,hb,ht⟩ := responsible G (B w') k i hi
      exact ht _ ((he _ hv).mpr hb)
  simp only [bit,hs]

#print axioms zone_ball_cap
#print axioms zone_ball_reverse
#print axioms zone_bound
#print axioms zone_local
end
end Erdos585.Common
