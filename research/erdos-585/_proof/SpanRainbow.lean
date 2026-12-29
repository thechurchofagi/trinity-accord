/- Apache-2.0. One family works for every endpoint and every base path. -/
import SpanLoad
namespace Erdos585.Weave
open Finset SimpleGraph Switching
noncomputable section
open scoped Classical
variable {I J C : Type} [Fintype I] [DecidableEq I] 
    [DecidableEq C] {P : Matrix I I ℝ} {c : I → C}
    {a b : J → I} {N k r h : ℕ} {e B L : ℝ} {F : Finset I}

variable {μ : J → (Fin (N+1) → I) → ℝ}
    (f : Frame P c a b F N k r h e B L) (w : Law P a b N μ)

include f w in
lemma Law.close (x : J) (ω : Fin (N+1) → I) (hω : 0 < μ x ω)
    (t : Fin (N+1)) {b' : ℕ} (ht : ¬Middle b' t) :
    ∃ s < b', 0 < (P^s) (a x) (ω t) ∨ 0 < (P^s) (ω t) (b x) := by
  obtain ⟨hl,hr⟩ := Law.live f w x ω hω t
  unfold Middle at ht
  by_cases he : t.val < b'
  · exact ⟨_,he,.inl hl⟩
  exact ⟨N-t.val,by omega,.inr hr⟩

include f w in
lemma Law.no_near {x y : J} (hne : x ≠ y)
    {ω ν : Fin (N+1) → I} (hx : ω ∈ deck c F h (μ x)) (hy : ν ∈ deck c F h (μ y))
    (s t : Fin (N+1)) (he : c (ω s) = c (ν t)) : Middle r s := by
  by_contra hu
  obtain ⟨hx',_⟩ := (mem_filter.mp hx).2
  obtain ⟨hy',_,havoid⟩ := (mem_filter.mp hy).2
  obtain ⟨i,hi,pi⟩ := Law.close f w x ω hx' s hu
  have ht : ¬Middle h t := fun ht => havoid t ht (f.protectedNear x i hi _ _ pi he)
  obtain ⟨j,hj,pj⟩ := Law.close f w y ν hy' t ht
  exact f.early x y hne i j (hi.trans_le f.le) hj _ _ pi pj he

variable [Fintype J] [Fintype C] [Nonempty I] {T : ℝ}

include f w in
theorem Law.select (ht : 100 ≤ T) (hj : (Fintype.card J:ℝ) ≤ Real.exp T)
    (hs : (T^2+4)*(128*((N:ℝ)+1)^2*L) ≤ 1/4) :
    ∃ ω : J → Fin (N+1) → I, (∀ j, ω j ∈ deck c F h (μ j)) ∧
      (Set.univ : Set J).PairwiseDisjoint (fun j => colors c r (ω j)) := by
  classical
  have hl := f.pos
  have hs' : 64*((N:ℝ)+1)^2*L ≤ 1/2 := by
    nlinarith only [hs,mul_nonneg (sq_nonneg T)
      (show 0 ≤ 128*((N:ℝ)+1)^2*L by positivity), show 0 ≤ ((N:ℝ)+1)^2*L by positivity]
  let A := fun j => deck c F h (μ j)
  let M := fun j => ∑ ω ∈ A j, μ j ω
  let p := fun j ω => μ j ω/M j
  have hp (j : J) : 0 < M j := lt_of_lt_of_le (by norm_num) (Law.retain f w j hs')
  have norm (j : J) : ∑ ω ∈ A j, p j ω = 1 := by
    unfold p
    rw [← sum_div]
    exact div_self (hp j).ne'
  have hsize (j : J) (ω : Fin (N+1) → I) (_ : ω ∈ A j) : (#(colors c r ω):ℝ) ≤ (N:ℝ)+1 := by
    have ht := card_image_le (f:=c ∘ ω) (s:=univ.filter (Middle (N:=N) r))
    simpa [colors] using (Nat.cast_le (α:=ℝ)).mpr (ht.trans (card_le_univ _))
  have huse (z : C) : ∑ j, Link.hit (A j) (p j) (colors c r) z ≤ 64*((N:ℝ)+1)*L :=
    Law.condition f w z hs'
  have hbudget : (T^2+4)*(64*((N:ℝ)+1)*L * ((N:ℝ)+1)) ≤ 1/2 := by
    linarith only [hs]
  obtain ⟨ω,hω,hd,_⟩ := Link.low_congestion (V:=C) (I:=J) (K:=Empty)
    (Y:=fun _ => colors c r) (A:=A) (p:=p) (w:=fun _ _ => 0)
    (by linarith only [ht] : 2 ≤ T) (by positivity : 0 < 64*((N:ℝ)+1)*L)
    (by positivity : 0 < (N:ℝ)+1) hj (by simp; positivity)
    (fun i x _ => div_nonneg (w.nn _ _) (hp i).le) norm hsize huse
    (fun i => nomatch i) (fun i => nomatch i) hbudget
  exact ⟨ω,hω,hd⟩

include f in
theorem Frame.rainbow (ht : 100 ≤ T) (hj : (Fintype.card J:ℝ) ≤ Real.exp T)
    (hs : (T^2+4)*(128*((N:ℝ)+1)^2*L) ≤ 1/4) :
    ∃ ω : J → Fin (N+1) → I,
      (∀ j, ω j 0 = a j ∧ ω j (Fin.last N) = b j ∧
        ∀ t : Fin N, 0 < P (ω j t.castSucc) (ω j t.succ)) ∧
      ∀ j k t s, c (ω j t) = c (ω k s) → j = k ∧ t = s := by
  obtain ⟨μ,w⟩ := f.laws
  obtain ⟨ω,hω,hdis⟩ := Law.select f w ht hj hs
  refine ⟨ω,fun j => w.path j _ (mem_filter.mp (hω j)).2.1,?_⟩
  intro j k t s he
  by_cases hk : j = k
  · subst k
    have h := (mem_filter.mp (hω j)).2.2.1
    rcases lt_trichotomy t s with h'|h'|h'
    · exact (h t s h' he).elim
    · exact ⟨rfl,h'⟩
    · exact (h s t h' he.symm).elim
  have ht' := Law.no_near f w hk (hω j) (hω k) t s he
  have hs' := Law.no_near f w (Ne.symm hk) (hω k) (hω j) s t he.symm
  exact (disjoint_left.mp (hdis (Set.mem_univ j) (Set.mem_univ k) hk)
    ((mem_colors ..).mpr ⟨t,ht',he⟩) ((mem_colors ..).mpr ⟨s,hs',rfl⟩)).elim

#print axioms Law.select
#print axioms Frame.rainbow

end
end Erdos585.Weave
