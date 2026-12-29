/- Apache-2.0. Short alternating paths determine a unique matrix contribution.
   A path meeting each small ball in an interval cannot carry both ends. -/
import TurnStage

namespace Erdos585.Weave
open SimpleGraph Finset Switching
variable {V I C : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    {H : SimpleGraph V} [DecidableRel H.Adj] {u : ℕ}
    {l r : I ↪ V} {P : Matrix I I ℝ}

private theorem prism_skip {h : ℕ} (hg : Split.NoShort H (4*h+4))
    {z x y b : V} (hx : H.Adj z x) (hy : H.Adj z y) (hn : x ≠ y)
    (p : H.Walk x b) (hp : z ∉ p.support) (hl : p.length ≤ 4*h+2) :
    y ∉ p.support := by
  intro hm
  apply hn
  exact Bands.short_block H (fun _ => True) (fun _ x => x) (2*h+1)
    (fun v _ q hq _ => ((hg v q hq).not_ge (by omega)).elim)
    z trivial x y hx hy (p.takeUntil y hm)
    (fun hz => hp (p.support_takeUntil_subset_support hm hz))
    ((p.length_takeUntil_le_length hm).trans (by omega))

private theorem prism_power_nonneg (hP : ∀ i j, 0 ≤ P i j) (n : ℕ) (i j : I) :
    0 ≤ (P^n) i j := by
  induction n generalizing i with
  | zero => rw [pow_zero,Matrix.one_apply]; split <;> norm_num
  | succ n ih =>
    rw [pow_succ',Matrix.mul_apply]
    exact sum_nonneg fun k _ => mul_nonneg (hP i k) (ih k)

private theorem prism_first (hP : ∀ i j, 0 ≤ P i j) {n : ℕ} {i j : I}
    (hij : 0 < (P^(n+1)) i j) : ∃ k, 0 < P i k ∧ 0 < (P^n) k j := by
  rw [pow_succ',Matrix.mul_apply] at hij
  obtain ⟨k,_,hk⟩ := (sum_pos_iff_of_nonneg
    (fun k _ => mul_nonneg (hP i k) (prism_power_nonneg hP n k j))).mp hij
  exact ⟨k,(mul_pos_iff.mp hk).resolve_right (fun h => (hP i k).not_gt h.1)⟩

section
variable (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
    (hg : Split.NoShort H (4*(10000000*u)+4)) (hP : ∀ i j, 0 ≤ P i j)
    (hs : ∀ i j, 0 < P i j → H.Adj (r i) (l j) ∧ i ≠ j)

omit [Fintype I] [DecidableEq I] in
include hsep hm hg hs in
private theorem prism_extend {i j k : I} (hik : 0 < P i k)
    (p : H.Walk (r k) (r j)) (hp : p.IsPath)
    (hl : p.length ≤ 200*u) (hr : l k ∉ p.support) :
    ∃ q : H.Walk (r i) (r j), q.IsPath ∧ q.length = p.length+2 ∧ l i ∉ q.support ∧
      q.snd = l k ∧ s(r i,l k) ∈ q.edges := by
  obtain ⟨he,hne⟩ := hs i k hik
  have hn := prism_skip hg (hm k) he.symm
    (fun h' => hne (r.injective h'.symm)) p hr (by omega)
  let t := Walk.cons (hm k) p
  have ht : r i ∉ t.support := by simp [t,hn,he.ne]
  have ht' : t.length = p.length+1 := Walk.length_cons _ _
  have hb := prism_skip hg he (hm i).symm
    (fun h' => hne (l.injective h'.symm)) t ht (by omega)
  refine ⟨Walk.cons he t,(Walk.cons_isPath_iff ..).mpr
    ⟨(Walk.cons_isPath_iff ..).mpr ⟨hp,hr⟩,ht⟩,?_,?_,Walk.snd_cons ..,?_⟩
  · rw [Walk.length_cons,ht']
  · simp [hsep i i,hb]
  · simp

include hsep hm hg hP hs

private theorem prism_walk {n : ℕ} (hn : n ≤ 100*u) {i j : I} (hij : 0 < (P^n) i j) :
    ∃ p : H.Walk (r i) (r j), p.IsPath ∧ p.length = 2*n ∧ l i ∉ p.support := by
  induction n generalizing i with
  | zero =>
    by_cases he : i = j
    · subst j
      exact ⟨.nil,.nil,by simp,by simp [hsep]⟩
    · simp [he] at hij
  | succ n ih =>
    obtain ⟨k,hik,hkj⟩ := prism_first hP hij
    obtain ⟨p,hp,hl,hr⟩ := ih (by omega) hkj
    obtain ⟨q,hq,hlen,hout,_⟩ := prism_extend hsep hm hg hs hik p hp (by omega) hr
    exact ⟨q,hq,by omega,hout⟩

private theorem prism_via {n : ℕ} (hn : n+1 ≤ 100*u) {i j k : I}
    (hik : 0 < P i k) (hkj : 0 < (P^n) k j) :
    ∃ p : H.Walk (r i) (r j), p.IsPath ∧ p.length = 2*(n+1) ∧ p.snd = l k ∧
      s(r i,l k) ∈ p.edges := by
  obtain ⟨p,hp,hl,hr⟩ := prism_walk hsep hm hg hP hs (by omega) hkj
  obtain ⟨q,hq,hlen,_,ht⟩ := prism_extend hsep hm hg hs hik p hp (by omega) hr
  exact ⟨q,hq,by omega,ht⟩

theorem prism_bound {a : ℝ} (ha : ∀ i j, P i j ≤ a) :
    ∀ n, n ≤ 100*u → ∀ i j, (P^n) i j ≤ a^n := by
  intro n
  induction n with
  | zero =>
    intro _ i j
    rw [pow_zero,pow_zero,Matrix.one_apply]
    split <;> norm_num
  | succ n ih =>
    intro hn i j
    have ha' := (hP i j).trans (ha i j)
    by_cases hij : 0 < (P^(n+1)) i j
    · obtain ⟨k,hik,hkj⟩ := prism_first hP hij
      obtain ⟨p,hp,hl,hk,_⟩ := prism_via hsep hm hg hP hs hn hik hkj
      rw [pow_succ',Matrix.mul_apply,sum_eq_single_of_mem k (mem_univ _),pow_succ']
      · exact mul_le_mul (ha i k) (ih (by omega) k j) hkj.le ha'
      · intro b _ hne
        by_contra hb
        obtain ⟨hib,hbj⟩ := (mul_pos_iff.mp
          (lt_of_le_of_ne (mul_nonneg (hP i b) (prism_power_nonneg hP n b j))
            (Ne.symm hb))).resolve_right (fun h => (hP i b).not_gt h.1)
        obtain ⟨q,hq,hq',hb',_⟩ := prism_via hsep hm hg hP hs hn hib hbj
        apply hne
        apply l.injective
        rw [← hk,← hb',arc_unique hg p q hp hq (by omega)]
    · exact (le_of_not_gt hij).trans (pow_nonneg ha' _)
end

/-- The indices inside any ball of the prescribed radius form an interval. -/
def PrismInterval (H : SimpleGraph V) [DecidableRel H.Adj] (u : ℕ) (L : List V) : Prop :=
  ∀ (v : V) (a b c : ℕ) (hac : a ≤ c) (hcb : c ≤ b) (hb : b < L.length),
    L[a]'(by omega) ∈ Energy.ball H v (2000*u) →
    L[b] ∈ Energy.ball H v (2000*u) →
    L[c]'(by omega) ∈ Energy.ball H v (2000*u)

omit [Fintype I] [DecidableEq I] in
theorem prism_runInterval {σ : Equiv.Perm I} {i : I} {k : ℕ}
    (hb : ∀ (v : V) (a b c : ℕ), a ≤ c → c ≤ b → b < 2*(k+1) →
      runVertex l r σ i a ∈ Energy.ball H v (2000*u) →
      runVertex l r σ i b ∈ Energy.ball H v (2000*u) →
      runVertex l r σ i c ∈ Energy.ball H v (2000*u)) :
    PrismInterval H u (runList l r σ i k) := by
  intro v a b c hac hcb hlen
  simp only [runList,List.getElem_ofFn]
  exact hb v a b c hac hcb (by rwa [run_size] at hlen)

omit [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
private theorem prism_segment {x y : V} (q : H.Walk x y) (hq : q.IsPath)
    {a b : ℕ} (hab : a ≤ b) (hb : b ≤ q.length) :
    ∃ t : H.Walk (q.getVert a) (q.getVert b),
      t.IsPath ∧ t.length = b-a ∧ t.edges ⊆ q.edges := by
  have he : (q.take b).getVert a = q.getVert a := by
    rw [Walk.take_getVert,Nat.min_eq_right hab]
  refine ⟨((q.take b).drop a).copy he rfl,?_,?_,?_⟩
  · exact (Walk.isPath_copy ..).mpr ((hq.take b).drop a)
  · rw [Walk.length_copy,Walk.drop_length,Walk.take_length,Nat.min_eq_left hb]
  · rw [Walk.edges_copy]
    exact (((q.take b).isSubwalk_drop a).trans (q.isSubwalk_take b)).edges_subset

private theorem prism_span (hg : Split.NoShort H (4*(10000000*u)+4))
    {x y : V} (q : H.Walk x y) (hq : q.IsPath) (hint : PrismInterval H u q.support)
    {a b : ℕ} (hb : b ≤ q.length)
    (hb' : q.getVert b ∈ Energy.ball H (q.getVert a) (2000*u)) :
    b-a ≤ 2000*u := by
  by_contra! hlarge
  let c := a + 2000*u + 1
  have hac : a ≤ c := by unfold c; omega
  have hcb : c ≤ b := by unfold c; omega
  have hx := hint (q.getVert a) a b c hac hcb (by rw [Walk.length_support]; omega)
  simp only [Walk.support_getElem_eq_getVert] at hx
  have ha : q.getVert a ∈ Energy.ball H (q.getVert a) (2000*u) :=
    arc_ball_in .nil (by simp)
  obtain ⟨p,hp⟩ := arc_ball_walk (hx ha hb')
  obtain ⟨t,ht,hl,_⟩ := prism_segment q hq hac (hcb.trans hb)
  unfold c at hl
  have hshort := arc_shortest hg t p.reverse ht (by rw [Walk.length_reverse]; omega)
  rw [Walk.length_reverse] at hshort
  omega

private theorem prism_edges_ordered (hg : Split.NoShort H (4*(10000000*u)+4))
    {x y : V} (q : H.Walk x y) (hq : q.IsPath) (hint : PrismInterval H u q.support)
    {a b : ℕ} (hab : a ≤ b) (hb : b ≤ q.length)
    (p : H.Walk (q.getVert a) (q.getVert b)) (hp : p.IsPath) (hl : p.length ≤ 2000*u) :
    p.edges ⊆ q.edges := by
  have hlen := prism_span hg q hq hint hb
    (arc_ball_in p.reverse (by rwa [Walk.length_reverse]))
  obtain ⟨t,ht,hlt,hs⟩ := prism_segment q hq hab hb
  rw [arc_unique hg p t hp ht (by omega)]
  exact hs

theorem prism_edges (hg : Split.NoShort H (4*(10000000*u)+4))
    {x y z w : V} (q : H.Walk x y) (hq : q.IsPath) (hint : PrismInterval H u q.support)
    (hz : z ∈ q.support) (hw : w ∈ q.support)
    (p : H.Walk z w) (hp : p.IsPath) (hl : p.length ≤ 2000*u) :
    p.edges ⊆ q.edges := by
  obtain ⟨a,rfl,ha⟩ := Walk.mem_support_iff_exists_getVert.mp hz
  obtain ⟨b,rfl,hb⟩ := Walk.mem_support_iff_exists_getVert.mp hw
  rcases Nat.le_total a b with hab|hba
  · exact prism_edges_ordered hg q hq hint hab hb p hp hl
  · have hs := prism_edges_ordered hg q hq hint hba ha p.reverse hp.reverse
      (by rwa [Walk.length_reverse])
    intro e he
    exact hs (by simpa using he)

theorem prism_color (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
    (hg : Split.NoShort H (4*(10000000*u)+4)) (hP : ∀ i j, 0 ≤ P i j)
    (hs : ∀ i j, 0 < P i j → H.Adj (r i) (l j) ∧ i ≠ j)
    {s e : C → V} (color : I → C) (q : ∀ c, H.Walk (s c) (e c))
    (hp : ∀ c, (q c).IsPath) (hr : ∀ i, r i ∈ (q (color i)).support)
    (hf : ∀ i j, 0 < P i j → ∀ c, s(r i,l j) ∉ (q c).edges)
    (hb : ∀ c, PrismInterval H u (q c).support) :
    ∀ n, 0 < n → n ≤ 100*u → ∀ i j, 0 < (P^n) i j → color i ≠ color j := by
  rintro (_|n) hn hlen i j hij he
  · omega
  obtain ⟨k,hik,hkj⟩ := prism_first hP hij
  obtain ⟨p,hp',hl,_,hedge⟩ := prism_via hsep hm hg hP hs hlen hik hkj
  exact hf i k hik (color i) (prism_edges hg _ (hp _) (hb _) (hr i)
    (by rw [he]; exact hr j) p hp' (by omega) hedge)

#print axioms prism_bound
#print axioms prism_runInterval
#print axioms prism_edges
#print axioms prism_color
end Erdos585.Weave
