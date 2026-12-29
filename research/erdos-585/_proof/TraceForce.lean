/- Apache-2.0. The last h transitions of each long record are forced
   by its endpoint and by the simultaneous prefix exposure. -/
import TraceClass
namespace Erdos585.Switching
open Finset SimpleGraph
noncomputable section
variable {I : Type} [DecidableEq I] {s : ℕ}
variable [Fintype I] {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {l : I ↪ V} {u h N M : ℕ}
    {law : Equiv.Perm I → ℝ} {δ : ℝ} {z : Fin s → I} {n : Fin s → ℕ}

structure TraceLaw (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (u h : ℕ) (law : Equiv.Perm I → ℝ) (δ : ℝ) : Prop where
  nn : ∀ σ, 0 ≤ law σ
  total : ∑ σ, law σ = 1
  low : 0 ≤ δ
  high : δ ≤ 1
  extend : ∀ R S : Finset I, Disjoint R S → Local H l u (R ∪ S) →
      ∀ f : I → I, (∑ σ ∈ history (R ∪ S) f, law σ) ≤
        δ^R.card * ∑ σ ∈ history S f, law σ
  rigid : ∀ σ τ, 0 < law σ → 0 < law τ → ∀ x, (σ^[h]) x = (τ^[h]) x →
    ∀ i ≤ h, (σ^[i]) x = (τ^[i]) x

lemma TraceLaw.force (a : TraceLaw H l u h law δ) {σ τ : Equiv.Perm I}
    (hσ : 0 < law σ) (hτ : 0 < law τ)
    (hn : ∀ i, h ≤ n i) (he : ∀ i, (τ^[n i]) (z i) = (σ^[n i]) (z i))
    (hp : τ ∈ prefixClass z (fun i => n i - h) σ) :
    τ ∈ prefixClass z n σ := by
  have hag (i : Fin s) (k : ℕ) (hk : k ≤ n i) : (τ^[k]) (z i) = (σ^[k]) (z i) := by
    by_cases hs : k ≤ n i - h
    · exact agree_prefix hp i k hs
    have hp' := agree_prefix hp i (n i - h) le_rfl
    have he' := he i
    have heq : (τ^[h]) ((σ^[n i-h]) (z i)) = (σ^[h]) ((σ^[n i-h]) (z i)) := by
      rw [← hp',← Function.iterate_add_apply,hp',← Function.iterate_add_apply,
        Nat.add_sub_of_le (hn i)]
      exact he'
    obtain ⟨m,hm⟩ := Nat.exists_eq_add_of_le' (le_of_not_ge hs)
    rw [hm,Function.iterate_add_apply,Function.iterate_add_apply,hp']
    exact a.rigid _ _ hτ hσ _ heq _ (by omega)
  refine mem_filter.mpr ⟨mem_univ _,?_⟩
  intro x hx
  obtain ⟨i,_,hi⟩ := mem_biUnion.mp hx
  obtain ⟨k,hk,rfl⟩ := mem_image.mp hi
  have hu := mem_range.mp hk
  have hq := hag i (k+1) hu
  rw [Function.iterate_succ_apply',Function.iterate_succ_apply',hag i k hu.le] at hq
  exact hq

theorem TraceLaw.exact_endpoints (a : TraceLaw H l u h law δ)
    (A : Finset (Equiv.Perm I)) (b : Fin s → I) (hn : ∀ i, h ≤ n i)
    (he : ∀ σ ∈ A, 0 < law σ ∧ Local H l u (traces z n σ) ∧
      #(traces z n σ) = ∑ i, n i ∧ ∀ i, (σ^[n i]) (z i) = b i) :
    ∑ σ ∈ A, law σ ≤ δ^(h*s) := by
  let m := fun i => n i - h
  apply prefix_bound (z:=z) (n:=m) a.nn a.total (pow_nonneg a.low _)
  intro σ hσ
  obtain ⟨hpos,hl,hc,hb⟩ := he σ hσ
  have hs : A ∩ prefixClass z m σ ⊆ prefixClass z n σ := by
    intro τ hτ
    obtain ⟨h₁,h₂⟩ := mem_inter.mp hτ
    exact a.force hpos (he τ h₁).1 hn (fun i => ((he τ h₁).2.2.2 i).trans (hb i).symm) h₂
  have hu : traces z m σ ⊆ traces z n σ := traces_sub fun _ => Nat.sub_le _ _
  have hc' : h*s ≤ #(traces z n σ \ traces z m σ) := by
    rw [card_sdiff_of_subset hu,hc]
    have ha : (∑ i, n i) = h*s + ∑ i, m i := by
      rw [show h*s = ∑ _ : Fin s, h by simp [mul_comm], ← sum_add_distrib]
      exact sum_congr rfl fun i _ => (Nat.add_sub_of_le (hn i)).symm
    have hm : #(traces z m σ) ≤ ∑ i, m i := traces_le
    omega
  have hue := sdiff_union_of_subset hu
  have hf := a.extend (traces z n σ \ traces z m σ) (traces z m σ)
    sdiff_disjoint (by rw [hue]; exact hl) σ
  rw [hue] at hf
  exact (sum_le_sum_of_subset_of_nonneg hs (fun i _ _ => a.nn i)).trans
    (hf.trans (mul_le_mul_of_nonneg_right (pow_le_pow_of_le_one a.low a.high hc')
      (sum_nonneg fun i _ => a.nn i)))

#print axioms TraceLaw.exact_endpoints
end
end Erdos585.Switching
