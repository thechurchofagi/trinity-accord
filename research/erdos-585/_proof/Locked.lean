/- Apache-2.0. Optimal cycle covers and their cut obstruction. -/
import Forced
import Router
namespace Erdos585.Router
open SimpleGraph Finset Energy Common
variable {V : Type*} [DecidableEq V] [Fintype V] {G : SimpleGraph V}
  [DecidableRel G.Adj] {right : V → Prop} [DecidablePred right]
  {x y : Sym2 V → V} {C d : ℝ} {g : ℕ} {R E F : Ed V}

/-- Every prescribed pair of edges of a final class extends to a cover. -/
theorem extend_two (hr : Ready G x y (side right) R C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (P : Ed V) (hp : P ⊆ R) (hc : P.card ≤ 2) :
    ∃ E ⊆ R, P ⊆ E ∧ RegularEdges E 2 := by
  classical
  have h₁ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have h₂ : (4:ℝ)*(↑(2:ℕ):ℝ) ≤ d := (show (4:ℝ)*(↑(2:ℕ):ℝ) ≤ 2^3 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 3 ≤ 3000)).trans hd)
  have h₃ : tau d * (2*(↑(2:ℕ):ℝ)+1) < 1 := by
    have ht := tau_small ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2)
      (by decide : 400 ≤ 3000)).trans hd)
    push_cast
    linarith
  obtain ⟨U,hu,hp',hdeg⟩ := prescribed_factor hr.2.2.1 hr.2.2.2.2.1 h₁
    (by unfold tau; positivity) 2 h₂ h₃ hp hc
  exact ⟨U,hu,hp',factor_degree G x y (hu.trans hr.1)
    (fun i hi => hr.2.1 i (hu hi)) hdeg⟩

/-- The host class itself has no invisible vertex cut. -/
theorem no_flat (hr : Ready G x y (side right) R C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) {p : V → Bool} (hp : Flat R p) (u v : V) : p u = p v := by
  classical
  let f : V → ℝ := fun a => (p a).toNat
  have hz : en R x y f = 0 := by
    apply sum_eq_zero
    intro i hi
    have ht := hp (x i) (y i) (by rw [hr.2.1 i hi]; exact hi)
    simp [f,ht]
  obtain ⟨t,ht⟩ := hr.2.2.2.1 f
  rw [hz,mul_zero] at ht
  obtain ⟨K,hk,_,hdeg⟩ := extend_two hr hd ∅ (empty_subset _) (by simp)
  have hf (a : V) : f a = t := by
    have hdk : (Split.sub K).degree a = 2 := hdeg a
    rw [← card_neighborFinset_eq_degree] at hdk
    obtain ⟨b,hb⟩ := card_pos.mp (hdk.symm ▸ (by decide : 0 < 2) :
      0 < #((Split.sub K).neighborFinset a))
    have he : s(a,b) ∈ R := hk ((mem_neighborFinset _ _ _).mp hb).1
    have hv : (f (x s(a,b))-t)^2 + (f (y s(a,b))-t)^2 ≤ 0 :=
      (single_le_sum (f:=fun i => (f (x i)-t)^2 + (f (y i)-t)^2)
        (fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)) he).trans ht
    have hsum : (f a-t)^2 + (f b-t)^2 ≤ 0 := by
      rcases Sym2.eq_iff.mp (hr.2.1 _ he) with ⟨h₁,h₂⟩ | ⟨h₁,h₂⟩ <;>
        rw [h₁,h₂] at hv <;> linarith only [hv]
    exact sub_eq_zero.mp (sq_eq_zero_iff.mp
      (le_antisymm (by linarith only [hsum,sq_nonneg (f b-t)]) (sq_nonneg _)))
  have hh := (hf u).trans (hf v).symm
  unfold f at hh
  cases hu : p u <;> cases hv : p v <;> simp_all only [Bool.toNat_true,Bool.toNat_false,
    Nat.cast_zero,Nat.cast_one,zero_ne_one,one_ne_zero]

/-- If a different factor crosses an old component cut, then it must
    introduce a new component cut of its own. -/
def Locked (R E : Ed V) : Prop :=
  E ⊆ R ∧ RegularEdges E 2 ∧
  (∃ p : V → Bool, Flat E p ∧ ¬ Flat R p) ∧
  ∀ F ⊆ R, RegularEdges F 2 → (∃ p : V → Bool, Flat E p ∧ ¬ Flat F p) →
    ∃ q : V → Bool, Flat F q ∧ ¬ Flat E q

theorem optimal [Nonempty V] (hr : Ready G x y (side right) R C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hn : ¬ (Split.sub R).IsHamiltonian) : ∃ E, Locked R E := by
  classical
  let K := R.powerset.filter fun E => RegularEdges E 2
  let U (E : Ed V) := univ.filter fun p : V → Bool => Flat E p
  obtain ⟨E₀,h₀,_,hreg⟩ := extend_two hr hd ∅ (empty_subset _) (by simp)
  obtain ⟨E,hE,hmin⟩ := exists_min_image K (fun E => #(U E))
    ⟨E₀,mem_filter.mpr ⟨mem_powerset.mpr h₀,hreg⟩⟩
  obtain ⟨he,her⟩ := mem_filter.mp hE
  have hs := mem_powerset.mp he
  refine ⟨E,hs,her,?_,?_⟩
  · by_contra! h
    have hc := connected_of_cuts (E:=E) (fun p hp => no_flat hr hd (h p hp))
    have hle : Split.sub E ≤ Split.sub R :=
      fun _ _ ha => ⟨hs ha.1,ha.2⟩
    exact hn (IsHamiltonian.mono hle (hamiltonian_of_connected_two_regular her hc))
  · rintro F hf hfr ⟨p,hp,hpn⟩
    by_contra! h
    have hsub : U F ⊂ U E := by
      constructor
      · intro q hq
        exact mem_filter.mpr ⟨mem_univ _,h q (mem_filter.mp hq).2⟩
      · intro h'
        exact hpn (mem_filter.mp (h' (mem_filter.mpr ⟨mem_univ _,hp⟩))).2
    exact (card_lt_card hsub).not_ge (hmin _ (mem_filter.mpr ⟨mem_powerset.mpr hf,hfr⟩))

#print axioms extend_two
#print axioms no_flat
#print axioms optimal
end Erdos585.Router
