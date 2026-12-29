/- Apache-2.0. Apply the simultaneous signing theorem on a subgraph with the same
vertex set and extend each signing by zero to the ambient edge universe. -/
import Available

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]

omit [Fintype V] [DecidableEq V] in
private lemma attached (F : Finset (Sym2 V)) (f : Sym2 V → ℝ) :
    (∑ i∈F, f i) = ∑ i : ↥F, f i.val := by
  rw [← sum_attach F f, attach_eq_univ]

private lemma subvolume (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (G : SimpleGraph V) [DecidableRel G.Adj]
    (he : ∀ v u, G.Adj v u ↔ ∃ i : ↥F, s(x i.val,y i.val) = s(v,u))
    (hi : Function.Injective (fun i : ↥F => s(x i.val,y i.val)))
    (f : V → ℝ) :
    vol F x y f = ∑ v, (G.degree v:ℝ) * (f v)^2 := by
  have hn (i : ↥F) : x i.val ≠ y i.val := ((he _ _).mpr ⟨i,rfl⟩).ne
  rw [vol,attached, ← sum_oriented G (fun i : ↥F => x i.val) (fun i => y i.val)
    he hi hn (fun v _ => (f v)^2)]
  apply sum_congr rfl
  intro v _
  have hv : (univ.filter fun u => G.Adj v u) = G.neighborFinset v := by
    ext u; simp [mem_neighborFinset]
  rw [← sum_filter, hv, sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree]

private lemma lift_sign (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (ε δ : ℝ) (hs : ∀ i∈F, ¬right (x i) ∧ right (y i))
    (h : ∀ U : Finset ↥F, ∃ σ : ↥F → ℝ,
      Signing54 G (fun i => x i.val) (fun i => y i.val) right b U ε δ δ σ) :
    Available F x y b ε δ := by
  intro U hu
  let Z := univ.filter (fun i : ↥F => i.val ∈ U)
  obtain ⟨σ,ho,hz,hb,_,he,hc⟩ := h Z
  let τ (i : Sym2 V) := if hi : i ∈ F then σ ⟨i,hi⟩ else 0
  have ht (i : ↥F) : τ i.val = σ i := by simp [τ,i.property]
  have hsum (g : Sym2 V → ℝ) :
      (∑ i∈F, τ i * g i) = ∑ i : ↥F, σ i * g i.val := by
    rw [attached]
    exact sum_congr rfl fun i _ => by rw [ht]
  have hkeep (g : ↥F → ℝ) : (∑ i : ↥F, σ i * g i) = ∑ i∈Z, σ i * g i := by
    symm
    apply sum_subset (subset_univ Z)
    intro i _ hi
    rw [hz i hi, zero_mul]
  refine ⟨τ,?_,?_,?_,?_,?_⟩
  · intro i hi
    have hh := ho ⟨i,hu hi⟩ (mem_filter.mpr ⟨mem_univ _,hi⟩)
    simp only [τ,dite_eq_left (hu hi)]
    exact (abs_eq zero_le_one).mpr hh
  · intro i hi
    by_cases hm : i ∈ F
    · simp only [τ,dite_eq_left hm]
      exact hz _ (fun hh => hi (mem_filter.mp hh).2)
    · simp [τ,hm]
  · rintro ⟨v,c⟩
    have hh := hsum (fun i => if blockOf x y b i = (v,c) then 1 else 0)
    rw [hkeep] at hh
    simp only [mul_ite, mul_one, mul_zero, ← sum_filter] at hh
    rw [hh]
    exact hb v c
  · intro f
    rw [hsum (fun i => (grad x y f i)^2), hkeep, en, attached]
    exact he f
  · intro S
    have hh := hc S
    have hp (i : ↥F) : ¬right (x i.val) ∧ right (y i.val) := hs _ i.property
    rw [cut_vertex hp, ← cut_card, cut] at hh
    rw [hsum (fun i => grad x y (bit S) i), cut, attached]
    exact hh

theorem available54 {ε : ℝ} (he : 0 < ε) :
    ∃ M : ℝ, 4 ≤ M ∧ ∀ D r : ℝ, 1 ≤ r → M*r ≤ D →
    ∀ c : ℝ, 0 ≤ c → ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
      (right : V → Prop) [DecidablePred right] (b : V → V → B) (F : Finset (Sym2 V)),
    (Fintype.card V:ℝ) ≤ Real.exp T → F ⊆ G.edgeFinset →
    (∀ i ∈ F, s(x i,y i)=i) → (∀ i∈F, ¬right (x i) ∧ right (y i)) →
    (∀ v, D/4 ≤ vol F x y (bit {v}) ∧ vol F x y (bit {v}) ≤ 4*D) →
    (∀ j, (↑(Split.deg F (blockOf x y b) j):ℝ) ≤ r) →
    (∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ g₀ →
      ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z) →
    Poincare F x y (c*T^2) → Available F x y b ε (D^(-(1:ℝ)/20)) := by
  obtain ⟨M,hM,hm⟩ := lemma54.{u,u,w} he
  refine ⟨M,hM,?_⟩
  intro D r hr hD c hc
  obtain ⟨A,T₀,hA,hT₀,ht⟩ := hm D r hr hD c hc
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V B _ _ _ G _ x y right _ b F hv hF hxy hs hd hb hcy hp
  classical
  let H := Split.sub F
  have hle : H ≤ G := Split.sub_le hF
  have hed (v u : V) : H.Adj v u ↔ ∃ i : ↥F, s(x i.val,y i.val) = s(v,u) := by
    rw [show H = Split.sub F from rfl, Split.sub,fromEdgeSet_adj]
    constructor
    · rintro ⟨hi,_⟩
      exact ⟨⟨s(v,u),hi⟩,hxy _ hi⟩
    · rintro ⟨i,hi⟩
      have eq := (hxy _ i.property).symm.trans hi
      have hm' : s(v,u) ∈ F := eq ▸ i.property
      exact ⟨hm',(G.mem_edgeSet.mp (mem_edgeFinset.mp (hF hm'))).ne⟩
  have hinj : Function.Injective (fun i : ↥F => s(x i.val,y i.val)) := by
    intro i j hij
    exact Subtype.ext (((hxy _ i.property).symm.trans hij).trans (hxy _ j.property))
  have hvol := subvolume F x y H hed hinj
  have hdeg (v : V) : D/4 ≤ (H.degree v:ℝ) ∧ (H.degree v:ℝ) ≤ 4*D := by
    have hh : vol F x y (bit {v}) = (H.degree v:ℝ) := by
      rw [hvol,sum_eq_single v]
      · simp [bit]
      · intro u _ hne; simp [bit,hne]
      · simp
    rw [← hh]
    exact hd v
  have hsize (v : V) (hrv : right v) (j : B) :
      (↑((H.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ r := by
    apply le_trans _ (hb (v,j))
    apply Nat.cast_le.mpr
    apply card_le_card_of_injOn (fun u => s(v,u))
    · intro u hu
      obtain ⟨hm',hbu⟩ := mem_filter.mp hu
      obtain ⟨i,hi⟩ := (hed v u).mp ((H.mem_neighborFinset _ _).mp hm')
      have eq := (hxy _ i.property).symm.trans hi
      have hh := hs _ i.property
      change s(v,u) ∈ F.filter (fun e => blockOf x y b e = (v,j))
      rw [← eq]
      refine mem_filter.mpr ⟨i.property,?_⟩
      rcases Sym2.eq_iff.mp hi with ⟨hx,hy⟩|⟨hx,hy⟩
      · exact (hh.1 (hx.symm ▸ hrv)).elim
      · simp only [blockOf,hx,hy,hbu]
    · intro u _ z _ h
      rcases Sym2.eq_iff.mp h with ⟨_,h'⟩|⟨h',h''⟩
      · exact h'
      · exact h''.trans h'
  have hcy' : ∀ v, right v → ∀ p : H.Walk v v, p.IsCycle → p.length ≤ g₀ →
      ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z := by
    intro v hrv p hP hlen
    have hh := hcy v hrv (p.mapLe hle) (hP.mapLe hle) (by simpa using hlen)
    rwa [Walk.edges_mapLe_eq_edges] at hh
  have hgap (f : V → ℝ) : ∃ a : ℝ, (∑ v, (H.degree v:ℝ)*(f v-a)^2) ≤
      c*T^2 * ∑ i : ↥F, (f (x i.val) - f (y i.val))^2 := by
    obtain ⟨a,ha⟩ := hp f
    rw [hvol,en,attached] at ha
    exact ⟨a,ha⟩
  apply lift_sign F x y H right b _ _ hs
  intro U
  obtain ⟨σ,hσ,_⟩ := ht T hT g₀ hg H (fun i : ↥F => x i.val) (fun i => y i.val)
    right b hv hed hinj (fun i => hs _ i.property) hdeg hsize hcy' hgap U
  exact ⟨σ,hσ⟩

#print axioms available54
end Erdos585.Common
