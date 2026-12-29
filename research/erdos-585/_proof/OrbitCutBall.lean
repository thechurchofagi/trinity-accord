/- Apache-2.0. Contiguous intersection of a surviving segment with a tree ball. -/
import OrbitCutRecord
namespace Erdos585.Switching
open SimpleGraph Finset
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {σ : Equiv.Perm I} {H : SimpleGraph V} [DecidableRel H.Adj]
    {cut U : Finset I} {n : ↥U → ℕ}
    {l r : I ↪ V} {h L R : ℕ}

private theorem walk_ball {u v z : V} {q : ℕ} (p : H.Walk u v)
    (hl : p.length ≤ q) (hz : z ∈ p.support) : z ∈ Energy.ball H v q :=
  arc_ball_in (p.dropUntil z hz) ((p.length_dropUntil_le_length hz).trans hl)

private theorem path_ball {u w v z : V} {q : ℕ} (p : H.Walk u w) (hp : p.IsPath)
    (hu : u ∈ Energy.ball H v q) (hw : w ∈ Energy.ball H v q)
    (hl : p.length + 2*q ≤ 4*h+4) (hg : Split.NoShort H (4*h+4))
    (hz : z ∈ p.support) : z ∈ Energy.ball H v q := by
  obtain ⟨s,hs⟩ := arc_ball_walk hu
  obtain ⟨t,ht⟩ := arc_ball_walk hw
  let m := s.append t.reverse
  have hm : m.length ≤ 2*q := by
    unfold m
    rw [Walk.length_append,Walk.length_reverse]
    omega
  have heq := arc_unique hg p m.bypass hp m.bypass_isPath
    ((Nat.add_le_add_left (m.length_bypass_le_length.trans hm) _).trans hl)
  rw [heq] at hz
  have hmz := m.support_bypass_subset_support hz
  unfold m at hmz
  rw [Walk.mem_support_append_iff] at hmz
  rcases hmz with ha|hb
  · exact walk_ball s hs ha
  · exact walk_ball t ht (by simpa using hb)

theorem record_interval (hc : RecordCut H l σ cut h L R)
    (hsep : ∀ i j, l i ≠ r j) (hm : ∀ i, H.Adj (l i) (r i))
    (hg : Split.NoShort H (4*h+4))
    (he : ∀ i, H.Adj (l i) (r (σ i))) (hf : ∀ i, σ i ≠ i)
    (hu : cut ⊆ U) (hs : CutRuns σ U n) (hb : ∀ i, n i + 1 ≤ 4*L)
    (i : ↥U) {v : V} {q : ℕ} (hq : 2*(q+1) ≤ h) (hR : 2*(q+1) ≤ R)
    {a b c : ℕ} (hac : a ≤ c) (hcb : c ≤ b) (hb' : b < 2*(n i+1))
    (hva : runVertex l r σ i a ∈ Energy.ball H v q)
    (hvb : runVertex l r σ i b ∈ Energy.ball H v q) :
    runVertex l r σ i c ∈ Energy.ball H v q := by
  have hspan := record_span hc hsep hm hg he hf hu hs hb i hq hR (by omega) hb' hva hvb
  let f (s : Fin (b-a+1)) := runVertex l r σ i (a+s.val)
  have hfi : Function.Injective f := by
    intro j k hj
    have hkj := hs.vertex_unique hsep i i (a+j.val) (a+k.val) (by omega) (by omega) hj
    exact Fin.ext (Nat.add_left_cancel hkj.2)
  have hn : List.ofFn f ≠ [] := by
    intro hnil
    have hlen := List.length_ofFn (f:=f)
    rw [hnil,List.length_nil] at hlen
    omega
  have hchain : (List.ofFn f).IsChain H.Adj := by
    apply List.isChain_iff_getElem.mpr
    intro k hk
    rw [List.length_ofFn] at hk
    have hc' := List.isChain_iff_getElem.mp (hs.steps l r i) (a+k) (by rw [run_size]; omega)
    simp only [runList,List.getElem_ofFn,f, Nat.add_assoc] at hc' ⊢
    rcases hc' with ⟨u,h₁,h₂⟩|⟨u,_,h₁,h₂⟩
    · rw [h₁,h₂]
      exact (hm _).symm
    · rw [h₁,h₂]
      exact he _
  let p := Walk.ofSupport _ hn hchain
  have hsupp : p.support = List.ofFn f := Walk.support_ofSupport hn hchain
  have hlen := p.length_support
  rw [hsupp,List.length_ofFn] at hlen
  apply path_ball p _ _ _ (by omega) hg
  · rw [hsupp,List.mem_ofFn]
    refine ⟨⟨c-a,by omega⟩,?_⟩
    simp [f,Nat.add_sub_of_le hac]
  · rw [Walk.isPath_def,hsupp,List.nodup_ofFn]
    exact hfi
  · rw [List.head_ofFn]
    exact hva
  · rw [List.getLast_ofFn]
    simpa [f,Nat.add_sub_of_le (hac.trans hcb)] using hvb

#print axioms record_interval
end
end Erdos585.Switching
