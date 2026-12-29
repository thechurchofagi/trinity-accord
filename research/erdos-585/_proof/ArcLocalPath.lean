/- Apache-2.0. Uniqueness of short paths, including alternating segments
   of a matching permutation. -/
import Lemma61
namespace Erdos585.Switching
open SimpleGraph Finset
variable {I V : Type} [Fintype V] [DecidableEq V]
  {H : SimpleGraph V} [DecidableRel H.Adj] {h : ℕ}

private theorem common_step (hg : Split.NoShort H (4*h+4))
    {z x y : V} (hx : H.Adj z x) (hy : H.Adj z y)
    (p : H.Walk x y) (hp : z ∉ p.support) (hl : p.length ≤ 4*h+2) :
    x = y := by
  exact Bands.short_block H (fun _ => True) (fun _ x => x) (2*h+1)
    (fun v _ q hq hlen => ((hg v q hq).not_ge (by omega)).elim)
    z trivial x y hx hy p hp (by omega)

private theorem skip_neighbor (hg : Split.NoShort H (4*h+4))
    {z x y b : V} (hx : H.Adj z x) (hy : H.Adj z y) (hn : x ≠ y)
    (p : H.Walk x b) (hp : z ∉ p.support) (hl : p.length ≤ 4*h+2) :
    y ∉ p.support :=
  fun hm => hn (common_step hg hx hy (p.takeUntil y hm)
    (fun h' => hp (p.support_takeUntil_subset_support hm h'))
    ((p.length_takeUntil_le_length hm).trans hl))

theorem arc_unique (hg : Split.NoShort H (4*h+4))
    {z b : V} (p q : H.Walk z b) (hp : p.IsPath) (hq : q.IsPath)
    (hl : p.length + q.length ≤ 4*h+4) : p = q := by
  induction p with
  | nil => symm; simpa using hq
  | @cons z x b hx p ih =>
    cases q with
    | nil => cases Walk.isPath_iff_nil.mp hp
    | @cons _ y _ hy q =>
      obtain ⟨hp',hz⟩ := (Walk.cons_isPath_iff ..).mp hp
      obtain ⟨hq',hz'⟩ := (Walk.cons_isPath_iff ..).mp hq
      simp only [Walk.length_cons] at hl
      have hxy : x = y := by
        apply common_step hg hx hy (p.append q.reverse)
        · simp [Walk.mem_support_append_iff,Walk.support_reverse,hz,hz']
        · rw [Walk.length_append,Walk.length_reverse]
          omega
      subst y
      rw [ih q hp' hq' (by omega)]

theorem arc_shortest (hg : Split.NoShort H (4*h+4))
    {z b : V} (p q : H.Walk z b) (hp : p.IsPath)
    (hl : p.length + q.length ≤ 4*h+4) : p.length ≤ q.length := by
  rw [arc_unique hg p q.bypass hp q.bypass_isPath
    ((Nat.add_le_add_left q.length_bypass_le_length _).trans hl)]
  exact q.length_bypass_le_length

variable (l r : I ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (hm : ∀ i, H.Adj (l i) (r i)) (hg : Split.NoShort H (4*h+4))
    (σ : Equiv.Perm I) (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)

include hsep hm hg he hf in
theorem arc_path (x : I) {k : ℕ} (hk : k ≤ h) :
    ∃ p : H.Walk (l x) (l ((σ^[k]) x)), p.IsPath ∧ p.length = 2*k ∧
      r x ∉ p.support ∧ (0 < k → p.snd = r (σ x)) := by
  induction k generalizing x with
  | zero => exact ⟨.nil,.nil,by simp,by simp [(hsep x x).symm],by simp⟩
  | succ k ih =>
    obtain ⟨p,hp,hl,hr,_⟩ := ih (σ x) (by omega)
    have hn := skip_neighbor hg (hm (σ x)).symm (he x).symm
      (fun h' => hf x (l.injective h')) p hr (by omega)
    let q := Walk.cons (hm (σ x)).symm p
    have hq : l x ∉ q.support := by simp [q,hn,(he x).ne]
    have hq' : q.length = 2*k+1 := by rw [show q = Walk.cons _ p from rfl,Walk.length_cons,hl]
    have hbad := skip_neighbor hg (he x) (hm x)
      (fun h' => hf x (r.injective h')) q hq (by omega)
    rw [Function.iterate_succ_apply]
    refine ⟨Walk.cons (he x) q,(Walk.cons_isPath_iff ..).mpr
      ⟨(Walk.cons_isPath_iff ..).mpr ⟨hp,hr⟩,hq⟩,?_,?_,?_⟩
    · rw [Walk.length_cons,hq']
      omega
    · simp only [Walk.support_cons,List.mem_cons,not_or]
      exact ⟨(hsep x x).symm,hbad⟩
    · intro _
      rw [Walk.snd_cons]

include hsep hm hg he hf in
theorem arc_no_return (x : I) {k : ℕ} (hk : 0 < k) (hkh : k ≤ h) :
    (σ^[k]) x ≠ x := by
  obtain ⟨p,hp,hl,_⟩ := arc_path l r hsep hm hg σ he hf x hkh
  intro heq
  have hnil := hp.nil_iff_eq.mpr (congrArg l heq.symm)
  have := hnil.length_eq_zero
  omega

#print axioms arc_unique
#print axioms arc_shortest
#print axioms arc_path
#print axioms arc_no_return
end Erdos585.Switching
