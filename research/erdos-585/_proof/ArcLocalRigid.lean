/- Apache-2.0. An alternating record is rigid once its endpoint is known. -/
import ArcLocalPath
namespace Erdos585.Switching
open SimpleGraph Finset
variable {I V : Type} [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj] {h : ℕ}

private theorem same_snd (hg : Split.NoShort H (4*h+4))
    {z a b : V} (p : H.Walk z a) (q : H.Walk z b) (he : a = b)
    (hp : p.IsPath) (hq : q.IsPath) (hl : p.length + q.length ≤ 4*h+4) :
    p.snd = q.snd := by
  subst b
  rw [arc_unique hg p q hp hq hl]

variable (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ i, H.Adj (l i) (r i)) (hg : Split.NoShort H (4*h+4))
    (σ : Equiv.Perm I) (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)

include hsep hm hg he hf in
theorem arc_rigid (τ : Equiv.Perm I) (he' : ∀ i, H.Adj (l i) (r (τ i)))
    (hf' : ∀ i, τ i ≠ i) (x : I) {k : ℕ} (hk : k ≤ h)
    (hs : (σ^[k]) x = (τ^[k]) x) :
    ∀ i ≤ k, (σ^[i]) x = (τ^[i]) x := by
  induction k generalizing x with
  | zero =>
    intro i hi
    rw [Nat.eq_zero_of_le_zero hi]
    rfl
  | succ k ih =>
    obtain ⟨p,hp,hl,_,h₁⟩ := arc_path l r hsep hm hg σ he hf x hk
    obtain ⟨q,hq,hl',_,h₂⟩ := arc_path l r hsep hm hg τ he' hf' x hk
    have hw := same_snd hg p q (congrArg l hs) hp hq (by omega)
    rw [h₁ (by omega),h₂ (by omega)] at hw
    have hfx := r.injective hw
    rw [Function.iterate_succ_apply,Function.iterate_succ_apply,hfx] at hs
    rintro (_|i) hi
    · rfl
    · rw [Function.iterate_succ_apply,Function.iterate_succ_apply,hfx]
      exact ih _ (by omega) hs i (by omega)

include hsep hm hg he hf in
theorem arc_fresh (x : I) {a b : ℕ} (hab : a < b) (hba : b ≤ a+h) :
    (σ^[b]) x ≠ (σ^[a]) x := by
  have h₁ : 0 < b-a := by omega
  have h₂ : b-a ≤ h := by omega
  have hn := arc_no_return l r hsep hm hg σ he hf ((σ^[a]) x) h₁ h₂
  rw [← Function.iterate_add_apply,Nat.sub_add_cancel hab.le] at hn
  exact hn

include hsep hm hg he hf in
theorem arc_injective (x : I) {k : ℕ} (hk : k ≤ h+1) :
    Set.InjOn (fun i => (σ^[i]) x) ↑(range k) := by
  intro a ha b hb heq
  have h₁ := mem_range.mp ha
  have h₂ := mem_range.mp hb
  rcases lt_trichotomy a b with hlt|he'|hgt
  · exact (arc_fresh l r hsep hm hg σ he hf x hlt (by omega) heq.symm).elim
  · exact he'
  · exact (arc_fresh l r hsep hm hg σ he hf x hgt (by omega) heq).elim

#print axioms arc_rigid
#print axioms arc_fresh
#print axioms arc_injective
end Erdos585.Switching
