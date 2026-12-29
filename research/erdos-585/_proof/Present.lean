/- Apache-2.0. Put a bipartite graph on its ambient unordered edge type. -/
import InduceCore
import State

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]

omit [DecidableEq V] in
private lemma link_sum (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (x y : Sym2 V → V) (he : ∀ i∈G.edgeFinset, s(x i,y i)=i)
    (p : V → V → ℝ) (h : ∀ v u, p v u = p u v) :
    (∑ i∈G.edgeFinset, p (x i) (y i)) =
      ∑ i : Links G right, p (leftEnd i) (rightEnd i) := by
  obtain ⟨hex,hinj⟩ := links_exact hs
  symm
  apply sum_bij (fun (i : Links G right) _ => s(Bands.leftEnd i,Bands.rightEnd i))
  · intro i _
    exact mem_edgeFinset.mpr (G.mem_edgeSet.mpr i.property.1)
  · intro i _ j _ heq
    exact hinj heq
  · intro e hh
    have ha : G.Adj (x e) (y e) := by
      rw [← G.mem_edgeSet,he e hh]
      exact mem_edgeFinset.mp hh
    obtain ⟨i,hi⟩ := (hex _ _).mp ha
    exact ⟨i,mem_univ _,hi.trans (he e hh)⟩
  · intro i _
    have hi : s(leftEnd i,rightEnd i) ∈ G.edgeFinset :=
      mem_edgeFinset.mpr (G.mem_edgeSet.mpr i.property.1)
    rcases Sym2.eq_iff.mp (he _ hi) with ⟨hx,hy⟩|⟨hx,hy⟩
    · rw [hx,hy]
    · rw [hx,hy,h (leftEnd i) (rightEnd i)]

theorem link_volume (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (x y : Sym2 V → V) (he : ∀ i∈G.edgeFinset, s(x i,y i)=i) (f : V → ℝ) :
    vol G.edgeFinset x y f = ∑ v, (G.degree v:ℝ)*(f v)^2 := by
  obtain ⟨hex,hinj⟩ := links_exact hs
  have hn (i : Links G right) : leftEnd i ≠ rightEnd i := i.property.1.ne
  rw [vol, link_sum G right hs x y he (fun v u => (f v)^2+(f u)^2) (fun _ _ => add_comm _ _),
    ← sum_oriented G leftEnd rightEnd hex hinj hn (fun v _ => (f v)^2)]
  apply sum_congr rfl
  intro v _
  have hv : (univ.filter fun u => G.Adj v u) = G.neighborFinset v := by
    ext u; simp [mem_neighborFinset]
  rw [← sum_filter,hv,sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree]

theorem gap_links_iff {C : ℝ} (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (x y : Sym2 V → V) (he : ∀ i∈G.edgeFinset, s(x i,y i)=i) :
    Poincare G.edgeFinset x y C ↔
    ∀ f : V → ℝ, ∃ a : ℝ, (∑ v, (G.degree v:ℝ)*(f v-a)^2) ≤
      C * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 := by
  have hen (f : V → ℝ) : en G.edgeFinset x y f =
      ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 :=
    link_sum G right hs x y he (fun v u => (f v-f u)^2) (by intro v u; ring)
  unfold Poincare
  simp only [link_volume G right hs x y he,hen]

theorem incident_weight (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    (he : ∀ i∈G.edgeFinset, s(x i,y i)=i) (w : Sym2 V → ℝ) (v : V) :
    (∑ i∈G.edgeFinset, w i*(grad x y (bit {v}) i)^2) =
      ∑ u∈G.neighborFinset v, w s(v,u) := by
  have had (e : Sym2 V) (h : e ∈ G.edgeFinset) : G.Adj (x e) (y e) := by
    rw [← G.mem_edgeSet,he e h]
    exact mem_edgeFinset.mp h
  let E := G.edgeFinset.filter (fun e => v ∈ e)
  calc
    _ = ∑ i∈E, w i := by
      rw [show E = G.edgeFinset.filter (fun e => v ∈ e) from rfl, sum_filter]
      apply sum_congr rfl
      intro i hi
      have hne := (had i hi).ne
      have hm : v ∈ i ↔ v = x i ∨ v = y i := by rw [← @Sym2.mem_iff V v (x i) (y i), he i hi]
      by_cases hx : x i = v
      · have hy : y i ≠ v := fun h => hne (hx.trans h.symm)
        simp [grad,bit,hx,hy,hm]
      · by_cases hy : y i = v
        · simp [grad,bit,hx,hy,hm]
        · simp [grad,bit,hx,hy,hm,Ne.symm hx,Ne.symm hy]
    _ = _ := by
      symm
      apply sum_bij (fun u _ => s(v,u))
      · intro u hu
        exact mem_filter.mpr ⟨mem_edgeFinset.mpr (G.mem_edgeSet.mpr ((G.mem_neighborFinset _ _).mp hu)),
          Sym2.mem_iff.mpr (.inl rfl)⟩
      · intro u _ z _ h
        rcases Sym2.eq_iff.mp h with ⟨_,e⟩|⟨a,b⟩
        · exact e
        · exact b.trans a
      · intro e hh
        obtain ⟨hh,hv⟩ := mem_filter.mp hh
        have hx := had e hh
        have h : v = x e ∨ v = y e := by
          rw [← @Sym2.mem_iff V v (x e) (y e), he e hh]; exact hv
        rcases h with h|h
        · rw [h]
          exact ⟨y e,(G.mem_neighborFinset _ _).mpr hx,he e hh⟩
        · rw [h]
          exact ⟨x e,(G.mem_neighborFinset _ _).mpr hx.symm,Sym2.eq_swap.trans (he e hh)⟩
      · intro _ _
        rfl

theorem present_edges {r C : ℝ} (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (b : V → V → B)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hr : 0 ≤ r) (hb : ∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ r)
    (hp : ∀ f : V → ℝ, ∃ a : ℝ, (∑ v, (G.degree v:ℝ)*(f v-a)^2) ≤
      C * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2) :
    ∃ x y : Sym2 V → V, (∀ i∈G.edgeFinset, s(x i,y i)=i) ∧
      (∀ i∈G.edgeFinset, ¬right (x i) ∧ right (y i)) ∧
      (∀ j, (↑(Split.deg G.edgeFinset (blockOf x y b) j):ℝ) ≤ r) ∧
      Poincare G.edgeFinset x y C ∧
      (∀ v, vol G.edgeFinset x y (bit {v})=(G.degree v:ℝ)) ∧
      ∀ (w : Sym2 V → ℝ) v, (∑ i∈G.edgeFinset, w i*(grad x y (bit {v}) i)^2) =
        ∑ u∈G.neighborFinset v, w s(v,u) := by
  let x (e : Sym2 V) := if right (firstEnd e) then lastEnd e else firstEnd e
  let y (e : Sym2 V) := if right (firstEnd e) then firstEnd e else lastEnd e
  have he (e : Sym2 V) (_ : e ∈ G.edgeFinset) : s(x e,y e) = e := by
    unfold x y
    split
    · exact Sym2.eq_swap.trans (ends_eq e)
    · exact ends_eq e
  have had (e : Sym2 V) (h : e ∈ G.edgeFinset) : G.Adj (x e) (y e) := by
    rw [← G.mem_edgeSet,he e h]
    exact mem_edgeFinset.mp h
  have hside (e : Sym2 V) (h : e ∈ G.edgeFinset) : ¬right (x e) ∧ right (y e) := by
    have hh := hs _ _ (had e h)
    by_cases hv : right (firstEnd e)
    · have h' : right (y e) := by simp [y,hv]
      exact ⟨fun h'' => (hh.mp h'') h',h'⟩
    · have h' : ¬right (x e) := by simp [x,hv]
      exact ⟨h',Classical.byContradiction (fun h'' => h' (hh.mpr h''))⟩
  refine ⟨x,y,he,hside,?_,(gap_links_iff G right hs x y he).mpr hp,?_,incident_weight G x y he⟩
  · rintro ⟨v,j⟩
    by_cases hv : right v
    · apply le_trans _ (hb v hv j)
      apply Nat.cast_le.mpr
      apply card_le_card_of_injOn x
      · intro e hh
        obtain ⟨hh,hj⟩ := mem_filter.mp hh
        obtain ⟨h₁,h₂⟩ := Prod.mk.inj hj
        refine mem_filter.mpr ⟨(G.mem_neighborFinset _ _).mpr ?_,?_⟩
        · rw [← h₁]; exact (had e hh).symm
        · rw [← h₁]; exact h₂
      · intro e hh i hi hx
        obtain ⟨hh,hj⟩ := mem_filter.mp hh
        obtain ⟨hi,hj'⟩ := mem_filter.mp hi
        have h₁ : y e = v := congrArg Prod.fst hj
        have h₂ : y i = v := congrArg Prod.fst hj'
        exact (he e hh).symm.trans (by rw [hx,h₁,← h₂,he i hi])
    · have hem : G.edgeFinset.filter (fun e => blockOf x y b e = (v,j)) = ∅ := by
        apply eq_empty_iff_forall_notMem.mpr
        intro e hh
        obtain ⟨hh,hj⟩ := mem_filter.mp hh
        have h₁ : y e = v := congrArg Prod.fst hj
        exact hv (h₁ ▸ (hside e hh).2)
      rw [Split.deg,hem,card_empty,Nat.cast_zero]
      exact hr
  · intro v
    rw [link_volume G right hs x y he,sum_eq_single v]
    · simp [bit]
    · intro u _ hne; simp [bit,hne]
    · simp

#print axioms gap_links_iff
#print axioms incident_weight
#print axioms present_edges
end Erdos585.Common
