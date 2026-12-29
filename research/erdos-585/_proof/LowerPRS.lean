/-
Copyright 2026 Hong Haomiao (dumbjack).

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
-/
/- Modified for Lean 4.37.1. Adapted from dumbjack/erdos-585-lower-bound-lean
   Solution.lean (Git blob 473b0812d794fb085848f9b1fd31ac1b4247fc0b).
   Reuse Twin's cycle predicate and specialized imports. Derive numerical
   exponential bounds directly from Mathlib's remainder estimate. -/
import Twin
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# Erdős Problem 585 (Lower Bound — Pyber–Rödl–Szemerédi 1995)

Formalization of `Erdos585.erdos_585.variants.lower_bound`: there exists a constant $c > 0$ such
that for all sufficiently large $n$, there is an $n$-vertex simple graph with at least
$c n \log \log n$ edges that contains no two edge-disjoint cycles on the same vertex set.

Following Pyber, Rödl, and Szemerédi (1995) and the simplified finite-counting proof for $4$-regular
subgraphs, we construct a bipartite graph between $A$ ($|A| = N = \lfloor n/2 \rfloor$) and layers
$B_0, \dots, B_{k-1}$ of doubly-exponentially decreasing sizes $b_i = \lfloor N / 2^{6^{i+2}} \rfloor$,
where each $a \in A$ picks one neighbor in each $B_i$. Every realization has deterministically
$k N = \Omega(n \log \log n)$ edges, and finite counting over the product space shows a realization
exists with no $4$-regular subgraph (hence no two edge-disjoint cycles on the same vertex set).

Formalized in Lean 4 by Gemini Neon.
-/



open SimpleGraph Filter

namespace Erdos585

private lemma exp_at_one : (5:ℝ)/2 < Real.exp 1 ∧ Real.exp 1 < 3 := by
  have h := Real.exp_bound (x := 1) (by norm_num) (by decide : 0 < 4)
  norm_num [Finset.sum_range_succ,Nat.factorial] at h
  constructor <;> linarith [(abs_le.mp h).1,(abs_le.mp h).2]

section CycleToFourRegular

variable {V : Type*} [DecidableEq V]

private lemma count_edges_incident_end_of_nodup {G : SimpleGraph V} {a b : V}
    (p : G.Walk a b) (hne : ¬ p.Nil) (hnd : p.support.Nodup) :
    (p.edges.filter (fun e => decide (b ∈ e))).length = 1 := by
  induction p with
  | nil => exact absurd Walk.Nil.nil hne
  | @cons x y z h r ih =>
    simp only [Walk.support_cons, List.nodup_cons] at hnd
    have hxb : x ≠ z := fun hxz => hnd.1 (hxz ▸ r.end_mem_support)
    cases r with
    | nil =>
      simp only [Walk.edges_cons, Walk.edges_nil, List.filter_cons, List.filter_nil]
      simp [Sym2.mem_iff]
    | @cons _ u _ h' r' =>
      have hyz : y ≠ z := by
        have hnd2 := hnd.2
        simp only [Walk.support_cons, List.nodup_cons] at hnd2
        intro hyz
        exact hnd2.1 (hyz ▸ r'.end_mem_support)
      have hnot : z ∉ s(x, y) := by
        simp only [Sym2.mem_iff, not_or]
        exact ⟨hxb.symm, hyz.symm⟩
      rw [Walk.edges_cons, List.filter_cons]
      simp only [hnot, decide_false, Bool.false_eq_true, ↓reduceIte]
      exact ih (by intro hc; cases hc) hnd.2

private lemma cycle_incident_edges_card {G : SimpleGraph V} {u w : V}
    (p : G.Walk u u) (hp : p.IsCycle) (hw : w ∈ p.support) :
    (p.edges.toFinset.filter (fun e => w ∈ e)).card = 2 := by
  let p' := p.rotate w hw
  have hp' : p'.IsCycle := hp.rotate hw
  have hperm : p'.edges.Perm p.edges := (Walk.rotate_edges p w hw).perm
  have hfin : p'.edges.toFinset = p.edges.toFinset := by
    ext e
    simp [List.mem_toFinset, hperm.mem_iff]
  rw [← hfin]
  have hnd_e : p'.edges.Nodup := hp'.isTrail.edges_nodup
  have hlen_card : (p'.edges.toFinset.filter (fun e => w ∈ e)).card =
      (p'.edges.filter (fun e => decide (w ∈ e))).length := by
    have hfilt : p'.edges.toFinset.filter (fun e => w ∈ e) =
        (p'.edges.filter (fun e => decide (w ∈ e))).toFinset := by
      ext e; simp
    rw [hfilt]
    exact List.toFinset_card_of_nodup (hnd_e.filter _)
  rw [hlen_card]
  cases hq : p' with
  | nil => exact absurd (hq ▸ hp'.ne_nil) (by simp)
  | @cons _ y _ h r =>
    have hr_ne : ¬ r.Nil := by
      intro hr
      cases hr
      have := hp'.three_le_length
      simp [hq] at this
    have hr_nd : r.support.Nodup := by
      have := hp'.support_nodup
      simpa [hq] using this
    simp only [Walk.edges_cons, List.filter_cons, Sym2.mem_iff, true_or, decide_true,
      ↓reduceIte, List.length_cons]
    have h1 := count_edges_incident_end_of_nodup r hr_ne hr_nd
    omega

/-- Two edge-disjoint cycles with the same vertex set produce a nonempty 4-regular subgraph. -/
private lemma four_regular_of_two_cycles {G : SimpleGraph V}
    (h : HasTwoEdgeDisjointCyclesSameVertexSet G) :
    ∃ (S : Finset V) (E : Finset (Sym2 V)),
      S.Nonempty ∧
      (∀ e ∈ E, e ∈ G.edgeSet) ∧
      (∀ e ∈ E, ∀ x ∈ e, x ∈ S) ∧
      (∀ w ∈ S, (E.filter (fun e => w ∈ e)).card = 4) := by
  obtain ⟨u, v, p, q, hp, hq, hsupp, hdisj⟩ := h
  refine ⟨p.support.toFinset, p.edges.toFinset ∪ q.edges.toFinset, ?_, ?_, ?_, ?_⟩
  · exact ⟨u, List.mem_toFinset.mpr p.start_mem_support⟩
  · intro e he
    simp only [Finset.mem_union, List.mem_toFinset] at he
    rcases he with he | he
    · exact p.edges_subset_edgeSet he
    · exact q.edges_subset_edgeSet he
  · intro e he x hx
    simp only [Finset.mem_union, List.mem_toFinset] at he
    rw [List.mem_toFinset]
    rcases he with he | he
    · exact Walk.mem_support_of_mem_edges he hx
    · have hxq : x ∈ q.support := Walk.mem_support_of_mem_edges he hx
      have : x ∈ {w | w ∈ q.support} := hxq
      rw [← hsupp] at this
      exact this
  · intro w hw
    have hwp : w ∈ p.support := List.mem_toFinset.mp hw
    have hwq : w ∈ q.support := by
      have : w ∈ {x | x ∈ p.support} := hwp
      rw [hsupp] at this
      exact this
    have hdisj_fin : Disjoint (p.edges.toFinset.filter (fun e => w ∈ e))
        (q.edges.toFinset.filter (fun e => w ∈ e)) := by
      rw [Finset.disjoint_left]
      intro e hep heq
      simp only [Finset.mem_filter, List.mem_toFinset] at hep heq
      exact hdisj hep.1 heq.1
    rw [Finset.filter_union, Finset.card_union_of_disjoint hdisj_fin,
      cycle_incident_edges_card p hp hwp, cycle_incident_edges_card q hq hwq]

end CycleToFourRegular

section CountingPrelims

/-- Elementary bound `k^k ≤ 3^k * k!` for all `k : ℕ`, proved via `k^k / k! ≤ e^k ≤ 3^k`. -/
private lemma pow_le_three_pow_mul_factorial (k : ℕ) :
    (k : ℝ) ^ k ≤ (3 : ℝ) ^ k * (k.factorial : ℝ) := by
  have h1 : (k : ℝ) ^ k / (k.factorial : ℝ) ≤ Real.exp (k : ℝ) := by
    have := Real.sum_le_exp_of_nonneg (Nat.cast_nonneg k) (k + 1)
    have hmem : k ∈ Finset.range (k + 1) := Finset.mem_range.mpr (Nat.lt_succ_self k)
    have hle : (k : ℝ) ^ k / (k.factorial : ℝ) ≤
        ∑ i ∈ Finset.range (k + 1), (k : ℝ) ^ i / (i.factorial : ℝ) :=
      Finset.single_le_sum (f := fun i => (k : ℝ) ^ i / (i.factorial : ℝ))
        (fun i _ => by positivity) hmem
    exact le_trans hle this
  have h2 : Real.exp (k : ℝ) ≤ (3 : ℝ) ^ k := by
    rw [show (k : ℝ) = (k : ℕ) * (1 : ℝ) by ring, Real.exp_natCast_mul]
    exact pow_le_pow_left₀ (Real.exp_pos 1).le (by linarith [exp_at_one.2]) k
  have hfac : (0 : ℝ) < (k.factorial : ℝ) := Nat.cast_pos.mpr (Nat.factorial_pos k)
  exact (div_le_iff₀ hfac).mp (le_trans h1 h2)

/-- Standard binomial bound `Nat.choose a b ≤ (3 * a / b)^b` for `b ≥ 1`. -/
private lemma choose_le_three_mul_div_pow (a b : ℕ) (hb : 0 < b) :
    (Nat.choose a b : ℝ) ≤ (3 * (a : ℝ) / (b : ℝ)) ^ b := by
  have hdesc_nat : b.factorial * Nat.choose a b ≤ a ^ b := by
    rw [← Nat.descFactorial_eq_factorial_mul_choose]
    exact Nat.descFactorial_le_pow a b
  have hdesc : (b.factorial : ℝ) * (Nat.choose a b : ℝ) ≤ (a : ℝ) ^ b := by
    exact_mod_cast hdesc_nat
  have hpow := pow_le_three_pow_mul_factorial b
  have hb_pos : (0 : ℝ) < (b : ℝ) ^ b := pow_pos (Nat.cast_pos.mpr hb) b
  rw [div_pow, le_div_iff₀ hb_pos, mul_pow]
  calc (Nat.choose a b : ℝ) * (b : ℝ) ^ b
      ≤ (Nat.choose a b : ℝ) * ((3 : ℝ) ^ b * (b.factorial : ℝ)) := by
        exact mul_le_mul_of_nonneg_left hpow (Nat.cast_nonneg _)
    _ = (3 : ℝ) ^ b * ((b.factorial : ℝ) * (Nat.choose a b : ℝ)) := by ring
    _ ≤ (3 : ℝ) ^ b * (a : ℝ) ^ b := by
        exact mul_le_mul_of_nonneg_left hdesc (by positivity)

/-- Geometric tail sum `∑ m ∈ Icc 4 N, (1/2)^m < 1`. -/
private lemma sum_half_pow_Icc_lt_one (N : ℕ) :
    ∑ m ∈ Finset.Icc 4 N, ((1 : ℝ) / 2) ^ m < 1 := by
  have hsub : Finset.Icc 4 N ⊆ Finset.range (N + 1) := by
    intro x hx
    simp only [Finset.mem_Icc, Finset.mem_range] at hx ⊢
    omega
  have hle : ∑ m ∈ Finset.Icc 4 N, ((1 : ℝ) / 2) ^ m ≤
      ∑ m ∈ Finset.range (N + 1) \ Finset.range 4, ((1 : ℝ) / 2) ^ m := by
    apply Finset.sum_le_sum_of_subset_of_nonneg
    · intro x hx
      simp only [Finset.mem_sdiff, Finset.mem_range, Finset.mem_Icc] at hx ⊢
      omega
    · intro _ _ _; positivity
  have hgeom : ∀ M : ℕ, ∑ m ∈ Finset.range M, ((1 : ℝ) / 2) ^ m = 2 - 2 * ((1 : ℝ) / 2) ^ M := by
    intro M
    induction M with
    | zero => simp
    | succ M ih =>
      rw [Finset.sum_range_succ, ih]
      ring
  have hr4 : ∑ m ∈ Finset.range 4, ((1 : ℝ) / 2) ^ m = 15 / 8 := by
    rw [hgeom 4]; norm_num
  by_cases hN : N + 1 ≤ 4
  · have hemp : Finset.Icc 4 N = ∅ := by
      ext x; simp only [Finset.mem_Icc, Finset.notMem_empty, iff_false]; omega
    rw [hemp]; simp
  · push Not at hN
    have hsdiff : ∑ m ∈ Finset.range (N + 1) \ Finset.range 4, ((1 : ℝ) / 2) ^ m =
        ∑ m ∈ Finset.range (N + 1), ((1 : ℝ) / 2) ^ m -
        ∑ m ∈ Finset.range 4, ((1 : ℝ) / 2) ^ m := by
      rw [Finset.sum_sdiff_eq_sub (Finset.range_mono (by omega))]
    rw [hsdiff, hgeom (N + 1), hr4] at hle
    have hpos : (0 : ℝ) < 2 * ((1 : ℝ) / 2) ^ (N + 1) := by positivity
    linarith

end CountingPrelims

section PRSConstruction

/-- Doubly exponential denominators `D i = 2^(6^(i+2))`. -/
private def D (i : ℕ) : ℕ := 2 ^ (6 ^ (i + 2))

/-- Layer sizes `b N i = N / D i`. -/
private def b (N : ℕ) (i : ℕ) : ℕ := N / D i

private lemma D_pos (i : ℕ) : 0 < D i := Nat.pow_pos (by decide)

private lemma D_succ (i : ℕ) : D (i + 1) = (D i) ^ 6 := by
  simp only [D, pow_succ, pow_mul]

private lemma D_zero_eq : D 0 = 2 ^ 36 := by
  simp [D]

private lemma D_mono {i j : ℕ} (hij : i ≤ j) : D i ≤ D j := by
  apply Nat.pow_le_pow_right (by decide)
  exact Nat.pow_le_pow_right (by decide) (by omega)

private lemma b_anti {N i j : ℕ} (hij : i ≤ j) : b N j ≤ b N i :=
  Nat.div_le_div_left (D_mono hij) (D_pos i)

private lemma b_mul_D_le (N i : ℕ) : b N i * D i ≤ N :=
  Nat.div_mul_le_self N (D i)

private lemma N_le_two_mul_b_mul_D {N i : ℕ} (h : 2 * D i ≤ N) :
    N ≤ 2 * b N i * D i := by
  have h1 : N < (b N i + 1) * D i := by
    have := Nat.lt_div_mul_add (D_pos i) (a := N)
    simp only [b]
    linarith
  have h2 : 1 ≤ b N i := by
    simp only [b]
    exact Nat.le_div_iff_mul_le (D_pos i) |>.mpr (by omega)
  nlinarith

private lemma b_pos_of_le {N i : ℕ} (h : 2 * D i ≤ N) : 0 < b N i := by
  simp only [b]
  exact Nat.div_pos (by omega) (D_pos i)

private lemma ten_mul_b_succ_le {N i : ℕ} (h : 2 * D i ≤ N) :
    10 * b N (i + 1) ≤ b N i := by
  have h1 : b N (i + 1) * D (i + 1) ≤ N := b_mul_D_le N (i + 1)
  have h2 : N ≤ 2 * b N i * D i := N_le_two_mul_b_mul_D h
  have h3 : D (i + 1) = (D i) ^ 6 := D_succ i
  have h4 : 20 * D i ≤ D (i + 1) := by
    rw [h3]
    have hD0 : 2 ^ 36 ≤ D i := by rw [← D_zero_eq]; exact D_mono (Nat.zero_le i)
    have hD1 : 20 ≤ (D i) ^ 5 := by
      have : 2 ≤ D i := by omega
      calc 20 ≤ 2 ^ 5 := by decide
        _ ≤ (D i) ^ 5 := Nat.pow_le_pow_left this 5
    calc 20 * D i ≤ (D i) ^ 5 * D i := Nat.mul_le_mul_right _ hD1
      _ = (D i) ^ 6 := by ring
  have hDpos : 0 < D i := D_pos i
  nlinarith

/-- Cleaner downward induction for the geometric tail bound `9 * ∑_{i ∈ Ico r k} b N i ≤ 10 * b N r`. -/
private lemma sum_b_Ico_bound {N k : ℕ} (hN : ∀ i < k, 2 * D i ≤ N) :
    ∀ d r, r + d = k → 9 * (∑ i ∈ Finset.Ico r k, b N i) ≤ 10 * b N r := by
  intro d
  induction d with
  | zero =>
    intro r hr
    subst hr
    simp
  | succ d ih =>
    intro r hr
    have hrk : r < k := by omega
    rw [Finset.sum_eq_sum_Ico_succ_bot hrk]
    have htail := ih (r + 1) (by omega)
    have hstep : 10 * b N (r + 1) ≤ b N r := ten_mul_b_succ_le (hN r hrk)
    omega

private lemma sum_b_le_N {N k : ℕ} (hN : ∀ i < k, 2 * D i ≤ N) :
    ∑ i : Fin k, b N i.1 ≤ N := by
  cases k with
  | zero => simp
  | succ k' =>
    have h1 : ∑ i : Fin (k' + 1), b N i.1 = ∑ i ∈ Finset.Ico 0 (k' + 1), b N i := by
      rw [Nat.Ico_zero_eq_range, Fin.sum_univ_eq_sum_range (fun i => b N i)]
    rw [h1]
    have h2 := sum_b_Ico_bound hN (k' + 1) 0 (by omega)
    have h3 : b N 0 * D 0 ≤ N := b_mul_D_le N 0
    have hD0 : 10 ≤ D 0 := by rw [D_zero_eq]; omega
    nlinarith

/-- Bipartite vertex type `A ⊕ (Σ i : Fin k, B_i)`. -/
private abbrev BV (N k : ℕ) := Fin N ⊕ (Σ i : Fin k, Fin (b N i.1))

/-- Finite probability space of layer neighbor choices `ω : ∀ i : Fin k, Fin N → Fin (b N i.1)`. -/
private abbrev Sample (N k : ℕ) := ∀ i : Fin k, Fin N → Fin (b N i.1)

/-- The bipartite simple graph determined by `ω : Sample N k`. -/
private def bipGraph (N k : ℕ) (ω : Sample N k) : SimpleGraph (BV N k) where
  Adj u v :=
    match u, v with
    | Sum.inl a, Sum.inr ⟨i, x⟩ => ω i a = x
    | Sum.inr ⟨i, x⟩, Sum.inl a => ω i a = x
    | _, _ => False
  symm := ⟨fun u v => by cases u <;> cases v <;> simp⟩
  loopless := ⟨fun u => by cases u <;> simp⟩

private lemma bipGraph_edgeSet_ncard (N k : ℕ) (ω : Sample N k) :
    (bipGraph N k ω).edgeSet.ncard = N * k := by
  let f : Fin N × Fin k → Sym2 (BV N k) :=
    fun p => s(Sum.inl p.1, Sum.inr ⟨p.2, ω p.2 p.1⟩)
  have hf_inj : Function.Injective f := by
    intro ⟨a₁, i₁⟩ ⟨a₂, i₂⟩ heq
    simp only [f, Sym2.eq_iff, Sum.inl.injEq, Sum.inr.injEq, reduceCtorEq, and_false, or_false] at heq
    rcases heq with ⟨rfl, hsig⟩
    have hi : i₁ = i₂ := congrArg Sigma.fst hsig
    exact Prod.ext rfl hi
  have hf_img : Set.range f = (bipGraph N k ω).edgeSet := by
    ext e
    induction e using Sym2.ind with
    | _ u v =>
      simp only [Set.mem_range, mem_edgeSet, f]
      constructor
      · rintro ⟨⟨a, i⟩, heq⟩
        rcases Sym2.eq_iff.mp heq with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp [bipGraph]
      · intro hadj
        cases u with
        | inl a =>
          cases v with
          | inl a' => simp [bipGraph] at hadj
          | inr bx =>
            rcases bx with ⟨i, x⟩
            simp only [bipGraph] at hadj
            exact ⟨⟨a, i⟩, by subst hadj; rfl⟩
        | inr bx =>
          cases v with
          | inl a =>
            rcases bx with ⟨i, x⟩
            simp only [bipGraph] at hadj
            exact ⟨⟨a, i⟩, by subst hadj; exact Sym2.eq_swap⟩
          | inr bx' => simp [bipGraph] at hadj
  rw [← hf_img, Set.ncard_range_of_injective hf_inj, Nat.card_eq_fintype_card,
    Fintype.card_prod, Fintype.card_fin, Fintype.card_fin]

/-- Exact cardinality count for realizations satisfying a set of edge constraints `T`. -/
private lemma card_sample_satisfying {N k : ℕ}
    (T : Finset (Fin N × (Σ i : Fin k, Fin (b N i.1))))
    (hfunc : ∀ e₁ ∈ T, ∀ e₂ ∈ T, e₁.1 = e₂.1 → e₁.2.1 = e₂.2.1 → e₁ = e₂) :
    (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card *
      (∏ e ∈ T, b N e.2.1.1) = Fintype.card (Sample N k) := by
  classical
  induction T using Finset.induction_on with
  | empty =>
    simp
  | @insert e₀ T he₀ ih =>
    have hfuncT : ∀ e₁ ∈ T, ∀ e₂ ∈ T, e₁.1 = e₂.1 → e₁.2.1 = e₂.2.1 → e₁ = e₂ :=
      fun e₁ h₁ e₂ h₂ ha hi => hfunc e₁ (Finset.mem_insert_of_mem h₁)
        e₂ (Finset.mem_insert_of_mem h₂) ha hi
    have hfresh : ∀ e ∈ T, e.1 ≠ e₀.1 ∨ e.2.1 ≠ e₀.2.1 := by
      intro e he
      by_contra hcon
      push Not at hcon
      have := hfunc e (Finset.mem_insert_of_mem he) e₀ (Finset.mem_insert_self _ _) hcon.1 hcon.2
      exact he₀ (this ▸ he)
    let S₀ := Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)
    let S₁ := Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ insert e₀ T, ω e.2.1 e.1 = e.2.2)
    have hcard_eq : S₀.card = S₁.card * b N e₀.2.1.1 := by
      -- Partition S₀ by the value of `ω e₀.2.1 e₀.1 : Fin (b N e₀.2.1.1)`.
      have hpart : S₀.card = ∑ y : Fin (b N e₀.2.1.1),
          (S₀.filter (fun ω => ω e₀.2.1 e₀.1 = y)).card := by
        rw [← Finset.card_biUnion]
        · congr 1
          ext ω
          simp
        · intro y₁ _ y₂ _ hne
          rw [Function.onFun, Finset.disjoint_left]
          intro ω h₁ h₂
          simp only [Finset.mem_filter] at h₁ h₂
          exact hne (h₁.2.symm.trans h₂.2)
      have hconst : ∀ y : Fin (b N e₀.2.1.1),
          (S₀.filter (fun ω => ω e₀.2.1 e₀.1 = y)).card = S₁.card := by
        intro y
        refine Finset.card_bij
          (fun ω _ => Function.update ω e₀.2.1 (Function.update (ω e₀.2.1) e₀.1 e₀.2.2))
          ?_ ?_ ?_
        · intro ω hω
          simp only [Finset.mem_filter, S₀, S₁, Finset.mem_univ, true_and] at hω ⊢
          intro e he
          simp only [Finset.mem_insert] at he
          rcases he with rfl | heT
          · simp
          · rcases hfresh e heT with hne_a | hne_i
            · rcases e with ⟨a', ⟨i', x'⟩⟩
              simp only at hne_a ⊢
              by_cases hi : i' = e₀.2.1
              · subst hi
                simp [Function.update_of_ne hne_a, hω.1 _ heT]
              · simp [Function.update_of_ne hi, hω.1 _ heT]
            · simp [Function.update_of_ne hne_i, hω.1 e heT]
        · intro ω₁ h₁ ω₂ h₂ heq
          simp only [Finset.mem_filter, S₀, Finset.mem_univ, true_and] at h₁ h₂
          funext i a
          by_cases hi : i = e₀.2.1
          · subst hi
            by_cases ha : a = e₀.1
            · subst ha
              exact h₁.2.trans h₂.2.symm
            · have := congrFun (congrFun heq e₀.2.1) a
              simpa [Function.update_of_ne ha] using this
          · have := congrFun (congrFun heq i) a
            simpa [Function.update_of_ne hi] using this
        · intro ω hω
          simp only [Finset.mem_filter, S₀, S₁, Finset.mem_univ, true_and] at hω ⊢
          refine ⟨Function.update ω e₀.2.1 (Function.update (ω e₀.2.1) e₀.1 y), ?_, ?_⟩
          · refine ⟨?_, by simp⟩
            intro e heT
            rcases hfresh e heT with hne_a | hne_i
            · rcases e with ⟨a', ⟨i', x'⟩⟩
              simp only at hne_a ⊢
              by_cases hi : i' = e₀.2.1
              · subst hi
                simp [Function.update_of_ne hne_a, hω _ (Finset.mem_insert_of_mem heT)]
              · simp [Function.update_of_ne hi, hω _ (Finset.mem_insert_of_mem heT)]
            · simp [Function.update_of_ne hne_i, hω e (Finset.mem_insert_of_mem heT)]
          · funext i a
            by_cases hi : i = e₀.2.1
            · subst hi
              by_cases ha : a = e₀.1
              · subst ha
                have := hω e₀ (Finset.mem_insert_self _ _)
                simp [this]
              · simp [Function.update_of_ne ha]
            · simp [Function.update_of_ne hi]
      rw [hpart]
      simp_rw [hconst, Finset.sum_const, Finset.card_univ, Fintype.card_fin, smul_eq_mul, mul_comm]
    rw [Finset.prod_insert he₀]
    calc S₁.card * (b N e₀.2.1.1 * ∏ e ∈ T, b N e.2.1.1)
        = (S₁.card * b N e₀.2.1.1) * ∏ e ∈ T, b N e.2.1.1 := by ring
      _ = S₀.card * ∏ e ∈ T, b N e.2.1.1 := by rw [hcard_eq]
      _ = Fintype.card (Sample N k) := ih hfuncT

/-- Upper bound on realizations satisfying `T` when every layer index in `T` is `< j`. -/
private lemma card_sample_satisfying_le {N k : ℕ} {j : Fin k} (hj : 0 < j.1)
    (T : Finset (Fin N × (Σ i : Fin k, Fin (b N i.1))))
    (hT : ∀ e ∈ T, e.2.1.1 < j.1) :
    (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card *
      (b N (j.1 - 1)) ^ T.card ≤ Fintype.card (Sample N k) := by
  classical
  by_cases hfunc : ∀ e₁ ∈ T, ∀ e₂ ∈ T, e₁.1 = e₂.1 → e₁.2.1 = e₂.2.1 → e₁ = e₂
  · have heq := card_sample_satisfying T hfunc
    have hprod : (b N (j.1 - 1)) ^ T.card ≤ ∏ e ∈ T, b N e.2.1.1 := by
      calc (b N (j.1 - 1)) ^ T.card
          = ∏ _e ∈ T, b N (j.1 - 1) := by rw [Finset.prod_const]
        _ ≤ ∏ e ∈ T, b N e.2.1.1 :=
          Finset.prod_le_prod (fun e he => b_anti (by have := hT e he; omega))
    calc _ ≤ (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card *
            (∏ e ∈ T, b N e.2.1.1) := Nat.mul_le_mul_left _ hprod
      _ = Fintype.card (Sample N k) := heq
  · push Not at hfunc
    obtain ⟨e₁, h₁, e₂, h₂, ha, hi, hne⟩ := hfunc
    have hemp : Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2) = ∅ := by
      ext ω
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty, iff_false]
      intro hω
      apply hne
      have hω1 := hω e₁ h₁
      have hω2 := hω e₂ h₂
      rcases e₁ with ⟨a₁, ⟨i₁, x₁⟩⟩
      rcases e₂ with ⟨a₂, ⟨i₂, x₂⟩⟩
      simp only at ha hi hω1 hω2
      subst ha; subst hi
      rw [← hω1, hω2]
    rw [hemp]
    simp

/-- Bad event for a given half-size `m` and threshold layer `j`. -/
private def BadEvent (N k m : ℕ) (j : Fin k) (ω : Sample N k) : Prop :=
  ∃ (U : Finset (Fin N)) (W : Finset (Σ i : Fin k, Fin (b N i.1)))
    (T : Finset (Fin N × (Σ i : Fin k, Fin (b N i.1)))),
    U.card = m ∧
    W.card = m ∧
    (∀ x ∈ W, x.1.1 < j.1) ∧
    T ⊆ U ×ˢ W ∧
    T.card = (5 * m + 1) / 2 ∧
    ∀ e ∈ T, ω e.2.1 e.1 = e.2.2

/-- Every 4-regular subgraph of `bipGraph N k ω` triggers `BadEvent N k m j ω` for some
`m ∈ Icc 4 N` and `j = j(m)` with `0 < j.1` and `m ≤ 10 * b N j.1`. -/
private lemma badEvent_of_four_regular {N k : ℕ} (hk : 0 < k)
    (hN : ∀ i < k, 2 * D i ≤ N) (ω : Sample N k)
    (S : Finset (BV N k)) (E : Finset (Sym2 (BV N k)))
    (hS : S.Nonempty)
    (hE_sub : ∀ e ∈ E, e ∈ (bipGraph N k ω).edgeSet)
    (hE_verts : ∀ e ∈ E, ∀ x ∈ e, x ∈ S)
    (hdeg : ∀ w ∈ S, (E.filter (fun e => w ∈ e)).card = 4) :
    ∃ (m : ℕ) (j : Fin k), 4 ≤ m ∧ m ≤ N ∧ 0 < j.1 ∧
      m ≤ 10 * b N j.1 ∧
      (∀ i : Fin k, j.1 < i.1 → 10 * b N i.1 < m) ∧
      BadEvent N k m j ω := by
  classical
  let SA : Finset (Fin N) := Finset.univ.filter (fun a => Sum.inl a ∈ S)
  let SB : Finset (Σ i : Fin k, Fin (b N i.1)) := Finset.univ.filter (fun x => Sum.inr x ∈ S)
  -- Every edge in E has one endpoint in SA and one in SB
  have hE_bip : ∀ e ∈ E, ∃ (a : Fin N) (x : Σ i : Fin k, Fin (b N i.1)),
      e = s(Sum.inl a, Sum.inr x) ∧ a ∈ SA ∧ x ∈ SB ∧ ω x.1 a = x.2 := by
    intro e he
    have hadj := hE_sub e he
    induction e using Sym2.ind with
    | _ u v =>
      rw [mem_edgeSet] at hadj
      cases u with
      | inl a =>
        cases v with
        | inl a' => simp [bipGraph] at hadj
        | inr x =>
          refine ⟨a, x, rfl, ?_, ?_, hadj⟩
          · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hE_verts _ he _ (Sym2.mem_mk_left _ _)⟩
          · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hE_verts _ he _ (Sym2.mem_mk_right _ _)⟩
      | inr x =>
        cases v with
        | inl a =>
          refine ⟨a, x, Sym2.eq_swap, ?_, ?_, hadj⟩
          · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hE_verts _ he _ (Sym2.mem_mk_right _ _)⟩
          · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hE_verts _ he _ (Sym2.mem_mk_left _ _)⟩
        | inr x' => simp [bipGraph] at hadj
  -- Double counting edges from SA and from SB
  have hE_eq_SA : E.card = 4 * SA.card := by
    have h1 : E.card = ∑ a ∈ SA, (E.filter (fun e => Sum.inl a ∈ e)).card := by
      rw [← Finset.card_biUnion]
      · congr 1
        ext e
        simp only [Finset.mem_biUnion, Finset.mem_filter]
        constructor
        · intro he
          obtain ⟨a, x, rfl, ha, -, -⟩ := hE_bip e he
          exact ⟨a, ha, he, Sym2.mem_mk_left _ _⟩
        · rintro ⟨a, -, he, -⟩
          exact he
      · intro a₁ _ a₂ _ hne
        rw [Function.onFun, Finset.disjoint_left]
        intro e h₁ h₂
        simp only [Finset.mem_filter] at h₁ h₂
        obtain ⟨a, x, rfl, -, -, -⟩ := hE_bip e h₁.1
        simp only [Sym2.mem_iff, Sum.inl.injEq, reduceCtorEq, or_false] at h₁ h₂
        exact hne (h₁.2.trans h₂.2.symm)
    rw [h1]
    have h2 : ∀ a ∈ SA, (E.filter (fun e => Sum.inl a ∈ e)).card = 4 := by
      intro a ha
      exact hdeg (Sum.inl a) (Finset.mem_filter.mp ha).2
    rw [Finset.sum_congr rfl h2, Finset.sum_const, smul_eq_mul, mul_comm]
  have hE_eq_SB : E.card = 4 * SB.card := by
    have h1 : E.card = ∑ x ∈ SB, (E.filter (fun e => Sum.inr x ∈ e)).card := by
      rw [← Finset.card_biUnion]
      · congr 1
        ext e
        simp only [Finset.mem_biUnion, Finset.mem_filter]
        constructor
        · intro he
          obtain ⟨a, x, rfl, -, hx, -⟩ := hE_bip e he
          exact ⟨x, hx, he, Sym2.mem_mk_right _ _⟩
        · rintro ⟨x, -, he, -⟩
          exact he
      · intro x₁ _ x₂ _ hne
        rw [Function.onFun, Finset.disjoint_left]
        intro e h₁ h₂
        simp only [Finset.mem_filter] at h₁ h₂
        obtain ⟨a, x, rfl, -, -, -⟩ := hE_bip e h₁.1
        simp only [Sym2.mem_iff, reduceCtorEq, Sum.inr.injEq, false_or] at h₁ h₂
        exact hne (h₁.2.trans h₂.2.symm)
    rw [h1]
    have h2 : ∀ x ∈ SB, (E.filter (fun e => Sum.inr x ∈ e)).card = 4 := by
      intro x hx
      exact hdeg (Sum.inr x) (Finset.mem_filter.mp hx).2
    rw [Finset.sum_congr rfl h2, Finset.sum_const, smul_eq_mul, mul_comm]
  set m := SA.card
  have hm_eq : SB.card = m := by omega
  have hm_le_N : m ≤ N := by
    simpa [m] using Finset.card_le_univ SA
  -- m ≥ 4 because S is nonempty
  have hm_ge_4 : 4 ≤ m := by
    obtain ⟨w, hw⟩ := hS
    have h4 := hdeg w hw
    cases w with
    | inl a =>
      have hinj : (E.filter (fun e => Sum.inl a ∈ e)).card ≤ SB.card := by
        -- Map each edge s(inl a, inr x) to x ∈ SB
        have hsub : E.filter (fun e => Sum.inl a ∈ e) ⊆
            SB.image (fun x => s(Sum.inl a, Sum.inr x)) := by
          intro e he
          simp only [Finset.mem_filter] at he
          obtain ⟨a', x, rfl, -, hx, -⟩ := hE_bip e he.1
          simp only [Sym2.mem_iff, Sum.inl.injEq, reduceCtorEq, or_false] at he
          obtain ⟨-, rfl⟩ := he
          exact Finset.mem_image_of_mem _ hx
        exact (Finset.card_le_card hsub).trans Finset.card_image_le
      omega
    | inr x =>
      have hinj : (E.filter (fun e => Sum.inr x ∈ e)).card ≤ SA.card := by
        have hsub : E.filter (fun e => Sum.inr x ∈ e) ⊆
            SA.image (fun a => s(Sum.inl a, Sum.inr x)) := by
          intro e he
          simp only [Finset.mem_filter] at he
          obtain ⟨a, x', rfl, ha, -, -⟩ := hE_bip e he.1
          simp only [Sym2.mem_iff, reduceCtorEq, Sum.inr.injEq, false_or] at he
          obtain ⟨-, rfl⟩ := he
          exact Finset.mem_image_of_mem _ ha
        exact (Finset.card_le_card hsub).trans Finset.card_image_le
      omega
  -- Total size of B is ≤ 10 * b N 0 / 9 < 10 * b N 0, so ∃ i with m ≤ 10 * b N i
  have hB_total : Fintype.card (Σ i : Fin k, Fin (b N i.1)) = ∑ i : Fin k, b N i.1 := by
    simp [Fintype.card_sigma]
  have hm_le_10b0 : m ≤ 10 * b N 0 := by
    have hSB_le : SB.card ≤ ∑ i : Fin k, b N i.1 := by
      rw [← hB_total]; exact Finset.card_le_univ SB
    have hsum_eq : ∑ i : Fin k, b N i.1 = ∑ i ∈ Finset.Ico 0 k, b N i := by
      rw [Nat.Ico_zero_eq_range, Fin.sum_univ_eq_sum_range (fun i => b N i)]
    have hbound := sum_b_Ico_bound hN k 0 (by omega)
    omega
  -- Pick the largest j : Fin k with m ≤ 10 * b N j.1
  let validJ : Finset (Fin k) := Finset.univ.filter (fun i => m ≤ 10 * b N i.1)
  have hvalidJ_ne : validJ.Nonempty := ⟨⟨0, hk⟩, by simp [validJ, hm_le_10b0]⟩
  let j : Fin k := validJ.max' hvalidJ_ne
  have hj_mem : m ≤ 10 * b N j.1 := (Finset.mem_filter.mp (Finset.max'_mem validJ hvalidJ_ne)).2
  have hj_max : ∀ i : Fin k, j.1 < i.1 → 10 * b N i.1 < m := by
    intro i hi
    by_contra hle
    push Not at hle
    have : i ∈ validJ := Finset.mem_filter.mpr ⟨Finset.mem_univ _, hle⟩
    have := Finset.le_max' validJ i this
    exact absurd hi (not_lt.mpr this)
  -- Partition E into edges going to layers < j, = j, and > j
  let pairsE : Finset (Fin N × (Σ i : Fin k, Fin (b N i.1))) :=
    (SA ×ˢ SB).filter (fun p => s(Sum.inl p.1, Sum.inr p.2) ∈ E)
  have hpairs_card : pairsE.card = E.card := by
    refine Finset.card_bij (fun p _ => s(Sum.inl p.1, Sum.inr p.2)) ?_ ?_ ?_
    · intro p hp; exact (Finset.mem_filter.mp hp).2
    · intro p₁ _ p₂ _ heq
      simp only [Sym2.eq_iff, Sum.inl.injEq, Sum.inr.injEq,
        reduceCtorEq, and_false, or_false] at heq
      exact Prod.ext heq.1 heq.2
    · intro e he
      obtain ⟨a, x, rfl, ha, hx, -⟩ := hE_bip e he
      exact ⟨(a, x), Finset.mem_filter.mpr ⟨Finset.mem_product.mpr ⟨ha, hx⟩, he⟩, rfl⟩
  let pairsL := pairsE.filter (fun p => p.2.1.1 < j.1)
  let pairsJ := pairsE.filter (fun p => p.2.1.1 = j.1)
  let pairsR := pairsE.filter (fun p => j.1 < p.2.1.1)
  have hpart_pairs : pairsE.card ≤ pairsL.card + pairsJ.card + pairsR.card := by
    have hsub : pairsE ⊆ pairsL ∪ pairsJ ∪ pairsR := by
      intro p hp
      simp only [Finset.mem_union, pairsL, pairsJ, pairsR, Finset.mem_filter]
      rcases lt_trichotomy p.2.1.1 j.1 with h | h | h
      · exact Or.inl (Or.inl ⟨hp, h⟩)
      · exact Or.inl (Or.inr ⟨hp, h⟩)
      · exact Or.inr ⟨hp, h⟩
    calc pairsE.card ≤ (pairsL ∪ pairsJ ∪ pairsR).card := Finset.card_le_card hsub
      _ ≤ (pairsL ∪ pairsJ).card + pairsR.card := Finset.card_union_le _ _
      _ ≤ pairsL.card + pairsJ.card + pairsR.card := Nat.add_le_add_right (Finset.card_union_le _ _) _
  -- Bound pairsJ.card ≤ m: each a ∈ SA has at most 1 neighbor in layer j
  have hpairsJ_le : pairsJ.card ≤ m := by
    have hsub : pairsJ ⊆ SA.image (fun a => (a, ⟨j, ω j a⟩)) := by
      intro ⟨a, ⟨i, x⟩⟩ hp
      simp only [pairsJ, pairsE, Finset.mem_filter, Finset.mem_product] at hp
      have hij : i = j := Fin.ext hp.2
      subst hij
      have hadj : ω j a = x := by
        simpa [bipGraph] using hE_sub _ hp.1.2
      subst hadj
      exact Finset.mem_image_of_mem _ hp.1.1.1
    exact (Finset.card_le_card hsub).trans Finset.card_image_le
  -- Bound 9 * pairsR.card < 4 * m
  have hpairsR_bound : 9 * pairsR.card < 4 * m := by
    -- Every x ∈ SB with j.1 < x.1.1 has at most 4 incident edges in E
    let SB_R := SB.filter (fun x => j.1 < x.1.1)
    have hpR_le : pairsR.card ≤ 4 * SB_R.card := by
      have h1 : pairsR.card = ∑ x ∈ SB_R, (pairsR.filter (fun p => p.2 = x)).card := by
        rw [← Finset.card_biUnion]
        · congr 1
          ext p
          simp only [Finset.mem_biUnion, Finset.mem_filter, pairsR, pairsE, Finset.mem_product, SB_R]
          constructor
          · intro hp
            exact ⟨p.2, ⟨hp.1.1.2, hp.2⟩, hp, rfl⟩
          · rintro ⟨x, -, hp, -⟩
            exact hp
        · intro x₁ _ x₂ _ hne
          rw [Function.onFun, Finset.disjoint_left]
          intro p h₁ h₂
          simp only [Finset.mem_filter] at h₁ h₂
          exact hne (h₁.2.symm.trans h₂.2)
      rw [h1]
      have h2 : ∀ x ∈ SB_R, (pairsR.filter (fun p => p.2 = x)).card ≤ 4 := by
        intro x hx
        have hxS : Sum.inr x ∈ S := (Finset.mem_filter.mp (Finset.mem_filter.mp hx).1).2
        have h4 := hdeg (Sum.inr x) hxS
        rw [← h4]
        refine Finset.card_le_card_of_injOn (fun p => s(Sum.inl p.1, Sum.inr p.2)) ?_ ?_
        · intro p hp
          simp only [Finset.mem_coe, Finset.mem_filter, pairsR, pairsE] at hp ⊢
          exact ⟨hp.1.1.2, by rw [hp.2]; exact Sym2.mem_mk_right _ _⟩
        · intro p₁ h₁ p₂ h₂ heq
          simp only [Sym2.eq_iff, Sum.inl.injEq, Sum.inr.injEq,
            reduceCtorEq, and_false, or_false] at heq
          exact Prod.ext heq.1 heq.2
      calc ∑ x ∈ SB_R, (pairsR.filter (fun p => p.2 = x)).card
          ≤ ∑ _x ∈ SB_R, 4 := Finset.sum_le_sum h2
        _ = 4 * SB_R.card := by rw [Finset.sum_const, smul_eq_mul, mul_comm]
    -- Bound 9 * SB_R.card < m
    have hSBR_le : SB_R.card ≤ ∑ i ∈ Finset.Ico (j.1 + 1) k, b N i := by
      have hsub : SB_R ⊆ Finset.univ.filter (fun x : Σ i : Fin k, Fin (b N i.1) => j.1 < x.1.1) :=
        fun x hx => Finset.mem_filter.mpr ⟨Finset.mem_univ _, (Finset.mem_filter.mp hx).2⟩
      have hcard_f : (Finset.univ.filter (fun x : Σ i : Fin k, Fin (b N i.1) => j.1 < x.1.1)).card =
          ∑ i ∈ Finset.Ico (j.1 + 1) k, b N i := by
        have hbi : Finset.univ.filter (fun x : Σ i : Fin k, Fin (b N i.1) => j.1 < x.1.1) =
            (Finset.univ.filter (fun i : Fin k => j.1 < i.1)).biUnion
              (fun i => Finset.univ.map ⟨fun y : Fin (b N i.1) =>
                (⟨i, y⟩ : Σ i : Fin k, Fin (b N i.1)),
                fun _ _ h => eq_of_heq (Sigma.mk.inj h).2⟩) := by
          ext ⟨i, y⟩
          simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_biUnion,
            Finset.mem_map]
          constructor
          · intro h; exact ⟨i, h, y, rfl⟩
          · rintro ⟨a, ha, y', hy'⟩
            have : a = i := congrArg Sigma.fst hy'
            subst this; exact ha
        rw [hbi, Finset.card_biUnion]
        · simp only [Finset.card_map, Finset.card_univ, Fintype.card_fin]
          refine Finset.sum_bij (fun i _ => i.1) ?_ ?_ ?_ ?_
          · intro i hi
            simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi
            exact Finset.mem_Ico.mpr ⟨by omega, i.2⟩
          · intro i₁ _ i₂ _ h; exact Fin.ext h
          · intro n hn
            simp only [Finset.mem_Ico] at hn
            exact ⟨⟨n, hn.2⟩, by simp only [Finset.mem_filter, Finset.mem_univ, true_and]; omega, rfl⟩
          · intro _ _; rfl
        · intro i₁ _ i₂ _ hne
          rw [Function.onFun, Finset.disjoint_left]
          intro x h₁ h₂
          simp only [Finset.mem_map, Finset.mem_univ, true_and] at h₁ h₂
          obtain ⟨y₁, rfl⟩ := h₁
          obtain ⟨y₂, hy₂⟩ := h₂
          exact hne (congrArg Sigma.fst hy₂).symm
      exact (Finset.card_le_card hsub).trans_eq hcard_f
    by_cases hjk : j.1 + 1 < k
    · have htail := sum_b_Ico_bound hN (k - (j.1 + 1)) (j.1 + 1) (by omega)
      have hlt := hj_max ⟨j.1 + 1, hjk⟩ (by simp)
      simp only at hlt
      omega
    · have hemp : Finset.Ico (j.1 + 1) k = ∅ := Finset.Ico_eq_empty (by omega)
      rw [hemp, Finset.sum_empty] at hSBR_le
      omega
  -- Deduce (5 * m + 1) / 2 ≤ pairsL.card and 0 < j.1
  have hpairsL_ge : (5 * m + 1) / 2 ≤ pairsL.card := by
    have : 4 * m ≤ pairsL.card + m + pairsR.card := by omega
    omega
  have hj_pos : 0 < j.1 := by
    by_contra hj0
    have hj_eq : j.1 = 0 := by omega
    have hemp : pairsL = ∅ := by
      ext p
      simp only [pairsL, Finset.mem_filter, Finset.notMem_empty, iff_false]
      omega
    rw [hemp, Finset.card_empty] at hpairsL_ge
    omega
  -- Pad SB_L to a subset W ⊆ L_j of card m
  let L_j : Finset (Σ i : Fin k, Fin (b N i.1)) := Finset.univ.filter (fun x => x.1.1 < j.1)
  let SB_L := SB.filter (fun x => x.1.1 < j.1)
  have hSBL_sub : SB_L ⊆ L_j := fun x hx =>
    Finset.mem_filter.mpr ⟨Finset.mem_univ _, (Finset.mem_filter.mp hx).2⟩
  have hSBL_le : SB_L.card ≤ m := by
    calc SB_L.card ≤ SB.card := Finset.card_filter_le _ _
      _ = m := hm_eq
  have hm_le_Lj : m ≤ L_j.card := by
    have hlayer : Finset.univ.map ⟨fun y : Fin (b N (j.1 - 1)) =>
        (⟨⟨j.1 - 1, by omega⟩, y⟩ : Σ i : Fin k, Fin (b N i.1)),
        fun _ _ h => eq_of_heq (Sigma.mk.inj h).2⟩ ⊆ L_j := by
      intro x hx
      simp only [Finset.mem_map, Finset.mem_univ, true_and] at hx
      obtain ⟨y, rfl⟩ := hx
      simp only [L_j, Finset.mem_filter, Finset.mem_univ, true_and]
      change j.1 - 1 < j.1
      omega
    have h1 : b N (j.1 - 1) ≤ L_j.card := by
      have := Finset.card_le_card hlayer
      simpa using this
    have h2 : 10 * b N j.1 ≤ b N (j.1 - 1) := by
      have := ten_mul_b_succ_le (hN (j.1 - 1) (by omega))
      rwa [Nat.sub_add_cancel hj_pos] at this
    omega
  obtain ⟨W_extra, hW_extra_sub, hW_extra_card⟩ :=
    Finset.exists_subset_card_eq (show m - SB_L.card ≤ (L_j \ SB_L).card by
      rw [Finset.card_sdiff_of_subset hSBL_sub]; omega)
  let W := SB_L ∪ W_extra
  have hW_disj : Disjoint SB_L W_extra :=
    Finset.disjoint_sdiff.mono_right hW_extra_sub
  have hW_card : W.card = m := by
    rw [Finset.card_union_of_disjoint hW_disj, hW_extra_card]
    omega
  have hW_sub_L : ∀ x ∈ W, x.1.1 < j.1 := by
    intro x hx
    simp only [W, Finset.mem_union] at hx
    rcases hx with hx | hx
    · exact (Finset.mem_filter.mp hx).2
    · exact (Finset.mem_filter.mp (Finset.sdiff_subset (hW_extra_sub hx))).2
  -- Extract T ⊆ pairsL of size (5 * m + 1) / 2
  obtain ⟨T, hT_sub, hT_card⟩ := Finset.exists_subset_card_eq hpairsL_ge
  refine ⟨m, j, hm_ge_4, hm_le_N, hj_pos, hj_mem, hj_max, SA, W, T, rfl, hW_card, hW_sub_L,
    ?_, hT_card, ?_⟩
  · intro ⟨a, x⟩ hp
    have hpL := hT_sub hp
    simp only [pairsL, pairsE, Finset.mem_filter, Finset.mem_product] at hpL
    exact Finset.mem_product.mpr ⟨hpL.1.1.1, Finset.mem_union_left _
      (Finset.mem_filter.mpr ⟨hpL.1.1.2, hpL.2⟩)⟩
  · intro ⟨a, x⟩ hp
    have hpL := hT_sub hp
    simp only [pairsL, pairsE, Finset.mem_filter] at hpL
    have hadj := hE_sub _ hpL.1.2
    rw [mem_edgeSet] at hadj
    exact hadj

/-- Core numeric inequality: for `m ≥ 4` and `j ≥ 1` with `m ≤ 10 * b N j.1`, the union-bound
factor for `BadEvent N k m j` is at most `(1/2)^m`. -/
private lemma badEvent_union_bound_term {N k m : ℕ} {j : Fin k}
    (hN : ∀ i < k, 2 * D i ≤ N) (hm4 : 4 ≤ m) (hj_pos : 0 < j.1) (hm_le : m ≤ 10 * b N j.1) :
    let t := (5 * m + 1) / 2
    (Nat.choose N m : ℝ) * (Nat.choose N m : ℝ) * (Nat.choose (m * m) t : ℝ) /
      ((b N (j.1 - 1) : ℝ) ^ t) ≤ ((1 : ℝ) / 2) ^ m := by
  intro t
  have hm_pos : 0 < m := by omega
  have ht_pos : 0 < t := by omega
  have hm_le_t : m ≤ t := by omega
  have h2t_ge : 5 * m ≤ 2 * t := by omega
  have hb_prev_pos : (0 : ℝ) < (b N (j.1 - 1) : ℝ) :=
    Nat.cast_pos.mpr (b_pos_of_le (hN (j.1 - 1) (by omega)))
  have hbj_le_prev : 10 * b N j.1 ≤ b N (j.1 - 1) := by
    have := ten_mul_b_succ_le (hN (j.1 - 1) (by omega))
    rwa [Nat.sub_add_cancel hj_pos] at this
  have h3m_le_b : (3 : ℝ) * (m : ℝ) ≤ (b N (j.1 - 1) : ℝ) := by
    -- Actually D j / D (j-1) ≥ 2^180, so b (j-1) ≥ 30 * b j ≥ 3 * m
    have hstep1 : b N j.1 * D j.1 ≤ N := b_mul_D_le N j.1
    have hstep2 : N ≤ 2 * b N (j.1 - 1) * D (j.1 - 1) :=
      N_le_two_mul_b_mul_D (hN (j.1 - 1) (by omega))
    have hDj : D j.1 = (D (j.1 - 1)) ^ 6 := by
      have := D_succ (j.1 - 1)
      rwa [Nat.sub_add_cancel hj_pos] at this
    have h60 : 60 * D (j.1 - 1) ≤ D j.1 := by
      rw [hDj]
      have hD0 : 2 ^ 36 ≤ D (j.1 - 1) := by rw [← D_zero_eq]; exact D_mono (Nat.zero_le _)
      have h5 : 60 ≤ (D (j.1 - 1)) ^ 5 := by
        have : 2 ≤ D (j.1 - 1) := by omega
        calc 60 ≤ 2 ^ 6 := by decide
          _ ≤ (D (j.1 - 1)) ^ 5 := by
            calc 2 ^ 6 = 64 := by decide
              _ ≤ 3 ^ 5 := by decide
              _ ≤ (D (j.1 - 1)) ^ 5 := Nat.pow_le_pow_left (by omega) 5
      calc 60 * D (j.1 - 1) ≤ (D (j.1 - 1)) ^ 5 * D (j.1 - 1) := Nat.mul_le_mul_right _ h5
        _ = (D (j.1 - 1)) ^ 6 := by ring
    have h30 : 30 * b N j.1 ≤ b N (j.1 - 1) := by
      have hDpos : 0 < D (j.1 - 1) := D_pos _
      nlinarith
    have : 3 * m ≤ b N (j.1 - 1) := by omega
    exact_mod_cast this
  have h1 := choose_le_three_mul_div_pow N m hm_pos
  have h2 := choose_le_three_mul_div_pow (m * m) t ht_pos
  have h2' : (Nat.choose (m * m) t : ℝ) ≤ (3 * (m : ℝ)) ^ t := by
    refine le_trans h2 (pow_le_pow_left₀ (by positivity) ?_ t)
    rw [div_le_iff₀ (Nat.cast_pos.mpr ht_pos)]
    have : (m : ℝ) ≤ (t : ℝ) := by exact_mod_cast hm_le_t
    push_cast
    nlinarith
  -- Bound LHS by (3*N/m)^(2*m) * (3*m / b(j-1))^t
  have hLHS : (Nat.choose N m : ℝ) * (Nat.choose N m : ℝ) * (Nat.choose (m * m) t : ℝ) /
      ((b N (j.1 - 1) : ℝ) ^ t) ≤
      (3 * (N : ℝ) / (m : ℝ)) ^ (2 * m) * (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ t := by
    calc (Nat.choose N m : ℝ) * (Nat.choose N m : ℝ) * (Nat.choose (m * m) t : ℝ) /
        ((b N (j.1 - 1) : ℝ) ^ t)
        = (Nat.choose N m : ℝ) * (Nat.choose N m : ℝ) *
            ((Nat.choose (m * m) t : ℝ) / ((b N (j.1 - 1) : ℝ) ^ t)) := by ring
      _ ≤ (3 * (N : ℝ) / (m : ℝ)) ^ m * (3 * (N : ℝ) / (m : ℝ)) ^ m *
            ((3 * (m : ℝ)) ^ t / ((b N (j.1 - 1) : ℝ) ^ t)) := by gcongr
      _ = (3 * (N : ℝ) / (m : ℝ)) ^ (2 * m) *
            (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ t := by
          rw [← pow_add, ← two_mul, ← div_pow]
  -- Show the square of the RHS is ≤ ((1/2)^m)^2 = (1/4)^m
  have hsq : ((3 * (N : ℝ) / (m : ℝ)) ^ (2 * m) *
      (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ t) ^ 2 ≤ (((1 : ℝ) / 2) ^ m) ^ 2 := by
    have hratio_le_one : 3 * (m : ℝ) / (b N (j.1 - 1) : ℝ) ≤ 1 :=
      (div_le_one hb_prev_pos).mpr h3m_le_b
    have hpow_le : (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ (2 * t) ≤
        (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ (5 * m) :=
      pow_le_pow_of_le_one (by positivity) hratio_le_one h2t_ge
    have hbase : (3 : ℝ) ^ 9 * (N : ℝ) ^ 4 * (m : ℝ) / ((b N (j.1 - 1) : ℝ) ^ 5) ≤ (1 : ℝ) / 4 := by
      have hbj_real : (b N j.1 : ℝ) * (D j.1 : ℝ) ≤ (N : ℝ) := by
        exact_mod_cast b_mul_D_le N j.1
      have hN_real : (N : ℝ) ≤ 2 * (b N (j.1 - 1) : ℝ) * (D (j.1 - 1) : ℝ) := by
        exact_mod_cast N_le_two_mul_b_mul_D (hN (j.1 - 1) (by omega))
      have hm_real : (m : ℝ) ≤ 10 * (b N j.1 : ℝ) := by exact_mod_cast hm_le
      have hDj_real : (D j.1 : ℝ) = (D (j.1 - 1) : ℝ) ^ 6 := by
        have := D_succ (j.1 - 1)
        rw [Nat.sub_add_cancel hj_pos] at this
        exact_mod_cast this
      have hDprev_pos : (0 : ℝ) < (D (j.1 - 1) : ℝ) := Nat.cast_pos.mpr (D_pos _)
      have hDprev_ge : (2 : ℝ) ^ 36 ≤ (D (j.1 - 1) : ℝ) := by
        have : 2 ^ 36 ≤ D (j.1 - 1) := by rw [← D_zero_eq]; exact D_mono (Nat.zero_le _)
        exact_mod_cast this
      rw [div_le_iff₀ (pow_pos hb_prev_pos 5)]
      have hN5 : (N : ℝ) ^ 5 ≤ (2 * (b N (j.1 - 1) : ℝ) * (D (j.1 - 1) : ℝ)) ^ 5 :=
        pow_le_pow_left₀ (Nat.cast_nonneg _) hN_real 5
      have h1_mul : (3 : ℝ) ^ 9 * (N : ℝ) ^ 4 * (m : ℝ) * (D j.1 : ℝ) ≤
          3 ^ 9 * 10 * (N : ℝ) ^ 5 := by
        calc (3 : ℝ) ^ 9 * (N : ℝ) ^ 4 * (m : ℝ) * (D j.1 : ℝ)
            ≤ 3 ^ 9 * (N : ℝ) ^ 4 * (10 * (b N j.1 : ℝ)) * (D j.1 : ℝ) := by gcongr
          _ = 3 ^ 9 * 10 * (N : ℝ) ^ 4 * ((b N j.1 : ℝ) * (D j.1 : ℝ)) := by ring
          _ ≤ 3 ^ 9 * 10 * (N : ℝ) ^ 4 * (N : ℝ) := by gcongr
          _ = 3 ^ 9 * 10 * (N : ℝ) ^ 5 := by ring
      have h2_mul : (3 : ℝ) ^ 9 * 10 * (2 * (b N (j.1 - 1) : ℝ) * (D (j.1 - 1) : ℝ)) ^ 5 ≤
          (1 : ℝ) / 4 * (b N (j.1 - 1) : ℝ) ^ 5 * (D (j.1 - 1) : ℝ) ^ 6 := by
        have hconst : (3 : ℝ) ^ 9 * 10 * 2 ^ 5 ≤ (1 : ℝ) / 4 * (D (j.1 - 1) : ℝ) := by
          linarith [hDprev_ge, (by norm_num : (3 : ℝ) ^ 9 * 10 * 2 ^ 5 ≤ (1 : ℝ) / 4 * (2 : ℝ) ^ 36)]
        calc (3 : ℝ) ^ 9 * 10 * (2 * (b N (j.1 - 1) : ℝ) * (D (j.1 - 1) : ℝ)) ^ 5
            = ((3 : ℝ) ^ 9 * 10 * 2 ^ 5) * ((b N (j.1 - 1) : ℝ) ^ 5 * (D (j.1 - 1) : ℝ) ^ 5) := by ring
          _ ≤ ((1 : ℝ) / 4 * (D (j.1 - 1) : ℝ)) *
              ((b N (j.1 - 1) : ℝ) ^ 5 * (D (j.1 - 1) : ℝ) ^ 5) := by gcongr
          _ = (1 : ℝ) / 4 * (b N (j.1 - 1) : ℝ) ^ 5 * (D (j.1 - 1) : ℝ) ^ 6 := by ring
      have hDj_pos : (0 : ℝ) < (D j.1 : ℝ) := Nat.cast_pos.mpr (D_pos _)
      have hcomb : (3 : ℝ) ^ 9 * (N : ℝ) ^ 4 * (m : ℝ) * (D j.1 : ℝ) ≤
          (1 : ℝ) / 4 * (b N (j.1 - 1) : ℝ) ^ 5 * (D j.1 : ℝ) := by
        calc (3 : ℝ) ^ 9 * (N : ℝ) ^ 4 * (m : ℝ) * (D j.1 : ℝ)
            ≤ 3 ^ 9 * 10 * (N : ℝ) ^ 5 := h1_mul
          _ ≤ 3 ^ 9 * 10 * (2 * (b N (j.1 - 1) : ℝ) * (D (j.1 - 1) : ℝ)) ^ 5 := by gcongr
          _ ≤ (1 : ℝ) / 4 * (b N (j.1 - 1) : ℝ) ^ 5 * (D (j.1 - 1) : ℝ) ^ 6 := h2_mul
          _ = (1 : ℝ) / 4 * (b N (j.1 - 1) : ℝ) ^ 5 * (D j.1 : ℝ) := by rw [hDj_real]
      exact le_of_mul_le_mul_right hcomb hDj_pos
    have hm_rpos : (0 : ℝ) < (m : ℝ) := Nat.cast_pos.mpr hm_pos
    calc ((3 * (N : ℝ) / (m : ℝ)) ^ (2 * m) * (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ t) ^ 2
        = (3 * (N : ℝ) / (m : ℝ)) ^ (4 * m) * (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ (2 * t) := by
          rw [mul_pow, ← pow_mul, ← pow_mul]; ring_nf
      _ ≤ (3 * (N : ℝ) / (m : ℝ)) ^ (4 * m) * (3 * (m : ℝ) / (b N (j.1 - 1) : ℝ)) ^ (5 * m) := by
          gcongr
      _ = ((3 : ℝ) ^ 9 * (N : ℝ) ^ 4 * (m : ℝ) / ((b N (j.1 - 1) : ℝ) ^ 5)) ^ m := by
          rw [pow_mul, pow_mul, ← mul_pow]
          congr 1
          field_simp [hm_rpos.ne', hb_prev_pos.ne']
      _ ≤ ((1 : ℝ) / 4) ^ m := pow_le_pow_left₀ (by positivity) hbase m
      _ = (((1 : ℝ) / 2) ^ m) ^ 2 := by rw [← pow_mul, mul_comm, pow_mul]; norm_num
  have hle_abs := sq_le_sq.mp hsq
  rw [abs_of_nonneg (by positivity), abs_of_nonneg (by positivity)] at hle_abs
  exact le_trans hLHS hle_abs

/-- Existence of a realization `ω : Sample N k` whose bipartite graph has no 4-regular subgraph. -/
private lemma exists_four_regular_free_sample {N k : ℕ} (hk : 0 < k)
    (hN : ∀ i < k, 2 * D i ≤ N) :
    ∃ ω : Sample N k, ¬ HasTwoEdgeDisjointCyclesSameVertexSet (bipGraph N k ω) := by
  classical
  -- For each m ∈ Icc 4 N, define the unique largest j(m) (if any) with m ≤ 10 * b N j.1 and 0 < j.1
  let badFor (m : ℕ) : Finset (Sample N k) :=
    Finset.univ.filter (fun ω =>
      ∃ j : Fin k, 0 < j.1 ∧ m ≤ 10 * b N j.1 ∧
        (∀ i : Fin k, j.1 < i.1 → 10 * b N i.1 < m) ∧
        BadEvent N k m j ω)
  have hbadFor_card : ∀ m ∈ Finset.Icc 4 N,
      ((badFor m).card : ℝ) ≤ ((1 : ℝ) / 2) ^ m * (Fintype.card (Sample N k) : ℝ) := by
    intro m hm
    simp only [Finset.mem_Icc] at hm
    by_cases hex : ∃ j : Fin k, 0 < j.1 ∧ m ≤ 10 * b N j.1 ∧
        ∀ i : Fin k, j.1 < i.1 → 10 * b N i.1 < m
    · obtain ⟨j, hj_pos, hj_le, hj_max⟩ := hex
      -- j is unique for this m!
      have hj_uniq : ∀ j' : Fin k, m ≤ 10 * b N j'.1 →
          (∀ i : Fin k, j'.1 < i.1 → 10 * b N i.1 < m) → j' = j := by
        intro j' h1 h2
        apply Fin.ext
        rcases lt_trichotomy j'.1 j.1 with hlt | heq | hgt
        · exact absurd hj_le (not_le.mpr (h2 j hlt))
        · exact heq
        · exact absurd h1 (not_le.mpr (hj_max j' hgt))
      let t := (5 * m + 1) / 2
      let L_j : Finset (Σ i : Fin k, Fin (b N i.1)) := Finset.univ.filter (fun x => x.1.1 < j.1)
      have hLj_le : L_j.card ≤ N := by
        calc L_j.card ≤ Fintype.card (Σ i : Fin k, Fin (b N i.1)) := Finset.card_le_univ L_j
          _ = ∑ i : Fin k, b N i.1 := by simp [Fintype.card_sigma]
          _ ≤ N := sum_b_le_N hN
      -- Union bound over U ∈ powersetCard m univ, W ∈ powersetCard m L_j, T ∈ powersetCard t (U ×ˢ W)
      let allU := Finset.univ.powersetCard m (α := Fin N)
      let allW := L_j.powersetCard m
      have hsub : badFor m ⊆ allU.biUnion (fun U => allW.biUnion (fun W =>
          ((U ×ˢ W).powersetCard t).biUnion (fun T =>
            Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)))) := by
        intro ω hω
        simp only [badFor, Finset.mem_filter, Finset.mem_univ, true_and] at hω
        obtain ⟨j', -, hj'le, hj'max, U, W, T, hUc, hWc, hWL, hTsub, hTc, hTω⟩ := hω
        have hjeq := hj_uniq j' hj'le hj'max
        subst hjeq
        simp only [Finset.mem_biUnion, Finset.mem_powersetCard, Finset.mem_filter,
          Finset.mem_univ, true_and, allU, allW]
        refine ⟨U, ⟨Finset.subset_univ _, hUc⟩, W, ⟨?_, hWc⟩, T, ⟨hTsub, hTc⟩, hTω⟩
        intro x hx
        exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hWL x hx⟩
      have hcard_nat : (badFor m).card * (b N (j.1 - 1)) ^ t ≤
          Nat.choose N m * Nat.choose L_j.card m * Nat.choose (m * m) t *
            Fintype.card (Sample N k) := by
        have h1 : (badFor m).card ≤ ∑ U ∈ allU, ∑ W ∈ allW, ∑ T ∈ (U ×ˢ W).powersetCard t,
            (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card := by
          calc (badFor m).card
              ≤ (allU.biUnion (fun U => allW.biUnion (fun W =>
                  ((U ×ˢ W).powersetCard t).biUnion (fun T =>
                    Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2))))).card :=
                Finset.card_le_card hsub
            _ ≤ ∑ U ∈ allU, (allW.biUnion (fun W =>
                  ((U ×ˢ W).powersetCard t).biUnion (fun T =>
                    Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)))).card :=
                Finset.card_biUnion_le
            _ ≤ ∑ U ∈ allU, ∑ W ∈ allW, (((U ×ˢ W).powersetCard t).biUnion (fun T =>
                  Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2))).card :=
                Finset.sum_le_sum fun _ _ => Finset.card_biUnion_le
            _ ≤ ∑ U ∈ allU, ∑ W ∈ allW, ∑ T ∈ (U ×ˢ W).powersetCard t,
                  (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card :=
                Finset.sum_le_sum fun _ _ => Finset.sum_le_sum fun _ _ => Finset.card_biUnion_le
        calc (badFor m).card * (b N (j.1 - 1)) ^ t
            ≤ (∑ U ∈ allU, ∑ W ∈ allW, ∑ T ∈ (U ×ˢ W).powersetCard t,
                (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card) *
                (b N (j.1 - 1)) ^ t := Nat.mul_le_mul_right _ h1
          _ = ∑ U ∈ allU, ∑ W ∈ allW, ∑ T ∈ (U ×ˢ W).powersetCard t,
                (Finset.univ.filter (fun ω : Sample N k => ∀ e ∈ T, ω e.2.1 e.1 = e.2.2)).card *
                (b N (j.1 - 1)) ^ t := by
              simp_rw [Finset.sum_mul]
          _ ≤ ∑ U ∈ allU, ∑ W ∈ allW, ∑ _T ∈ (U ×ˢ W).powersetCard t,
                Fintype.card (Sample N k) := by
              apply Finset.sum_le_sum; intro U hU
              apply Finset.sum_le_sum; intro W hW
              apply Finset.sum_le_sum; intro T hT
              simp only [Finset.mem_powersetCard, allW] at hW hT
              rw [← hT.2]
              exact card_sample_satisfying_le hj_pos T (fun e he =>
                (Finset.mem_filter.mp (hW.1 (Finset.mem_product.mp (hT.1 he)).2)).2)
          _ = Nat.choose N m * Nat.choose L_j.card m * Nat.choose (m * m) t *
                Fintype.card (Sample N k) := by
              have hinner : ∀ U ∈ allU, ∀ W ∈ allW,
                  ∑ _T ∈ (U ×ˢ W).powersetCard t, Fintype.card (Sample N k) =
                  Nat.choose (m * m) t * Fintype.card (Sample N k) := by
                intro U hU W hW
                simp only [Finset.mem_powersetCard, allU, allW] at hU hW
                rw [Finset.sum_const, Finset.card_powersetCard, Finset.card_product, hU.2, hW.2,
                  smul_eq_mul]
              calc ∑ U ∈ allU, ∑ W ∈ allW, ∑ _T ∈ (U ×ˢ W).powersetCard t,
                      Fintype.card (Sample N k)
                  = ∑ U ∈ allU, ∑ _W ∈ allW,
                      Nat.choose (m * m) t * Fintype.card (Sample N k) :=
                    Finset.sum_congr rfl fun U hU => Finset.sum_congr rfl fun W hW => hinner U hU W hW
                _ = allU.card * (allW.card * (Nat.choose (m * m) t * Fintype.card (Sample N k))) := by
                    simp [Finset.sum_const]
                _ = Nat.choose N m * Nat.choose L_j.card m * Nat.choose (m * m) t *
                      Fintype.card (Sample N k) := by
                    simp only [allU, allW, Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]
                    ring
      have hcard_real : ((badFor m).card : ℝ) * ((b N (j.1 - 1) : ℝ) ^ t) ≤
          (Nat.choose N m : ℝ) * (Nat.choose N m : ℝ) * (Nat.choose (m * m) t : ℝ) *
            (Fintype.card (Sample N k) : ℝ) := by
        have hch : Nat.choose L_j.card m ≤ Nat.choose N m := Nat.choose_le_choose m hLj_le
        have hnat2 : (badFor m).card * (b N (j.1 - 1)) ^ t ≤
            Nat.choose N m * Nat.choose N m * Nat.choose (m * m) t * Fintype.card (Sample N k) :=
          le_trans hcard_nat (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _
            (Nat.mul_le_mul_left _ hch)))
        exact_mod_cast hnat2
      have hb_pos : (0 : ℝ) < (b N (j.1 - 1) : ℝ) ^ t :=
        pow_pos (Nat.cast_pos.mpr (b_pos_of_le (hN (j.1 - 1) (by omega)))) t
      rw [← le_div_iff₀ hb_pos] at hcard_real
      have hterm := badEvent_union_bound_term hN hm.1 hj_pos hj_le
      calc ((badFor m).card : ℝ)
          ≤ ((Nat.choose N m : ℝ) * (Nat.choose N m : ℝ) * (Nat.choose (m * m) t : ℝ) /
              ((b N (j.1 - 1) : ℝ) ^ t)) * (Fintype.card (Sample N k) : ℝ) := by
            simpa [mul_div_right_comm] using hcard_real
        _ ≤ ((1 : ℝ) / 2) ^ m * (Fintype.card (Sample N k) : ℝ) := by gcongr
    · have hemp : badFor m = ∅ := by
        ext ω
        simp only [badFor, Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty, iff_false]
        rintro ⟨j, hj1, hj2, hj3, -⟩
        exact hex ⟨j, hj1, hj2, hj3⟩
      rw [hemp]
      simp only [Finset.card_empty, Nat.cast_zero]
      positivity
  -- Sum over m ∈ Icc 4 N < Fintype.card (Sample N k)
  let totalBad : Finset (Sample N k) := (Finset.Icc 4 N).biUnion badFor
  have hΩ_pos : 0 < Fintype.card (Sample N k) := by
    have : Nonempty (Sample N k) := ⟨fun i _ => ⟨0, b_pos_of_le (hN i.1 i.2)⟩⟩
    exact Fintype.card_pos
  have htotal_lt : totalBad.card < Fintype.card (Sample N k) := by
    have h1 : (totalBad.card : ℝ) ≤ ∑ m ∈ Finset.Icc 4 N, ((badFor m).card : ℝ) := by
      exact_mod_cast Finset.card_biUnion_le
    have h2 : ∑ m ∈ Finset.Icc 4 N, ((badFor m).card : ℝ) ≤
        (∑ m ∈ Finset.Icc 4 N, ((1 : ℝ) / 2) ^ m) * (Fintype.card (Sample N k) : ℝ) := by
      rw [Finset.sum_mul]
      exact Finset.sum_le_sum hbadFor_card
    have h3 : (∑ m ∈ Finset.Icc 4 N, ((1 : ℝ) / 2) ^ m) * (Fintype.card (Sample N k) : ℝ) <
        1 * (Fintype.card (Sample N k) : ℝ) :=
      mul_lt_mul_of_pos_right (sum_half_pow_Icc_lt_one N) (Nat.cast_pos.mpr hΩ_pos)
    have hreal : (totalBad.card : ℝ) < (Fintype.card (Sample N k) : ℝ) := by linarith
    exact_mod_cast hreal
  have hne : (Finset.univ \ totalBad).Nonempty := by
    rw [← Finset.ne_empty_iff_nonempty]
    intro hemp
    have hsub : Finset.univ ⊆ totalBad := Finset.sdiff_eq_empty_iff_subset.mp hemp
    have := Finset.card_le_card hsub
    simp only [Finset.card_univ] at this
    omega
  obtain ⟨ω, hω⟩ := hne
  refine ⟨ω, fun hcyc => ?_⟩
  obtain ⟨S, E, hS, hE_sub, hE_verts, hdeg⟩ := four_regular_of_two_cycles hcyc
  obtain ⟨m, j, hm4, hmN, hj_pos, hj_le, hj_max, hbad⟩ :=
    badEvent_of_four_regular hk hN ω S E hS hE_sub hE_verts hdeg
  have hmem : ω ∈ totalBad := by
    simp only [totalBad, Finset.mem_biUnion, Finset.mem_Icc, badFor, Finset.mem_filter,
      Finset.mem_univ, true_and]
    exact ⟨m, ⟨hm4, hmN⟩, j, hj_pos, hj_le, hj_max, hbad⟩
  exact (Finset.mem_sdiff.mp hω).2 hmem

/-- Pushforward of a simple graph along an embedding preserves edge count and avoids
two edge-disjoint cycles on the same vertex set. -/
private def pushGraph {V W : Type*} (f : V ↪ W) (G : SimpleGraph V) : SimpleGraph W where
  Adj x y := ∃ a b, f a = x ∧ f b = y ∧ G.Adj a b
  symm := ⟨fun _ _ ⟨a, b, ha, hb, h⟩ => ⟨b, a, hb, ha, h.symm⟩⟩
  loopless := ⟨fun _ ⟨_, _, ha, hb, h⟩ => h.ne (f.injective (ha.trans hb.symm))⟩

private lemma pushGraph_edgeSet_ncard {V W : Type*} (f : V ↪ W) (G : SimpleGraph V) :
    (pushGraph f G).edgeSet.ncard = G.edgeSet.ncard := by
  let g : Sym2 V → Sym2 W := Sym2.map f
  have hg_inj : Function.Injective g := Sym2.map.injective f.injective
  have hg_img : g '' G.edgeSet = (pushGraph f G).edgeSet := by
    ext e
    induction e using Sym2.ind with
    | _ x y =>
      simp only [Set.mem_image, mem_edgeSet, g]
      constructor
      · rintro ⟨e', he', heq⟩
        induction e' using Sym2.ind with
        | _ a b =>
          rw [mem_edgeSet] at he'
          change s(f a, f b) = s(x, y) at heq
          simp only [Sym2.eq_iff] at heq
          rcases heq with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
          · exact ⟨a, b, rfl, rfl, he'⟩
          · exact ⟨b, a, rfl, rfl, he'.symm⟩
      · rintro ⟨a, b, rfl, rfl, hab⟩
        exact ⟨s(a, b), hab, rfl⟩
  rw [← hg_img, Set.ncard_image_of_injective _ hg_inj]

end PRSConstruction

section Asymptotic

/-- Clean walk pullback along `pushGraph f G`. -/
private def pushHom {V W : Type*} (f : V ↪ W) (G : SimpleGraph V) : G →g pushGraph f G where
  toFun := f
  map_rel' h := ⟨_, _, rfl, rfl, h⟩

private lemma pushHom_injective {V W : Type*} (f : V ↪ W) (G : SimpleGraph V) :
    Function.Injective (pushHom f G) := f.injective

private lemma walk_pullback {V W : Type*} (f : V ↪ W) (G : SimpleGraph V) :
    ∀ {x y : W} (r : (pushGraph f G).Walk x y) (a b : V), f a = x → f b = y →
      ∃ r' : G.Walk a b,
        r'.support.map f = r.support ∧ r'.edges.map (Sym2.map f) = r.edges := by
  intro x y r
  induction r with
  | nil =>
    intro a b ha hb
    have hab : a = b := f.injective (ha.trans hb.symm)
    subst hab
    exact ⟨Walk.nil, by simp [ha], by simp⟩
  | @cons x y z hxy r' ih =>
    intro a b ha hb
    obtain ⟨a', c, ha', hc, hac⟩ := hxy
    have haa' : a = a' := f.injective (ha.trans ha'.symm)
    subst haa'
    obtain ⟨r₀, hsupp, hedges⟩ := ih c b hc hb
    refine ⟨Walk.cons hac r₀, ?_, ?_⟩
    · simp [Walk.support_cons, ha, hsupp]; rfl
    · simp [Walk.edges_cons, ha, hc, hedges]; rfl

private lemma pushGraph_no_two_cycles' {V W : Type*}
    (f : V ↪ W) (G : SimpleGraph V)
    (hG : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G) :
    ¬ HasTwoEdgeDisjointCyclesSameVertexSet (pushGraph f G) := by
  intro ⟨u, v, p, q, hp, hq, hsupp, hdisj⟩
  -- Extract preimages of u and v
  have hu : ∃ a : V, f a = u := by
    cases p with
    | nil => exact absurd hp.ne_nil (by simp)
    | cons h _ => obtain ⟨a, _, ha, _, _⟩ := h; exact ⟨a, ha⟩
  have hv : ∃ b : V, f b = v := by
    cases q with
    | nil => exact absurd hq.ne_nil (by simp)
    | cons h _ => obtain ⟨b, _, hb, _, _⟩ := h; exact ⟨b, hb⟩
  obtain ⟨a, ha⟩ := hu
  obtain ⟨b, hb⟩ := hv
  obtain ⟨p', hp_supp, hp_edges⟩ := walk_pullback f G p a a ha ha
  obtain ⟨q', hq_supp, hq_edges⟩ := walk_pullback f G q b b hb hb
  apply hG
  refine ⟨a, b, p', q', ?_, ?_, ?_, ?_⟩
  · -- p'.IsCycle
    rw [Walk.isCycle_def] at hp ⊢
    rw [Walk.isTrail_def] at hp ⊢
    refine ⟨?_, ?_, ?_⟩
    · have hnd := hp.1
      rw [← hp_edges] at hnd
      exact List.Nodup.of_map _ hnd
    · intro hnil
      apply hp.2.1
      have hlen : p.edges.length = p'.edges.length := by
        rw [← hp_edges, List.length_map]
      rw [hnil] at hlen
      cases p with
      | nil => rfl
      | cons _ _ => simp at hlen
    · have hnd := hp.2.2
      rw [← hp_supp] at hnd
      cases hs : p'.support with
      | nil => simp
      | cons hd tl =>
        simp only [hs, List.map_cons, List.tail_cons] at hnd ⊢
        exact List.Nodup.of_map _ hnd
  · -- q'.IsCycle
    rw [Walk.isCycle_def] at hq ⊢
    rw [Walk.isTrail_def] at hq ⊢
    refine ⟨?_, ?_, ?_⟩
    · have hnd := hq.1
      rw [← hq_edges] at hnd
      exact List.Nodup.of_map _ hnd
    · intro hnil
      apply hq.2.1
      have hlen : q.edges.length = q'.edges.length := by
        rw [← hq_edges, List.length_map]
      rw [hnil] at hlen
      cases q with
      | nil => rfl
      | cons _ _ => simp at hlen
    · have hnd := hq.2.2
      rw [← hq_supp] at hnd
      cases hs : q'.support with
      | nil => simp
      | cons hd tl =>
        simp only [hs, List.map_cons, List.tail_cons] at hnd ⊢
        exact List.Nodup.of_map _ hnd
  · -- Same vertex set
    ext w
    have hfw : f w ∈ p.support ↔ f w ∈ q.support := by
      have := Set.ext_iff.mp hsupp (f w)
      simpa using this
    rw [← hp_supp, ← hq_supp, List.mem_map_of_injective f.injective,
      List.mem_map_of_injective f.injective] at hfw
    exact hfw
  · -- Disjoint edges
    intro e hep heq
    have hep' : Sym2.map f e ∈ p.edges := by
      rw [← hp_edges]
      exact List.mem_map_of_mem hep
    have heq' : Sym2.map f e ∈ q.edges := by
      rw [← hq_edges]
      exact List.mem_map_of_mem heq
    exact hdisj hep' heq'

/--
Pyber, Rödl, and Szemerédi [PRS95] constructed such a graph with $\gg n\log\log n$ edges.

Their graphs have no $4$-regular subgraph, and two edge-disjoint cycles with the same vertex set
form a $4$-regular graph [CJMM24].
-/
theorem erdos_585.variants.lower_bound :
    ∃ c : ℝ, 0 < c ∧ ∀ᶠ n : ℕ in atTop, ∃ G : SimpleGraph (Fin n),
      ¬ HasTwoEdgeDisjointCyclesSameVertexSet G ∧
      c * (n : ℝ) * Real.log (Real.log n) ≤ G.edgeSet.ncard := by
  refine ⟨(1 : ℝ) / 30, by norm_num, ?_⟩
  -- For sufficiently large n, choose k so that 2 * D (k - 1) ≤ N = n / 2 and k ≥ (1/10) * log(log n)
  have hev : ∀ᶠ n : ℕ in atTop, (2 : ℝ) ^ 40 ≤ (n : ℝ) ∧
      100 ≤ Real.log (Real.log (n : ℝ)) := by
    have h1 : ∀ᶠ n : ℕ in atTop, (2 : ℝ) ^ 40 ≤ (n : ℝ) :=
      (tendsto_natCast_atTop_atTop.eventually_ge_atTop _)
    have h2 : ∀ᶠ n : ℕ in atTop, 100 ≤ Real.log (Real.log (n : ℝ)) :=
      ((Real.tendsto_log_atTop.comp (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop)).eventually_ge_atTop 100)
    exact h1.and h2
  filter_upwards [hev] with n ⟨hn_large, hloglog⟩
  let N := n / 2
  have hN_ge : 2 * D 0 ≤ N := by
    have h2 : 2 ^ 38 ≤ n := by
      have : (2 : ℝ) ^ 38 ≤ (2 : ℝ) ^ 40 := by norm_num
      exact_mod_cast le_trans this hn_large
    rw [D_zero_eq]
    omega
  -- Choose k = max {m | ∀ i < m, 2 * D i ≤ N}, i.e., largest k with 2 * D (k - 1) ≤ N
  have hex_ub : ∃ m : ℕ, N < 2 * D m := by
    refine ⟨N, ?_⟩
    have h1 : N < 2 ^ N := Nat.lt_two_pow_self
    have h2 : N ≤ 6 ^ (N + 2) := by
      calc N ≤ 6 ^ N := Nat.le_of_lt (Nat.lt_pow_self (by decide : 1 < 6))
        _ ≤ 6 ^ (N + 2) := Nat.pow_le_pow_right (by decide) (by omega)
    have h3 : 2 ^ N ≤ D N := Nat.pow_le_pow_right (by decide) h2
    omega
  let k := Nat.find hex_ub
  have hk_spec : N < 2 * D k := Nat.find_spec hex_ub
  have hN_layers : ∀ i < k, 2 * D i ≤ N := fun i hi => not_lt.mp (Nat.find_min hex_ub hi)
  have hk_pos : 0 < k := by
    by_contra hk0
    have : k = 0 := by omega
    rw [this] at hk_spec
    omega
  -- Construct the 4-regular-free bipartite graph on BV N k
  obtain ⟨ω, hω⟩ := exists_four_regular_free_sample hk_pos hN_layers
  -- Embed BV N k into Fin n
  have hcard_BV : Fintype.card (BV N k) ≤ n := by
    rw [Fintype.card_sum, Fintype.card_fin, Fintype.card_sigma]
    simp only [Fintype.card_fin]
    have := sum_b_le_N hN_layers
    omega
  have hfin_emb : Nonempty (BV N k ↪ Fin n) :=
    Function.Embedding.nonempty_of_card_le (by simpa using hcard_BV)
  obtain ⟨emb⟩ := hfin_emb
  refine ⟨pushGraph emb (bipGraph N k ω), pushGraph_no_two_cycles' emb _ hω, ?_⟩
  rw [pushGraph_edgeSet_ncard, bipGraph_edgeSet_ncard]
  -- Lower bound k from N < 2 * D k = 2 * 2^(6^(k+2))
  have hN_pos : (0 : ℝ) < (N : ℝ) := by
    have : 1 ≤ N := by have := D_pos 0; omega
    exact_mod_cast this
  have hn_pos : (0 : ℝ) < (n : ℝ) := by
    have : 0 < n := by have := D_pos 0; omega
    exact_mod_cast this
  have hN_lb : (n : ℝ) / 3 ≤ (N : ℝ) := by
    have : 3 ≤ n := by
      have : (2 : ℝ) ^ 38 ≤ (n : ℝ) := le_trans (by norm_num) hn_large
      have : 2 ^ 38 ≤ n := by exact_mod_cast this
      omega
    have : n ≤ 3 * (n / 2) := by omega
    have hreal : (n : ℝ) ≤ 3 * (N : ℝ) := by exact_mod_cast this
    linarith
  -- From N < 2 * 2^(6^(k+2)) = 2^(6^(k+2) + 1), take log twice
  have hNk_real : (N : ℝ) < (2 : ℝ) ^ (6 ^ (k + 2) + 1) := by
    have : N < 2 ^ (6 ^ (k + 2) + 1) := by
      simpa [D, pow_succ, mul_comm] using hk_spec
    exact_mod_cast this
  have hlogN_lt : Real.log (N : ℝ) < ((6 ^ (k + 2) + 1 : ℕ) : ℝ) * Real.log 2 := by
    have := Real.log_lt_log hN_pos hNk_real
    rwa [Real.log_pow] at this
  have hlogN_ge : Real.log (n : ℝ) / 2 ≤ Real.log (N : ℝ) := by
    have hlog3 : Real.log 3 ≤ Real.log (n : ℝ) / 2 := by
      have hlog_n : Real.exp 100 ≤ Real.log (n : ℝ) := by
        have := Real.exp_le_exp.mpr hloglog
        rwa [Real.exp_log (by
          have : (1 : ℝ) < (n : ℝ) := by linarith [hn_large, (by norm_num : (1 : ℝ) < (2 : ℝ) ^ 40)]
          exact Real.log_pos this)] at this
      have h3 : Real.log 3 ≤ 2 := by
        have := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 3)
        linarith
      have he100 : (4 : ℝ) ≤ Real.exp 100 := by
        have := Real.add_one_le_exp (100 : ℝ)
        linarith
      linarith
    have hsub : Real.log ((n : ℝ) / 3) ≤ Real.log (N : ℝ) :=
      Real.log_le_log (by positivity) hN_lb
    rw [Real.log_div hn_pos.ne' (by norm_num)] at hsub
    linarith
  -- Since log 2 < 1 and 6^(k+2) + 1 ≤ 2 * 6^(k+2), we get log n / 2 < 2 * 6^(k+2),
  -- so log(log n) - log 4 < (k + 2) * log 6 < 2 * (k + 2)
  have hlogn_pos : (0 : ℝ) < Real.log (n : ℝ) := by
    have : (1 : ℝ) < (n : ℝ) := by
      linarith [hn_large, (by norm_num : (1 : ℝ) < (2 : ℝ) ^ 40)]
    exact Real.log_pos this
  have hlog2_lt1 : Real.log 2 < 1 := by
    have := Real.log_lt_sub_one_of_pos (by norm_num : (0 : ℝ) < 2) (by norm_num)
    linarith
  have h6_bound : Real.log (n : ℝ) / 4 < (6 : ℝ) ^ (k + 2) := by
    have h1 : Real.log (n : ℝ) / 2 < ((6 ^ (k + 2) + 1 : ℕ) : ℝ) * 1 := by
      have hpos : (0 : ℝ) < ((6 ^ (k + 2) + 1 : ℕ) : ℝ) := by positivity
      calc Real.log (n : ℝ) / 2 ≤ Real.log (N : ℝ) := hlogN_ge
        _ < ((6 ^ (k + 2) + 1 : ℕ) : ℝ) * Real.log 2 := hlogN_lt
        _ < ((6 ^ (k + 2) + 1 : ℕ) : ℝ) * 1 := mul_lt_mul_of_pos_left hlog2_lt1 hpos
    have h2 : ((6 ^ (k + 2) + 1 : ℕ) : ℝ) ≤ 2 * (6 : ℝ) ^ (k + 2) := by
      have : 1 ≤ 6 ^ (k + 2) := Nat.one_le_pow _ _ (by decide)
      push_cast
      have : (1 : ℝ) ≤ (6 : ℝ) ^ (k + 2) := by exact_mod_cast this
      linarith
    linarith
  have hloglog_lt : Real.log (Real.log (n : ℝ)) - Real.log 4 < ((k + 2 : ℕ) : ℝ) * Real.log 6 := by
    have := Real.log_lt_log (by positivity) h6_bound
    rw [Real.log_div hlogn_pos.ne' (by norm_num), Real.log_pow] at this
    exact this
  have hlog4_le : Real.log 4 ≤ 3 := by
    have := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 4)
    linarith
  have hlog6_lt : Real.log 6 < 2 := by
    -- log 6 = log 2 + log 3 < 0.7 + 1.1? Even easier: 6 < e^2 since e > 2.5 => e^2 > 6.25 > 6
    have he2 : (6 : ℝ) < Real.exp 2 := by
      have he1 : (2.5 : ℝ) < Real.exp 1 := by linarith [exp_at_one.1]
      rw [show (2 : ℝ) = (2 : ℕ) * (1 : ℝ) by ring, Real.exp_natCast_mul]
      nlinarith
    have := Real.log_lt_log (by norm_num) he2
    rwa [Real.log_exp] at this
  have hk_lb : Real.log (Real.log (n : ℝ)) / 10 ≤ (k : ℝ) := by
    have h1 : Real.log (Real.log (n : ℝ)) - 3 < ((k : ℝ) + 2) * 2 := by
      have hk2_pos : (0 : ℝ) < ((k + 2 : ℕ) : ℝ) := by positivity
      have h2 : ((k + 2 : ℕ) : ℝ) * Real.log 6 < ((k + 2 : ℕ) : ℝ) * 2 :=
        mul_lt_mul_of_pos_left hlog6_lt hk2_pos
      push_cast at h2 hloglog_lt
      linarith
    linarith
  have hmul : (1 : ℝ) / 30 * (n : ℝ) * Real.log (Real.log (n : ℝ)) ≤ (N : ℝ) * (k : ℝ) := by
    calc (1 : ℝ) / 30 * (n : ℝ) * Real.log (Real.log (n : ℝ))
        = ((n : ℝ) / 3) * (Real.log (Real.log (n : ℝ)) / 10) := by ring
      _ ≤ (N : ℝ) * (k : ℝ) := by
        apply mul_le_mul hN_lb hk_lb (by linarith) (by positivity)
  simpa [Nat.cast_mul] using hmul

end Asymptotic

end Erdos585

#print axioms Erdos585.erdos_585.variants.lower_bound

