/- Apache-2.0. Separated endpoint regions yield both short-time uniqueness
   and a uniform bound on the mass of states protected by base-path jumps. -/
import Prism
import SpanCore
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
variable {I J C : Type} [Fintype I] [DecidableEq I]
    [Fintype C] [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}

open Separate
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V} [DecidableRel H.Adj]
    {l r' : I ↪ V} {s t : C → V} {u : ℕ} {d α : ℝ}
    {q : ∀ z, H.Walk (s z) (t z)} {x y : J → V} {D : Finset V}

private theorem geo_join {v w z : V} {m n p : ℕ}
    (hvw : w ∈ Energy.ball H v m) (hwz : z ∈ Energy.ball H w n) (h : m+n ≤ p) :
    z ∈ Energy.ball H v p := by
  obtain ⟨r,hr⟩ := arc_ball_walk hvw
  obtain ⟨s,hs⟩ := arc_ball_walk hwz
  exact arc_ball_in (s.append r) (by rw [Walk.length_append]; omega)

private theorem geo_grow {v w : V} {m n : ℕ}
    (hvw : w ∈ Energy.ball H v m) (h : m ≤ n) : w ∈ Energy.ball H v n := by
  obtain ⟨r,hr⟩ := arc_ball_walk hvw
  exact arc_ball_in r (hr.trans h)

private theorem geo_steps (hm : ∀ i, H.Adj (l i) (r' i))
    (hP : Chain P) (hs : ∀ i j, 0 < P i j → H.Adj (r' i) (l j) ∧ i ≠ j)
    (n : ℕ) (i j : I) (hij : 0 < (P^n) i j) : l j ∈ Energy.ball H (l i) (2*n) := by
  induction n generalizing j with
  | zero =>
    by_cases he : i = j
    · subst j
      simp [Energy.ball]
    · simp [he] at hij
  | succ n ih =>
    rw [pow_succ,Matrix.mul_apply] at hij
    obtain ⟨b,_,hb⟩ := (sum_pos_iff_of_nonneg
      (fun b _ => mul_nonneg ((hP.pow n).nn i b) (hP.nn b j))).mp hij
    obtain ⟨hib,hbj⟩ := (mul_pos_iff.mp hb).resolve_right
      (fun h => (hP.nn b j).not_gt h.2)
    rw [Nat.mul_succ]
    exact Energy.near H (Energy.near H (ih b hib) (hm b).symm) (hs b j hbj).1.symm

private theorem geo_scale (hd : 0 < d) (hα : 0 ≤ α) (hscale : α^4*d^3 ≤ 1)
    (n u : ℕ) : α^((4*n)*u) ≤ 1/(d^u)^(3*n) := by
  rw [le_div_iff₀ (by positivity),mul_assoc,pow_mul,← pow_mul d,
    show u*(3*n) = 3*(n*u) by ring,pow_mul d 3,← mul_pow]
  exact pow_le_one₀ (mul_nonneg (pow_nonneg hα _) (by positivity)) hscale

private theorem geo_ball (hd : 4 ≤ d) (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (u : ℕ) (v : V) : (#(Energy.ball H v (32*u)):ℝ) ≤ (d^u)^64 := by
  have hA (i : V) : H.degree i ≤ ⌈2*d⌉₊ :=
    Nat.cast_le (α:=ℝ) |>.mp ((hmax i).trans (Nat.le_ceil _))
  have hd' : 0 < d := by linarith
  have hceil : ((⌈2*d⌉₊+1:ℕ):ℝ) ≤ d^2 := by
    push_cast
    nlinarith only [hd,Nat.ceil_lt_add_one (show 0 ≤ 2*d by positivity)]
  refine (Nat.cast_le.mpr (Common.zone_ball_cap H _ hA v _)).trans ?_
  rw [Nat.cast_pow]
  refine (pow_le_pow_left₀ (by positivity) hceil _).trans_eq ?_
  rw [← pow_mul,← pow_mul,show 2*(32*u) = u*64 by omega]

/-- States reached by one jump starting in the small ball of any endpoint. -/
private def geo_zone (H : SimpleGraph V) [DecidableRel H.Adj] (u : ℕ)
    (Q : V → Finset V) (v : V) :=
  (Energy.ball H v (32*u)).biUnion Q

private def geo_guard (H : SimpleGraph V) [DecidableRel H.Adj] (u : ℕ)
    (Q : V → Finset V) (D : Finset V) (l : I ↪ V) :=
  univ.filter (fun i => l i ∈ D.biUnion (geo_zone H u Q))

variable {Q : V → Finset V}

private theorem geo_zone_size (hd : 4 ≤ d) (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hbound : ∀ v, (#(Q v):ℝ) ≤ (d^u)^9) (v : V) :
    (#(geo_zone H u Q v):ℝ) ≤ (d^u)^73 := by
  have hd' : 0 < d := by linarith
  unfold geo_zone
  refine (Nat.cast_le.mpr card_biUnion_le).trans ?_
  rw [Nat.cast_sum]
  refine (sum_le_sum (fun i _ => hbound i)).trans ?_
  rw [sum_const,nsmul_eq_mul,show 73 = 64+9 by rfl,pow_add]
  exact mul_le_mul_of_nonneg_right (geo_ball hd hmax u v) (by positivity)

private theorem geo_unique (hdis : (↑D : Set V).PairwiseDisjoint (region H u Q))
    {v w z : V} (hv : v ∈ D) (hw : w ∈ D)
    (hz : z ∈ region H u Q v) (hz' : z ∈ region H u Q w) : v = w := by
  by_contra hne
  exact disjoint_left.mp (hdis hv hw hne) hz hz'

private theorem geo_close {v w z : V} (hz : z ∈ geo_zone H u Q v)
    (hw : w ∈ Energy.ball H z (300*u)) : w ∈ region H u Q v := by
  obtain ⟨b,hb,hz⟩ := mem_biUnion.mp hz
  exact mem_biUnion.mpr ⟨b,geo_grow hb (by omega),mem_biUnion.mpr ⟨z,hz,hw⟩⟩

omit [DecidableEq I] in
private theorem geo_shield (hd : 4 ≤ d) (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hbound : ∀ v, (#(Q v):ℝ) ≤ (d^u)^9)
    (hdis : (↑D : Set V).PairwiseDisjoint (region H u Q))
    (i : I) (f : I → ℝ) (hf : ∀ j, 0 ≤ f j)
    (hsmall : ∀ j, f j ≤ 1/(d^u)^75)
    (hnear : ∀ j, 0 < f j → l j ∈ Energy.ball H (l i) (200*u)) :
    ∑ j ∈ geo_guard H u Q D l, f j ≤ 1/(d^u)^2 := by
  have hd' : 0 < d := by linarith
  let A := (geo_guard H u Q D l).filter fun j => 0 < f j
  have hsum : ∑ j ∈ A, f j = ∑ j ∈ geo_guard H u Q D l, f j :=
    sum_filter_of_ne fun j _ hj => lt_of_le_of_ne (hf j) (Ne.symm hj)
  rw [← hsum]
  have help (j : I) (hj : j ∈ A) :
      ∃ v ∈ D, l j ∈ geo_zone H u Q v ∧ l i ∈ region H u Q v := by
    obtain ⟨h₁,h₂⟩ := mem_filter.mp hj
    obtain ⟨v,hv,hj'⟩ := mem_biUnion.mp (mem_filter.mp h₁).2
    exact ⟨v,hv,hj',geo_close hj' (Common.zone_ball_reverse (geo_grow (hnear j h₂)
      (by omega)))⟩
  rcases A.eq_empty_or_nonempty with h|⟨j,hj⟩
  · rw [h,sum_empty]
    positivity
  obtain ⟨v,hv,_,hi⟩ := help j hj
  have hsub : A.map l ⊆ geo_zone H u Q v := by
    intro z hz
    obtain ⟨b,hb,rfl⟩ := mem_map.mp hz
    obtain ⟨w,hw,hbw,hi'⟩ := help b hb
    rwa [geo_unique hdis hv hw hi hi']
  have hcard : (#A:ℝ) ≤ (d^u)^73 := by
    rw [← card_map (f:=l)]
    exact (Nat.cast_le.mpr (card_le_card hsub)).trans (geo_zone_size hd hmax hbound v)
  refine (sum_le_sum (fun j _ => hsmall j)).trans ?_
  rw [sum_const,nsmul_eq_mul]
  refine (mul_le_mul_of_nonneg_right hcard (by positivity : 0 ≤ 1/(d^u)^75)).trans_eq ?_
  rw [show 75 = 73+2 by rfl,pow_add]
  field_simp

omit [DecidableEq C] [DecidableEq I] [Fintype I] in
omit [Fintype V] [DecidableRel H.Adj] in
private theorem geo_jump (hl : ∀ i, l i ∈ (q (c i)).support)
    {i j : I} (he : c i = c j) : l j ∈ Jumps q (l i) :=
  (mem_Jumps q _ _).mpr (.inr ⟨c i,hl i,by rw [he]; exact hl j⟩)

omit [DecidableEq C] [DecidableEq I] [Fintype I] in
private theorem geo_separate (hl : ∀ i, l i ∈ (q (c i)).support)
    (hdis : (↑D : Set V).PairwiseDisjoint (region H u (Jumps q)))
    {v w : V} {i j : I} (hv : v ∈ D) (hw : w ∈ D)
    (hi : l i ∈ Energy.ball H v (300*u)) (hj : l j ∈ Energy.ball H w (300*u))
    (he : c i = c j) : v = w := by
  have hc : l j ∈ Energy.ball H (l j) (300*u) := arc_ball_in .nil (by simp)
  exact geo_unique hdis hv hw
    (mem_biUnion.mpr ⟨l i,hi,mem_biUnion.mpr ⟨l j,geo_jump hl he,hc⟩⟩)
    (mem_biUnion.mpr ⟨l j,hj,mem_biUnion.mpr ⟨l j,geo_jump hl rfl,hc⟩⟩)

omit [DecidableEq C] in
private theorem geo_diffuse (hd : 4 ≤ d) (hu : 0 < u)
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hl : ∀ i, l i ∈ (q (c i)).support)
    (hbound : ∀ v, (#(Jumps q v):ℝ) ≤ (d^u)^9)
    (hdis : (↑D : Set V).PairwiseDisjoint (region H u (Jumps q)))
    (hDx : ∀ j, x j ∈ D) (hxi : Function.Injective x)
    (hx : ∀ j, l (a j) ∈ Energy.ball H (x j) 2)
    (hP : Chain P) (hpow : ∀ n, n ≤ 100*u → ∀ i j, (P^n) i j ≤ α^n)
    (hα : 0 ≤ α) (hscale : α^4*d^3 ≤ 1)
    (hnear : ∀ n i j, 0 < (P^n) i j → l j ∈ Energy.ball H (l i) (2*n)) :
    Diffuse P a (geo_guard H u (Jumps q) D l) (16*u) (100*u) (1/(d^u)^12) (1/(d^u)^2) := by
  have hd' : 0 < d := by linarith
  refine ⟨fun i j => (hpow (16*u) (by omega) i j).trans (geo_scale hd' hα hscale 4 u),
    ?_,?_⟩
  · intro j k i h₁ h₂
    exact hxi (geo_separate hl hdis (hDx j) (hDx k)
      (geo_join (hx j) (hnear _ _ _ h₁) (by omega))
      (geo_join (hx k) (hnear _ _ _ h₂) (by omega)) rfl)
  · intro i
    exact geo_shield hd hmax hbound hdis i _ ((hP.pow _).nn i)
      (fun j => (hpow _ le_rfl i j).trans (geo_scale hd' hα hscale 25 u))
      (fun j hj => geo_grow (hnear _ _ _ hj) (by omega))

theorem geometry (hd : 2^400 ≤ d) (hu : 0 < u)
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hsep : ∀ i j, l i ≠ r' j) (hm : ∀ i, H.Adj (l i) (r' i))
    (hg : Split.NoShort H (4*(10000000*u)+4))
    (hP : Chain P) (hs : ∀ i j, 0 < P i j → H.Adj (r' i) (l j) ∧ i ≠ j)
    (ha : ∀ i j, P i j ≤ α) (hα : 0 ≤ α) (hscale : α^4*d^3 ≤ 1)
    (hp : ∀ z, (q z).IsPath)
    (hl : ∀ i, l i ∈ (q (c i)).support) (hr : ∀ i, r' i ∈ (q (c i)).support)
    (hf : ∀ i j, 0 < P i j → ∀ z, s(r' i,l j) ∉ (q z).edges)
    (hb : ∀ z, PrismInterval H u (q z).support)
    (hbound : ∀ v, (#(Jumps q v):ℝ) ≤ (d^u)^9)
    (hx : ∀ j, H.Adj (x j) (l (a j))) (hy : ∀ j, H.Adj (y j) (r' (b j)))
    (hDx : ∀ j, x j ∈ D) (hDy : ∀ j, y j ∈ D)
    (hxi : Function.Injective x) (hyi : Function.Injective y) (hne : ∀ i j, x i ≠ y j)
    (hdis : (↑D : Set V).PairwiseDisjoint (region H u (Jumps q)))
    (htime : 3*k ≤ N)
    (hmix : ∀ t : ℕ, k ≤ t → ∀ i j v w, 0 < (P^N) v w ∧ (P^t) i j ≤ 16*(P^N) v w) :
    ∃ F : Finset I, Frame P c a b F N k (16*u) (100*u) (1/(d^u)^12) ((d^u)^9) (1/(d^u)^2) := by

  have hd₄ : 4 ≤ d := ((by norm_num : (4:ℝ) ≤ 2^2).trans
    (pow_le_pow_right₀ (by norm_num) (by decide : 2 ≤ 400))).trans hd
  have hd' : 0 < d := by linarith only [hd₄]
  have hk : 1 ≤ d^u := one_le_pow₀ (by linarith only [hd₄])
  have hxp (j) : l (a j) ∈ Energy.ball H (x j) 2 :=
    arc_ball_in (Walk.cons (hx j).symm .nil) (by simp)
  have hyp (j) : l (b j) ∈ Energy.ball H (y j) 2 :=
    arc_ball_in (Walk.cons (hm _) (Walk.cons (hy j).symm .nil)) (by simp)
  have hsteps := geo_steps hm hP hs
  have hpow := prism_bound hsep hm hg hP.nn hs ha
  have hloc (j : J) (t : ℕ) (i : I)
      (hi : 0 < (P^t) (a j) i ∨ 0 < (P^t) i (b j)) :
      ∃ v, (v = x j ∨ v = y j) ∧ v ∈ D ∧ l i ∈ Energy.ball H v (2*t+2) := by
    rcases hi with hi|hi
    · exact ⟨_,.inl rfl,hDx j,geo_join (hxp j) (hsteps _ _ _ hi) (by omega)⟩
    · exact ⟨_,.inr rfl,hDy j,geo_join (hyp j)
        (Common.zone_ball_reverse (hsteps _ _ _ hi)) (by omega)⟩
  refine ⟨geo_guard H u (Jumps q) D l,hP,by positivity,by positivity,?_,?_,htime,
    by omega,hmix,geo_diffuse hd₄ hu hmax hl hbound hdis hDx hxi hxp hP hpow hα hscale hsteps,
    ?_,prism_color hsep hm hg hP.nn hs c q hp hr hf hb,?_,?_,?_⟩
  · rw [← mul_div_assoc,mul_one,div_le_div_iff₀ (by positivity) (by positivity),
      one_mul,← pow_add]
    exact pow_le_pow_right₀ hk (by decide)
  · intro z
    let A := univ.filter fun i => c i = z
    rcases A.eq_empty_or_nonempty with h|⟨i,hi⟩
    · change (#A:ℝ) ≤ _
      rw [h,card_empty,Nat.cast_zero]
      positivity
    have hsub : A.map l ⊆ Jumps q (l i) := by
      intro w hw
      obtain ⟨j,hj,rfl⟩ := mem_map.mp hw
      exact geo_jump hl ((mem_filter.mp hi).2.trans (mem_filter.mp hj).2.symm)
    refine le_trans ?_ (hbound (l i))
    rw [← card_map (f:=l)]
    exact Nat.cast_le.mpr (card_le_card hsub)
  · refine geo_diffuse hd₄ hu hmax hl hbound hdis hDy hyi hyp hP.rev ?_ hα hscale ?_
    · intro n hn i j
      rw [← Matrix.transpose_pow,Matrix.transpose_apply]
      exact hpow n hn j i
    · intro n i j hij
      rw [← Matrix.transpose_pow,Matrix.transpose_apply] at hij
      exact Common.zone_ball_reverse (hsteps _ _ _ hij)
  · intro v w m n hm' hn i j hi hj he
    exact hne v w (geo_separate hl hdis (hDx v) (hDy w)
      (geo_join (hxp v) (hsteps _ _ _ hi) (by omega))
      (geo_join (hyp w) (Common.zone_ball_reverse (hsteps _ _ _ hj)) (by omega)) he)
  · intro v n hn i j hi he
    obtain ⟨w,_,hw,hwi⟩ := hloc v n i hi
    exact mem_filter.mpr ⟨mem_univ _,mem_biUnion.mpr ⟨w,hw,mem_biUnion.mpr
      ⟨l i,geo_grow hwi (by omega),geo_jump hl he⟩⟩⟩
  · intro v w hvw m n hm' hn i j hi hj he
    obtain ⟨z,hz,hzD,hzi⟩ := hloc v m i hi
    obtain ⟨z',hz',hzD',hzj⟩ := hloc w n j hj
    have heq := geo_separate hl hdis hzD hzD'
      (geo_grow hzi (by omega)) (geo_grow hzj (by omega)) he
    rcases hz with rfl|rfl <;> rcases hz' with rfl|rfl
    · exact hvw (hxi heq)
    · exact hne _ _ heq
    · exact hne _ _ heq.symm
    · exact hvw (hyi heq)

#print axioms geometry
end
end Erdos585.Weave
