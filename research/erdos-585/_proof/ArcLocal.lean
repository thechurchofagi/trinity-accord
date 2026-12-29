/- Apache-2.0. Before the first long near-return, every small ball
   sees only indices in an interval of size at most its radius plus one. -/
import ArcLocalRigid
namespace Erdos585.Switching
open SimpleGraph Finset
variable {I V : Type} [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj] {h : ℕ}

theorem arc_ball_walk {v w : V} {q : ℕ} (hw : w ∈ Energy.ball H v q) :
    ∃ p : H.Walk w v, p.length ≤ q := by
  induction q generalizing w with
  | zero =>
    rw [Energy.ball,mem_singleton] at hw
    subst w
    exact ⟨.nil,le_rfl⟩
  | succ k ih =>
    rw [Energy.ball] at hw
    rcases (mem_filter.mp hw).2 with hs | ⟨b,hb,ha⟩
    · obtain ⟨p,hp⟩ := ih hs
      exact ⟨p,by omega⟩
    · obtain ⟨p,hp⟩ := ih hb
      exact ⟨Walk.cons ha p,Nat.succ_le_succ hp⟩

theorem arc_ball_in {v w : V} {q : ℕ} (p : H.Walk w v) (hp : p.length ≤ q) :
    w ∈ Energy.ball H v q := by
  induction q, hp using Nat.le_induction with
  | base => exact inside_ball p
  | succ n _ ih => exact Energy.grow H v n ih

theorem arc_ball_meet {v w z : V} {q R : ℕ}
    (hw : w ∈ Energy.ball H v q) (hz : z ∈ Energy.ball H v q) (hR : 2*q ≤ R) :
    z ∈ Energy.ball H w R := by
  obtain ⟨p,hp⟩ := arc_ball_walk hw
  obtain ⟨s,hs⟩ := arc_ball_walk hz
  exact arc_ball_in (s.append p.reverse) (by rw [Walk.length_append,Walk.length_reverse]; omega)

variable (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ i, H.Adj (l i) (r i)) (hg : Split.NoShort H (4*h+4))
    (σ : Equiv.Perm I) (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)
    (x : I) {j R u : ℕ}
    (hs : ∀ a b : ℕ, a+h ≤ b → b < j →
      l ((σ^[b]) x) ∉ Energy.ball H (l ((σ^[a]) x)) R)

include hsep hm hg he hf hs in
theorem arc_interval {v : V} {a b q : ℕ} (hq : 2*q ≤ h) (hR : 2*q ≤ R)
    (hb : b < j) (ha' : l ((σ^[a]) x) ∈ Energy.ball H v q)
    (hb' : l ((σ^[b]) x) ∈ Energy.ball H v q) :
    b ≤ a+q := by
  have hba : b < a+h :=
    lt_of_not_ge (fun h' => hs a b h' hb (arc_ball_meet ha' hb' hR))
  by_cases hx : b ≤ a
  · omega
  obtain ⟨s,hs'⟩ := arc_ball_walk ha'
  obtain ⟨w,hw⟩ := arc_ball_walk hb'
  obtain ⟨p,hp,hl,_⟩ := arc_path l r hsep hm hg σ he hf ((σ^[a]) x)
    (show b-a ≤ h by omega)
  have hx' : l ((σ^[b]) x) = l ((σ^[b-a]) ((σ^[a]) x)) := by
    rw [← Function.iterate_add_apply,Nat.sub_add_cancel (by omega : a ≤ b)]
  have hlen : 2*(b-a) ≤ (s.append w.reverse).length := by
    have hh : ∀ y : V, ∀ m : H.Walk (l ((σ^[a]) x)) y,
        m.length ≤ 2*q → y = l ((σ^[b-a]) ((σ^[a]) x)) → 2*(b-a) ≤ m.length := by
      rintro _ m hmr rfl
      rw [← hl]
      exact arc_shortest hg p m hp (by omega)
    exact hh _ _ (by rw [Walk.length_append,Walk.length_reverse]; omega) hx'
  rw [Walk.length_append,Walk.length_reverse] at hlen
  omega

variable [DecidableEq I]
include hsep hm hg he hf hs in
theorem arc_local_bound (v : V) (q : ℕ) (hq : 2*q ≤ h) (hR : 2*q ≤ R) :
    #(((range j).image (fun i => (σ^[i]) x)).filter
      fun y => l y ∈ Energy.ball H v q) ≤ q+1 := by
  let A := (range j).filter fun i => l ((σ^[i]) x) ∈ Energy.ball H v q
  have hsub : (((range j).image (fun i => (σ^[i]) x)).filter
      fun y => l y ∈ Energy.ball H v q) ⊆ A.image (fun i => (σ^[i]) x) := by
    intro y hy
    obtain ⟨hi,hv⟩ := mem_filter.mp hy
    obtain ⟨i,hij,rfl⟩ := mem_image.mp hi
    exact mem_image.mpr ⟨i,mem_filter.mpr ⟨hij,hv⟩,rfl⟩
  refine (card_le_card hsub).trans (card_image_le.trans ?_)
  rcases A.eq_empty_or_nonempty with hem|hne
  · simp [hem]
  let a := A.min' hne
  have ha := mem_filter.mp (A.min'_mem hne)
  have hI : A ⊆ Icc a (a+q) := by
    intro b hb
    obtain ⟨hb₁,hb₂⟩ := mem_filter.mp hb
    exact mem_Icc.mpr ⟨A.min'_le b hb,
      arc_interval l r hsep hm hg σ he hf x hs hq hR (mem_range.mp hb₁) ha.2 hb₂⟩
  exact (card_le_card hI).trans (by rw [Nat.card_Icc]; omega)

include hsep hm hg he hf hs in
theorem arc_local (hR : 2*u ≤ R) (hu : 2*u ≤ h) :
    Local H l u ((range j).image (fun i => (σ^[i]) x)) := by
  intro v q _ hq
  apply (arc_local_bound l r hsep hm hg σ he hf x hs v q (by omega) (by omega)).trans
  omega

#print axioms arc_interval
#print axioms arc_local_bound
#print axioms arc_local
end Erdos585.Switching
