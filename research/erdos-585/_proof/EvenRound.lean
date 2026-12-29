/- Apache-2.0. Rounding dyadic marginals on a slice of fixed signed total. -/
import Round

namespace Erdos585.Common
open Finset
variable {V J : Type*}

def EvenSign (U : Finset V) (p : V → ℝ) (g : J → V → ℝ) (b : J → ℝ) :=
  ∀ A ⊆ U, Even A.card → ∃ σ : V → ℝ,
    (∀ i ∈ A, |σ i| = 1) ∧ (∀ i, i ∉ A → σ i = 0) ∧
    (∑ i ∈ U, σ i * p i) = 0 ∧ ∀ j, |∑ i ∈ U, σ i * g j i| ≤ b j

private lemma total_even {U : Finset V} {p : V → ℝ}
    (hp : ∀ i, p i = 1 ∨ p i = -1) (m : ℕ) (a : V → ℕ) (k : ℤ)
    (hk : (∑ i ∈ U, (a i:ℝ) * p i) = (2:ℝ)^(m+1) * k) :
    Even (U.filter fun i => a i % 2 = 1).card := by
  have h (i : V) : ∃ z : ℤ, (a i:ℝ)*p i =
      (if a i % 2 = 1 then (1:ℝ) else 0) + 2*z := by
    have h' : (a i:ℝ) = (if a i % 2 = 1 then (1:ℝ) else 0) + 2 * (↑(a i/2:ℕ):ℝ) := by
      split
      · exact_mod_cast (show a i = 1+2*(a i/2) by omega)
      · exact_mod_cast (show a i = 0+2*(a i/2) by omega)
    rcases hp i with hm|hm
    · exact ⟨(a i/2:ℕ),by simpa only [hm,mul_one,Int.cast_natCast] using h'⟩
    · refine ⟨(↑(a i/2:ℕ):ℤ) - ↑(a i),?_⟩
      rw [hm,Int.cast_sub,Int.cast_natCast,Int.cast_natCast]
      linarith only [h']
  choose z hz using h
  simp_rw [hz] at hk
  rw [sum_add_distrib,sum_boole,← mul_sum, ← Int.cast_sum,pow_succ'] at hk
  let N := (U.filter fun i => a i % 2 = 1).card
  let t : ℤ := 2^m*k - ∑ i ∈ U, z i
  have he : (N:ℝ) = 2*(t:ℝ) := by
    unfold N t
    push_cast
    rw [Int.cast_sum] at hk
    linarith only [hk]
  have hi : (N:ℤ) = 2*t := by exact_mod_cast he
  exact ⟨N/2,show N = N/2 + N/2 by omega⟩

private lemma halve_slice (n M : ℕ) (s : ℝ) (hn : n ≤ 2*M)
    (hodd : n%2 = 1 → |s| = 1) (heven : n%2 ≠ 1 → s = 0) :
    ∃ k : ℕ, k ≤ M ∧ 2*(k:ℝ) = (n:ℝ) + s := by
  by_cases h : n%2 = 1
  · rcases _root_.le_total 0 s with hp | hm
    · have hs : s = 1 := (abs_of_nonneg hp).symm.trans (hodd h)
      refine ⟨n/2+1, by omega, ?_⟩
      rw [hs]
      exact_mod_cast (show 2*(n/2+1) = n+1 by omega)
    · have hs : -s = 1 := (abs_of_nonpos hm).symm.trans (hodd h)
      refine ⟨n/2, by omega, ?_⟩
      have hh : 2*(↑(n/2:ℕ):ℝ) + 1 = n := by
        exact_mod_cast (show 2*(n/2) + 1 = n by omega)
      linarith only [hh, hs]
  · refine ⟨n/2, by omega, ?_⟩
    rw [heven h, add_zero]
    exact_mod_cast (show 2*(n/2) = n by omega)

theorem even_round {U : Finset V} {p : V → ℝ} {g : J → V → ℝ} {b : J → ℝ}
    (h : EvenSign U p g b) (hp : ∀ i, p i = 1 ∨ p i = -1)
    (m : ℕ) (a : V → ℕ) (ha : ∀ i ∈ U, a i ≤ 2^m) (k : ℤ)
    (hk : (∑ i ∈ U, (a i:ℝ) * p i) = (2:ℝ)^m * k) :
    ∃ R ⊆ U, (∑ i ∈ R, p i) = (k:ℝ) ∧ ∀ j,
      |(2:ℝ)^m * (∑ i ∈ R, g j i) - ∑ i ∈ U, (a i:ℝ) * g j i| ≤
      ((2:ℝ)^m-1) * b j := by
  classical
  induction m generalizing a with
  | zero =>
    have he (t : V → ℝ) : (∑ i ∈ U.filter (fun i => a i = 1), t i) =
        ∑ i ∈ U, (a i:ℝ) * t i := by
      rw [sum_filter]
      apply sum_congr rfl
      intro i hi
      have hn : a i ≤ 1 := ha i hi
      rcases (show a i = 0 ∨ a i = 1 by omega) with h₀ | h₁ <;> simp [*]
    refine ⟨U.filter (fun i => a i = 1), filter_subset _ _, ?_, ?_⟩
    · rw [he p, hk, pow_zero, one_mul]
    · intro j
      rw [he (g j), pow_zero, one_mul, sub_self, abs_zero, sub_self, zero_mul]
  | succ m ih =>
    let A := U.filter fun i => a i % 2 = 1
    obtain ⟨σ, hs, hz, ht, hσ⟩ := h A (filter_subset _ _) (total_even hp m a k hk)
    have hall (i : V) : ∃ l : ℕ, l ≤ 2^m ∧ (i ∈ U → 2*(l:ℝ) = (a i:ℝ) + σ i) := by
      by_cases hi : i ∈ U
      · have hn := ha i hi
        rw [pow_succ'] at hn
        obtain ⟨l, hl, he⟩ := halve_slice (a i) (2^m) (σ i) hn
          (fun ho => hs i (mem_filter.mpr ⟨hi, ho⟩))
          (fun ho => hz i (fun hu => ho (mem_filter.mp hu).2))
        exact ⟨l, hl, fun _ => he⟩
      · exact ⟨0, Nat.zero_le _, fun h => (hi h).elim⟩
    choose c hc he using hall
    have hw (t : V → ℝ) : 2 * ∑ i ∈ U, (c i:ℝ) * t i =
        (∑ i ∈ U, (a i:ℝ) * t i) + ∑ i ∈ U, σ i * t i := by
      rw [mul_sum, ← sum_add_distrib]
      apply sum_congr rfl
      intro i hi
      rw [← mul_assoc, he i hi, add_mul]
    have hk' : (∑ i ∈ U, (c i:ℝ)*p i) = (2:ℝ)^m * k := by
      rw [pow_succ'] at hk
      linarith only [hw p, ht, hk]
    obtain ⟨R, hR, hpR, hr⟩ := ih c (fun i _ => hc i) hk'
    refine ⟨R, hR, hpR, ?_⟩
    intro j
    have hid :
        (2:ℝ)^(m+1) * (∑ i ∈ R, g j i) - ∑ i ∈ U, (a i:ℝ)*g j i =
        2 * ((2:ℝ)^m * (∑ i ∈ R, g j i) - ∑ i ∈ U, (c i:ℝ)*g j i) +
          ∑ i ∈ U, σ i * g j i := by
      rw [pow_succ']
      linarith only [hw (g j)]
    rw [hid]
    apply (abs_add_le _ _).trans
    rw [abs_mul, abs_of_pos (show (0:ℝ) < 2 by norm_num), pow_succ']
    linarith only [hr j, hσ j]

#print axioms even_round
end Erdos585.Common
