/- Apache-2.0. A graph edge is a labelled 2-set.
   Pass to the support of a dense collection of matchings. -/
import MildDef
import PetalGrow
import Incidence
open SimpleGraph Finset
namespace Erdos585.Dense

variable {V : Type} [DecidableEq V] [Fintype V] [Nonempty V]
  {G : SimpleGraph V} [DecidableRel G.Adj] {D u q : ℕ}

private def endpoints (e : Sym2 V) : Finset (Sym2 V) := e.toFinset.image Sym2.diag

omit [Fintype V] [Nonempty V] in
private lemma mem_endpoints (v : V) (e : Sym2 V) :
    Sym2.diag v ∈ endpoints e ↔ v ∈ e := by
  unfold endpoints
  rw [← Sym2.mem_toFinset]
  constructor
  · intro h
    obtain ⟨x,hx,he⟩ := mem_image.mp h
    exact Sym2.diag_injective he ▸ hx
  · exact fun h => mem_image_of_mem _ h

omit [Nonempty V] in
private lemma load_diag (v : V) :
    load G.edgeFinset endpoints (Sym2.diag v) = G.degree v := by
  rw [← G.card_incidenceFinset_eq_degree,G.incidenceFinset_eq_filter,load]
  exact congrArg card (filter_congr fun e _ => mem_endpoints v e)

theorem near_of_edges_avg (r : V → Prop)
    (hb : ∀ i j, G.Adj i j → (r i ↔ ¬r j))
    (hq : 0 < q) (hd : ∀ x, G.degree x ≤ D)
    (hs : D^4 * Fintype.card V ^5 ≤ (G.edgeFinset.card*2)^5)
    (hc : (2*16^2*(1024*q))^2 * Fintype.card V < G.edgeFinset.card*2) :
    Nearly G q := by
  classical
  let X := (univ : Finset V).image Sym2.diag
  have hX : X.card = Fintype.card V := card_image_of_injective _ Sym2.diag_injective
  have hN : ∀ e ∈ G.edgeFinset, endpoints e ⊆ X ∧ #(endpoints e) = 2 := by
    intro e he
    refine ⟨image_mono _ (subset_univ _),?_⟩
    rw [endpoints,card_image_of_injective _ Sym2.diag_injective]
    exact Sym2.card_toFinset_of_not_isDiag _ (G.not_isDiag_of_mem_edgeSet (mem_edgeFinset.mp he))
  have hY : G.edgeFinset.Nonempty := card_pos.mp (by omega)
  have hs' (x) (hx : x ∈ X) :
      load G.edgeFinset endpoints x ^4 * X.card ^5 ≤ (G.edgeFinset.card*2)^5 := by
    obtain ⟨v,_,rfl⟩ := mem_image.mp hx
    rw [load_diag,hX]
    exact (Nat.mul_le_mul_right _ (Nat.pow_le_pow_left (hd v) _)).trans hs
  rw [← hX] at hc
  obtain ⟨B,hB,hb',Z,hZ,hn,hl,hlo⟩ := Petal.near_regular hN
    (univ_nonempty.image _) hY (by decide) hq hs' hc
  let P := univ.filter fun v => Sym2.diag v ∈ B
  have he : P.image Sym2.diag = B := by
    ext i
    constructor
    · intro hi
      obtain ⟨v,hv,rfl⟩ := mem_image.mp hi
      exact (mem_filter.mp hv).2
    · intro hi
      obtain ⟨v,hv,rfl⟩ := mem_image.mp (hB hi)
      exact mem_image.mpr ⟨v,mem_filter.mpr ⟨hv,hi⟩,rfl⟩
  have hP : P.card = B.card := by rw [← he,card_image_of_injective _ Sym2.diag_injective]
  let K := fromEdgeSet (↑Z : Set (Sym2 V))
  have hk : K ≤ G := G.fromEdgeSet_le.mpr fun _ hi => mem_edgeFinset.mp (hZ hi.1)
  have hke : K.edgeFinset = Z := by
    ext e
    unfold K
    rw [mem_edgeFinset,edgeSet_fromEdgeSet]
    exact ⟨And.left,fun hi => ⟨hi,G.not_isDiag_of_mem_edgeSet (mem_edgeFinset.mp (hZ hi))⟩⟩
  let J := K.induce (↑P : Set V)
  have hj : J ⊑ G := (show J ⊑ K from ⟨Copy.induce K _⟩).trans (IsContained.of_le hk)
  have hjv (v : ↥P) : J.degree v = load Z endpoints (Sym2.diag v.val) := by
    apply Eq.trans (b:=K.degree v.val)
    swap
    · rw [← K.card_incidenceFinset_eq_degree,K.incidenceFinset_eq_filter]
      unfold load
      apply congrArg card
      ext e
      rw [mem_filter,mem_filter,hke,mem_endpoints]
    have local_neighbors : K.neighborSet v.val ⊆ (↑P : Set V) := by
      intro j hj
      have hmem : s(v.val,j) ∈ Z := (fromEdgeSet_adj _).mp hj |>.1
      exact mem_filter.mpr ⟨mem_univ _,hn _ hmem ((mem_endpoints _ _).mpr (by simp))⟩
    convert! degree_induce_of_neighborSet_subset (G:=K) (s:=(↑P : Set V)) (v:=v)
      local_neighbors using 2
  have htotal : J.edgeFinset.card = Z.card := by
    have ha := J.sum_degrees_eq_twice_card_edges
    simp_rw [hjv] at ha
    erw [sum_coe_sort P (fun v => load Z endpoints (Sym2.diag v)),
      ← sum_image Sym2.diag_injective.injOn,he,
      load_total (fun e hea => ⟨hn e hea,(hN e (hZ hea)).2⟩)] at ha
    omega
  have non : Nonempty ↥P := (card_pos.mp (hP.symm ▸ card_pos.mpr hb' : 0 < #P)).to_subtype
  refine ⟨↥P,inferInstance,inferInstance,non,J,inferInstance,fun i => r i.val,
    hj,fun i j hadj => hb _ _ (hk hadj),?_,?_⟩
  · intro i
    rw [hjv]
    exact hl _ (mem_filter.mp i.property).2
  · rw [Fintype.card_coe,hP,htotal]
    omega

theorem near_of_edges (r : V → Prop)
    (hb : ∀ i j, G.Adj i j → (r i ↔ ¬r j))
    (hq : 0 < q) (hd : ∀ x, G.degree x ≤ D)
    (ha : u * Fintype.card V ≤ G.edgeFinset.card*2)
    (hs : D^4 ≤ u^5) (hc : (2*16^2*(1024*q))^2 < u) : Nearly G q := by
  apply near_of_edges_avg r hb hq hd
  · exact (Nat.mul_le_mul_right _ hs).trans (by rw [← Nat.mul_pow]; exact Nat.pow_le_pow_left ha 5)
  · exact (Nat.mul_lt_mul_of_pos_right hc (Fintype.card_pos (α:=V))).trans_le ha

#print axioms near_of_edges_avg
#print axioms near_of_edges
end Erdos585.Dense
