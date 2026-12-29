/- Apache-2.0. A symmetric row relation enlarged by graph balls.
   Two enlarged regions overlap exactly when their centers conflict. -/
import Lemma81

namespace Erdos585.Separate
open Finset
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d : ℝ} {u : ℕ} {P : V → Finset V}

def region (H : SimpleGraph V) [DecidableRel H.Adj] (u : ℕ) (P : V → Finset V) (x : V) :
    Finset V :=
  (Energy.ball H x (300*u)).biUnion fun y =>
    (P y).biUnion fun z => Energy.ball H z (300*u)

def conflict (H : SimpleGraph V) [DecidableRel H.Adj] (u : ℕ) (P : V → Finset V) (x : V) :=
  (region H u P x).biUnion (region H u P)

omit [Fintype V] in
private lemma reach_union {K : ℝ} (hK : 0 ≤ K) {a b : ℕ}
    {A : Finset V} {B : V → Finset V}
    (ha : (#A:ℝ) ≤ K^a) (hb : ∀ i, (#(B i):ℝ) ≤ K^b) :
    (#(A.biUnion B):ℝ) ≤ K^(a+b) := by
  refine (Nat.cast_le.mpr card_biUnion_le).trans ?_
  rw [Nat.cast_sum]
  refine (sum_le_sum (fun i _ => hb i)).trans ?_
  rw [sum_const,nsmul_eq_mul,pow_add]
  exact mul_le_mul_of_nonneg_right ha (pow_nonneg hK _)

private lemma reach_ball (hd : 64 ≤ d) (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d) (u : ℕ) (v : V) :
    (#(Energy.ball H v (300*u)):ℝ) ≤ (d^u)^400 := by
  have hd' : 0 < d := by linarith only [hd]
  have hA (i : V) : H.degree i ≤ ⌈2*d⌉₊ :=
    Nat.cast_le (α:=ℝ) |>.mp ((hmax i).trans (Nat.le_ceil _))
  have hceil : ((⌈2*d⌉₊+1:ℕ):ℝ) ≤ 3*d := by
    push_cast
    linarith only [hd,Nat.ceil_lt_add_one (show 0 ≤ 2*d by positivity)]
  have hcap : ((⌈2*d⌉₊+1:ℕ):ℝ)^3 ≤ d^4 := by
    refine (pow_le_pow_left₀ (by positivity) hceil 3).trans ?_
    rw [mul_pow,pow_succ' d 3]
    exact mul_le_mul_of_nonneg_right (by norm_num; linarith only [hd]) (by positivity)
  refine (Nat.cast_le.mpr (Common.zone_ball_cap H _ hA v _)).trans ?_
  rw [Nat.cast_pow,show 300*u = 3*(100*u) by omega,pow_mul]
  refine (pow_le_pow_left₀ (by positivity) hcap (100*u)).trans_eq ?_
  rw [← pow_mul,← pow_mul,show 4*(100*u) = u*400 by omega]

theorem region_estimate (hd : 2^400 ≤ d) (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hp : ∀ i, i ∈ P i) (hs : ∀ i j, i ∈ P j ↔ j ∈ P i)
    (hbound : ∀ i, (#(P i):ℝ) ≤ (d^u)^9) :
    (∀ i, i ∈ conflict H u P i) ∧
    (∀ i j, i ∈ conflict H u P j ↔ j ∈ conflict H u P i) ∧
    (∀ i, (#(conflict H u P i):ℝ) ≤ (d^u)^2000) ∧
    (∀ i j, i ∉ conflict H u P j → Disjoint (region H u P i) (region H u P j)) := by
  have h : 64 ≤ d := ((by norm_num : (64:ℝ) ≤ 2^6).trans
    (pow_le_pow_right₀ (by norm_num) (by decide : 6 ≤ 400))).trans hd
  have hK : 1 ≤ d^u := one_le_pow₀ (by linarith only [h])
  have hK' := zero_le_one.trans hK
  have hball := reach_ball h hmax u
  have hreg (i) : (#(region H u P i):ℝ) ≤ (d^u)^809 := by
    rw [show 809 = 400 + (9+400) by rfl]
    exact reach_union hK' (hball i) (fun j => reach_union hK' (hbound j) hball)
  have hf (i j) (hi : i ∈ region H u P j) : j ∈ region H u P i := by
    obtain ⟨y,hy,hz⟩ := mem_biUnion.mp hi
    obtain ⟨z,hzy,hiz⟩ := mem_biUnion.mp hz
    exact mem_biUnion.mpr ⟨z,Common.zone_ball_reverse hiz,mem_biUnion.mpr
      ⟨y,(hs _ _).mp hzy,Common.zone_ball_reverse hy⟩⟩
  have hsym (i j) (hi : i ∈ conflict H u P j) : j ∈ conflict H u P i := by
    obtain ⟨y,hy,hiy⟩ := mem_biUnion.mp hi
    exact mem_biUnion.mpr ⟨y,hf _ _ hiy,hf _ _ hy⟩
  refine ⟨?_,fun i j => ⟨hsym i j,hsym j i⟩,?_,?_⟩
  · intro i
    have hcenter (n : ℕ) : i ∈ Energy.ball H i n := by
      induction n with
      | zero => simp [Energy.ball]
      | succ n ih => exact Energy.grow H i n ih
    have hi : i ∈ region H u P i := mem_biUnion.mpr
      ⟨i,hcenter _,mem_biUnion.mpr ⟨i,hp i,hcenter _⟩⟩
    exact mem_biUnion.mpr ⟨i,hi,hi⟩
  · intro i
    exact (reach_union hK' (hreg i) hreg).trans (pow_le_pow_right₀ hK (by decide))
  · intro i j hij
    exact disjoint_left.mpr fun v hi hj => hij (mem_biUnion.mpr ⟨v,hj,hf _ _ hi⟩)

#print axioms region_estimate
end Erdos585.Separate
