/- Apache-2.0. A short cycle in the final subgraph would have two distinct
   edges in a common right block. -/
import Lemma54

namespace Erdos585.Common
open Bands Energy Finset SimpleGraph

/-- Rotate a cycle to a right vertex. Its first and last edges belong to
    the same block by the host condition, contradicting the final cap. -/
theorem no_short {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj] {F : Finset (Sym2 V)}
    {x y : Sym2 V → V} {right : V → Prop} {b : V → V → B} {g₀ : ℕ}
    (hF : F ⊆ G.edgeFinset)
    (hxy : ∀ i ∈ F, s(x i,y i) = i)
    (hside : ∀ i ∈ F, ¬right (x i) ∧ right (y i))
    (hcycle : ∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ g₀ →
      ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z)
    (hsize : ∀ c, Split.deg F (blockOf x y b) c ≤ 1) :
    Split.NoShort (Split.sub F) g₀ := by
  intro o p hp
  by_contra! hl
  have edge {u : V} {q : (Split.sub F).Walk u u} {i : Sym2 V} (hi : i ∈ q.edges) :
      i ∈ F := by
    have he := q.edges_subset_edgeSet hi
    rw [Split.sub,edgeSet_fromEdgeSet] at he
    exact he.1
  let e := s(o,p.snd)
  have he : e ∈ p.edges := Walk.mk_start_snd_mem_edges hp.not_nil
  have heF := edge he
  let v := y e
  have hv : right v := (hside e heF).2
  have hvp : v ∈ p.support := by
    apply Walk.mem_support_of_mem_edges he
    rw [← hxy e heF]
    exact Sym2.mem_iff.mpr (.inr rfl)
  let q := p.rotate v hvp
  have hq : q.IsCycle := hp.rotate hvp
  have hlen : q.length ≤ g₀ := by rw [show q.length = p.length from p.length_rotate v hvp]; exact hl
  have h₁ : s(v,q.snd) ∈ q.edges := Walk.mk_start_snd_mem_edges hq.not_nil
  have h₂ : s(v,q.penultimate) ∈ q.edges := by
    rw [Sym2.eq_swap]
    exact Walk.mk_penultimate_end_mem_edges hq.not_nil
  have hle := Split.sub_le hF
  have hb := hcycle v hv (q.mapLe hle) (hq.mapLe hle) (by simpa using hlen)
  rw [Walk.edges_mapLe_eq_edges] at hb
  have hlabel (a : V) (ha : s(v,a) ∈ q.edges) : blockOf x y b s(v,a) = (v,b v a) := by
    have h := edge ha
    rcases Sym2.eq_iff.mp (hxy _ h) with ⟨hx,_⟩ | ⟨hx,hy⟩
    · exact ((hside _ h).1 (hx.symm ▸ hv)).elim
    · rw [blockOf,hx,hy]
  have heq : s(v,q.snd) = s(v,q.penultimate) := by
    apply card_le_one_iff.mp (hsize (v,b v q.snd)) (mem_filter.mpr ⟨edge h₁,hlabel _ h₁⟩)
    exact mem_filter.mpr ⟨edge h₂,by rw [hlabel _ h₂,hb _ _ h₁ h₂]⟩
  apply hq.snd_ne_penultimate
  rcases Sym2.eq_iff.mp heq with h | h
  · exact h.2
  · exact h.2.trans h.1

#print axioms no_short
end Erdos585.Common
