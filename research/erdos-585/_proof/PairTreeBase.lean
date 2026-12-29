/- Apache-2.0. A positive off-diagonal move follows an unmatched
   edge and immediately returns to the left side along a matched edge.
   Short girth exclusion gives a unique such path at small times. -/
import WalkSequence

namespace Erdos585.Switching
open SimpleGraph Finset Matrix
variable {I V : Type} [Fintype I] [DecidableEq I] [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj]
  {Q : Matrix I I ℝ} {a : ℝ} {u : ℕ}

private theorem same_neighbor (hg : Split.NoShort H (4*u+4))
    {z x y : V} (hx : H.Adj z x) (hy : H.Adj z y)
    (p : H.Walk x y) (hp : z ∉ p.support) (hl : p.length ≤ 4*u+2) :
    x = y := by
  exact Bands.short_block H (fun _ => True) (fun _ x => x) (2*u+1)
    (fun v _ q hq hlen => ((hg v q hq).not_ge (by omega)).elim)
    z trivial x y hx hy p hp (by omega)

private theorem missing_neighbor (hg : Split.NoShort H (4*u+4))
    {z x y b : V} (hx : H.Adj z x) (hy : H.Adj z y) (hn : x ≠ y)
    (p : H.Walk x b) (hp : z ∉ p.support) (hl : p.length ≤ 4*u+2) :
    y ∉ p.support :=
  fun hm => hn (same_neighbor hg hx hy (p.takeUntil y hm)
    (fun h => hp (p.support_takeUntil_subset_support hm h))
    ((p.length_takeUntil_le_length hm).trans hl))

variable (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
  (hg : Split.NoShort H (4*u+4)) (hq : ∀ i j, 0 ≤ Q i j ∧ Q i j ≤ a)
  (hz : ∀ i, Q i i = 0) (he : ∀ i j, 0 < Q i j → H.Adj (l i) (r j))

omit [Fintype I] [DecidableEq I] in
include hm hg hz he in
private theorem safe_tail {i j t : I} {k : ℕ} (hk : k ≤ u)
    (hij : 0 < Q i j) (p : H.Walk (l j) (l t)) (hl : p.length = 2*k)
    (hp : r j ∉ p.support) (hsp : p.IsPath) :
    ∃ w : H.Walk (r j) (l t), w.length = 2*k+1 ∧ l i ∉ w.support ∧ w.IsPath := by
  have hne : j ≠ i := by rintro rfl; rw [hz] at hij; exact lt_irrefl _ hij
  have hadj := he i j hij
  have hli := missing_neighbor hg (hm j).symm hadj.symm
    (fun h => hne (l.injective h)) p hp (by omega)
  exact ⟨Walk.cons (hm j).symm p,by rw [Walk.length_cons, hl],
    by simp only [Walk.support_cons,List.mem_cons,not_or]; exact ⟨hadj.ne,hli⟩,
    (Walk.cons_isPath_iff _ _).mpr ⟨hsp,hp⟩⟩

include hsep hm hg hq hz he in
theorem single_route (k : ℕ) (hk : k ≤ u) (i t : I) (h : 0 < (Q^k) i t) :
    (Q^k) i t ≤ a^k ∧
    ∃ p : H.Walk (l i) (l t), p.length = 2*k ∧ r i ∉ p.support ∧
      (0 < k → i ≠ t) ∧ p.IsPath := by
  induction k generalizing i with
  | zero =>
    rw [pow_zero,Matrix.one_apply] at h
    have hij : i = t := by by_contra hn; simp [hn] at h
    subst t
    exact ⟨by simp,Walk.nil,by simp,by simp [(hsep i i).symm],by simp,Walk.IsPath.nil⟩
  | succ k ih =>
    have hq0 : ∀ x y, 0 ≤ Q x y := fun x y => (hq x y).1
    have term (j : I) (hj : Q i j * (Q^k) j t ≠ 0) :
        0 < Q i j ∧ (Q^k) j t ≤ a^k ∧
        ∃ v : H.Walk (r j) (l t), v.length = 2*k+1 ∧ l i ∉ v.support ∧ v.IsPath := by
      obtain ⟨h₁,h₂⟩ := mul_ne_zero_iff.mp hj
      have hpos := lt_of_le_of_ne (hq0 i j) (Ne.symm h₁)
      obtain ⟨hb,p,hp,hv,_,hsp⟩ := ih (by omega) j
        (lt_of_le_of_ne (pow_apply_nonneg hq0 k j t) (Ne.symm h₂))
      exact ⟨hpos,hb,safe_tail l r hm hg hz he (by omega) hpos p hp hv hsp⟩
    rw [pow_succ',Matrix.mul_apply] at h ⊢
    obtain ⟨j,_,hj⟩ := exists_ne_zero_of_sum_ne_zero h.ne'
    obtain ⟨hpos,hb,v,hv,hli,hsp⟩ := term j hj
    have ha := he i j hpos
    constructor
    · rw [sum_eq_single j _ (by simp),pow_succ']
      · exact mul_le_mul (hq i j).2 hb (pow_apply_nonneg hq0 _ _ _) ((hq i j).1.trans (hq i j).2)
      intro z _ hn
      by_contra hz'
      obtain ⟨hpos',_,w,hw,hl',_⟩ := term z hz'
      apply hn
      apply r.injective
      apply same_neighbor hg (he i z hpos') ha (w.append v.reverse)
      · simp [Walk.mem_support_append_iff,Walk.support_reverse,hli,hl']
      · rw [Walk.length_append,Walk.length_reverse]
        omega
    · have hne : j ≠ i := by rintro rfl; rw [hz] at hpos; exact lt_irrefl _ hpos
      have hri := missing_neighbor hg ha (hm i) (fun h => hne (r.injective h)) v hli (by omega)
      refine ⟨Walk.cons ha v, ?_, ?_, ?_, (Walk.cons_isPath_iff _ _).mpr ⟨hsp,hli⟩⟩
      · rw [Walk.length_cons]
        omega
      · simp [Walk.support_cons,hri,(hsep i i).symm]
      · intro _ hit
        exact hli (by rw [hit]; exact v.end_mem_support)

#print axioms single_route
end Erdos585.Switching
