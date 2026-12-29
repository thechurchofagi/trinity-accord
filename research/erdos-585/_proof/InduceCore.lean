/- Apache-2.0. Restricting the induced expanding core to its own vertex type. -/
import State
import Graph54

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {d g₀ : ℕ} {r T : ℝ}

omit [DecidableEq V] in
theorem induce_structure (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) (b : V → V → B)
    (hv : (Fintype.card V : ℝ) ≤ Real.exp T)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (hcy : Cycles G right b g₀)
    (hb : ∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ r)
    (A : Finset V) :
    let J := G.induce (↑A : Set V)
    let R := fun v : ↥A => right v.val
    let b' := fun v u : ↥A => b v.val u.val
    (Fintype.card ↥A : ℝ) ≤ Real.exp T ∧
    (∀ v u, J.Adj v u → (R v ↔ ¬R u)) ∧
    (∀ v, R v → ∀ j, (↑((J.neighborFinset v).filter (fun u => b' v u = j)).card:ℝ) ≤ r) ∧
    Cycles J R b' g₀ := by
  intro J R b'
  refine ⟨?_,fun v u h => hs v.val u.val h,?_,?_⟩
  · rw [Fintype.card_coe]
    exact (Nat.cast_le.mpr (card_le_univ A)).trans hv
  · intro v h j
    apply le_trans _ (hb v.val h j)
    apply Nat.cast_le.mpr
    apply card_le_card_of_injOn Subtype.val _ Subtype.val_injective.injOn
    intro u hu
    obtain ⟨ha,hb'⟩ := mem_filter.mp hu
    exact mem_filter.mpr ⟨(G.mem_neighborFinset _ _).mpr ((J.mem_neighborFinset v u).mp ha),hb'⟩
  · intro v hrv p hp hl a z ha hz
    let e : J ↪g G := Embedding.induce (↑A : Set V)
    have h : (p.map e.toHom).IsCycle := hp.map e.injective
    apply hcy (e.toHom v) hrv _ h (by rw [Walk.length_map]; exact hl) (e.toHom a) (e.toHom z)
    · rw [Walk.edges_map]
      exact List.mem_map.mpr ⟨_,ha,rfl⟩
    · rw [Walk.edges_map]
      exact List.mem_map.mpr ⟨_,hz,rfl⟩

private lemma edge_restricted (G : SimpleGraph V) [DecidableRel G.Adj]
    (A : Finset V) (v u : ↥A) (h : G.Adj v.val u.val) :
    s(v.val,u.val) ∈ edgesOn G A := by
  refine mem_filter.mpr ⟨mem_edgeFinset.mpr (G.mem_edgeSet.mpr h),?_⟩
  rcases Sym2.eq_iff.mp (ends_eq s(v.val,u.val)) with ⟨hx,hy⟩|⟨hx,hy⟩
  · rw [hx,hy]
    exact ⟨v.property,u.property⟩
  · rw [hx,hy]
    exact ⟨u.property,v.property⟩

theorem degree_induced (G : SimpleGraph V) [DecidableRel G.Adj] (A : Finset V)
    (v : ↥A) : (G.induce (↑A : Set V)).degree v = localDeg G A v.val := by
  let J := G.induce (↑A : Set V)
  rw [← J.card_neighborFinset_eq_degree,localDeg]
  apply card_bij (fun u _ => s(v.val,u.val))
  · intro u hu
    exact mem_filter.mpr ⟨edge_restricted G A v u ((J.mem_neighborFinset v u).mp hu),
      Sym2.mem_iff.mpr (.inl rfl)⟩
  · intro u _ z _ h
    rcases Sym2.eq_iff.mp h with ⟨_,he⟩|⟨ha,hb⟩
    · exact Subtype.ext he
    · exact Subtype.ext (hb.trans ha)
  · intro e he
    obtain ⟨he,hv⟩ := mem_filter.mp he
    obtain ⟨he,hx,hy⟩ := mem_filter.mp he
    have ha : G.Adj (firstEnd e) (lastEnd e) := by
      rw [← G.mem_edgeSet,ends_eq]
      exact mem_edgeFinset.mp he
    have h : v.val = firstEnd e ∨ v.val = lastEnd e := by
      rw [← @Sym2.mem_iff V v.val (firstEnd e) (lastEnd e), ends_eq]
      exact hv
    rcases h with h|h
    · refine ⟨⟨_,hy⟩,(J.mem_neighborFinset _ _).mpr ?_,?_⟩
      · change G.Adj v.val (lastEnd e)
        rwa [h]
      · change s(v.val,lastEnd e) = e
        rw [h,ends_eq]
    · refine ⟨⟨_,hx⟩,(J.mem_neighborFinset _ _).mpr ?_,?_⟩
      · change G.Adj v.val (firstEnd e)
        rw [h]; exact ha.symm
      · change s(v.val,firstEnd e) = e
        rw [h,Sym2.eq_swap,ends_eq]

private lemma induced_energy (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (A : Finset V)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (f : V → ℝ) :
    let J := G.induce (↑A : Set V)
    let R := fun v : ↥A => right v.val
    en (edgesOn G A) firstEnd lastEnd f =
      ∑ i : Links J R, (f (leftEnd i).val - f (rightEnd i).val)^2 := by
  intro J R
  have hside (v u : ↥A) : J.Adj v u → (R v ↔ ¬R u) := hs _ _
  obtain ⟨hex,hinj⟩ := links_exact hside
  symm
  apply sum_bij (fun i _ => s((leftEnd i).val,(rightEnd i).val))
  · intro i _
    exact edge_restricted G A (leftEnd i) (rightEnd i) i.property.1
  · intro i _ j _ h
    apply hinj
    rcases Sym2.eq_iff.mp h with ⟨hx,hy⟩|⟨hx,hy⟩
    · exact Sym2.eq_iff.mpr (.inl ⟨Subtype.ext hx,Subtype.ext hy⟩)
    · exact Sym2.eq_iff.mpr (.inr ⟨Subtype.ext hx,Subtype.ext hy⟩)
  · intro e he
    obtain ⟨he,hx,hy⟩ := mem_filter.mp he
    have ha : G.Adj (firstEnd e) (lastEnd e) := by
      rw [← G.mem_edgeSet,ends_eq]
      exact mem_edgeFinset.mp he
    obtain ⟨i,hi⟩ := (hex ⟨_,hx⟩ ⟨_,hy⟩).mp ha
    refine ⟨i,mem_univ _,?_⟩
    have hh := congrArg (Sym2.map (fun v : ↥A => v.val)) hi
    simpa only [Sym2.map_mk,ends_eq] using hh
  · intro i _
    rcases Sym2.eq_iff.mp (ends_eq s((leftEnd i).val,(rightEnd i).val)) with
      ⟨hx,hy⟩|⟨hx,hy⟩
    · rw [hx,hy]
    · rw [hx,hy]; ring

theorem induced_gap (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (A : Finset V)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) {C : ℝ}
    (hp : Poincare (edgesOn G A) firstEnd lastEnd C) :
    let J := G.induce (↑A : Set V)
    let R := fun v : ↥A => right v.val
    ∀ f : ↥A → ℝ, ∃ a : ℝ, (∑ v, (J.degree v:ℝ)*(f v-a)^2) ≤
      C * ∑ i : Links J R, (f (leftEnd i)-f (rightEnd i))^2 := by
  intro J R f
  let g : V → ℝ := fun v => if hv : v ∈ A then f ⟨v,hv⟩ else 0
  have hgf (v : ↥A) : g v.val = f v := by simp [g,v.property]
  obtain ⟨a,ha⟩ := hp g
  refine ⟨a,?_⟩
  rw [volume_eq,← sum_attach A,attach_eq_univ,induced_energy G right A hs g] at ha
  simp only [hgf,← degree_induced G A] at ha
  exact ha

omit [DecidableEq V] in
private lemma choose_radius (hT : 1 ≤ T) (hv : (Fintype.card V : ℝ) ≤ Real.exp T) :
    ∃ k : ℕ, Fintype.card V ≤ 2^k ∧ 72*((k:ℝ)+1)^2 ≤ 5000*T^2 := by
  let k := ⌈2*T⌉₊
  have hl : 2*T ≤ k := Nat.le_ceil _
  have hu : (k:ℝ) < 2*T+1 := Nat.ceil_lt_add_one (by linarith)
  have h2 : (1:ℝ)/2 ≤ Real.log 2 := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < (2:ℝ)⁻¹)
    rw [Real.log_inv] at h
    linarith
  have he : T ≤ k * Real.log 2 := by
    linarith only [hl,mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg k)]
  have hc := hv.trans (Real.exp_le_exp.mpr he)
  rw [Real.exp_natCast_mul,Real.exp_log (by norm_num)] at hc
  refine ⟨k,by exact_mod_cast hc,?_⟩
  have hm := pow_le_pow_left₀ (show 0 ≤ (k:ℝ)+1 by positivity)
    (show (k:ℝ)+1 ≤ 4*T by linarith) 2
  linarith only [hm,sq_nonneg T]

theorem induce_core [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (b : V → V → B)
    (hd : 0 < d) (hreg : G.IsRegularOfDegree d) (hT : 1 ≤ T)
    (hv : (Fintype.card V : ℝ) ≤ Real.exp T)
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (hcy : Cycles G right b g₀)
    (hb : ∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ r) :
    ∃ A : Finset V, A.Nonempty ∧
    let J := G.induce (↑A : Set V)
    let R := fun v : ↥A => right v.val
    let b' := fun v u : ↥A => b v.val u.val
    (Fintype.card ↥A : ℝ) ≤ Real.exp T ∧
    (∀ v u, J.Adj v u → (R v ↔ ¬R u)) ∧
    (∀ v, R v → ∀ j, (↑((J.neighborFinset v).filter (fun u => b' v u = j)).card:ℝ) ≤ r) ∧
    Cycles J R b' g₀ ∧
    (∀ v, (d:ℝ)/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ d) ∧
    (∀ f : ↥A → ℝ, ∃ a : ℝ, (∑ v, (J.degree v:ℝ)*(f v-a)^2) ≤
      5000*T^2 * ∑ i : Links J R, (f (leftEnd i)-f (rightEnd i))^2) := by
  obtain ⟨k,hk,hC⟩ := choose_radius hT hv
  obtain ⟨A,hA,hl,_,hp⟩ := regular_core G hd inferInstance hk hreg
  obtain ⟨hn,hbip,hsize,hcycle⟩ := induce_structure G right b hv hs hcy hb A
  refine ⟨A,hA,hn,hbip,hsize,hcycle,?_,?_⟩
  · intro v
    rw [degree_induced]
    exact ⟨hl _ v.property, Nat.cast_le.mpr ((localDeg_le G A v.val).trans_eq (hreg.degree_eq _))⟩
  · apply induced_gap G right A hs
    intro f
    obtain ⟨a,ha⟩ := hp f
    exact ⟨a,ha.trans (mul_le_mul_of_nonneg_right hC (en_pos _ _ _ f))⟩

#print axioms induce_structure
#print axioms degree_induced
#print axioms induced_gap
#print axioms induce_core
end Erdos585.Common
