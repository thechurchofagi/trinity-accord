/- Apache-2.0. Wang and Yu, §3, labelled neighbourhoods. -/
import DenseCut

open Finset SimpleGraph
namespace Erdos585.Dense

/-- Truncate every neighbourhood on the larger side of the surviving cut.
    Vertices act as labels, so equal neighbourhoods can occur repeatedly. -/
theorem dense_start {V : Type*} [Fintype V] (G : SimpleGraph V) {s : ℕ}
    (hn : 0 < Fintype.card V) (hs : 0 < s)
    (he : 4 * Fintype.card V * s ≤ G.edgeSet.ncard) :
    ∃ (X Y : Finset V) (N : V → Finset V),
      Disjoint X Y ∧ X.card ≤ Y.card ∧ Y.Nonempty ∧
      ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = s ∧ ∀ x ∈ N y, G.Adj y x := by
  classical
  obtain ⟨X,Y,hd,hsize,hc,_,hy⟩ := dense_cut G he
  have hne : Y.Nonempty := by
    by_contra h
    have hp := Nat.mul_pos hn hs
    rw [not_nonempty_iff_eq_empty.mp h] at hc
    simp [cross] at hc
    omega
  have hsel (y : V) : ∃ Z : Finset V, y ∈ Y →
      Z ⊆ X ∧ Z.card = s ∧ ∀ x ∈ Z, G.Adj y x := by
    by_cases h : y ∈ Y
    · obtain ⟨Z,hz,hcard⟩ := exists_subset_card_eq (hy y h).le
      exact ⟨Z,fun _ => ⟨hz.trans (filter_subset _ _),hcard,
        fun _ hx => (mem_filter.mp (hz hx)).2⟩⟩
    · exact ⟨∅,fun hh => (h hh).elim⟩
  exact ⟨X,Y,fun y => (hsel y).choose,hd,hsize,hne,fun y => (hsel y).choose_spec⟩

variable {V : Type*} [DecidableEq V] {s D h p : ℕ}

/-- Count labels rather than distinct edges of the multihypergraph. -/
def load (Y : Finset V) (N : V → Finset V) (x : V) : ℕ :=
  #(Y.filter (fun y => x ∈ N y))

lemma load_sum (B Y : Finset V) (N : V → Finset V) :
    ∑ x ∈ B, load Y N x = ∑ y ∈ Y, #(N y ∩ B) := by
  simp only [load, card_filter]
  rw [sum_comm]
  apply sum_congr rfl
  intro y _
  rw [inter_comm, ← filter_mem_eq_inter, card_filter]

lemma load_total {X Y : Finset V} {N : V → Finset V}
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = s) :
    ∑ x ∈ X, load Y N x = Y.card * s := by
  rw [load_sum]
  apply sum_const_nat
  intro y hy
  rw [inter_eq_left.mpr (hn y hy).1, (hn y hy).2]

lemma load_mono {Y Z : Finset V} {M N : V → Finset V} (hz : Z ⊆ Y)
    (hm : ∀ y ∈ Z, M y ⊆ N y) (x : V) : load Z M x ≤ load Y N x := by
  apply card_le_card
  intro y hy
  obtain ⟨h,hx⟩ := mem_filter.mp hy
  exact mem_filter.mpr ⟨hz h,hm y h hx⟩

/-- A bipartite subgraph on X and Y of average degree at least s/2.
    The two maximum degrees are bounded separately. -/
def Low (G : SimpleGraph V) (s D : ℕ) : Prop :=
  ∃ (X Y : Finset V) (N : V → Finset V),
    Disjoint X Y ∧ X.Nonempty ∧ Y.Nonempty ∧
    (∀ y ∈ Y, N y ⊆ X ∧ (N y).card ≤ s ∧ ∀ x ∈ N y, G.Adj y x) ∧
    (∀ x ∈ X, load Y N x ≤ D) ∧
    (X.card + Y.card) * s ≤ 4 * ∑ y ∈ Y, (N y).card

/-- An h-uniform labelled multihypergraph. The last inequality gives
    average degree at least h Lᵢ / (4ps), without rounding a quotient. -/
def High (G : SimpleGraph V) (s h : ℕ) {p : ℕ} (L U : Fin p → ℕ) : Prop :=
  ∃ (i : Fin p) (X Y : Finset V) (N : V → Finset V),
    Disjoint X Y ∧ X.Nonempty ∧ Y.Nonempty ∧
    (∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x) ∧
    (∀ x ∈ X, load Y N x ≤ U i) ∧
    h * L i * X.card ≤ 4 * p * s * (Y.card * h)

variable {G : SimpleGraph V} {X Y : Finset V} {N : V → Finset V}

private lemma low_or_mass (hd : Disjoint X Y) (hsize : X.card ≤ Y.card)
    (hy : Y.Nonempty) (hs : 0 < s)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = s ∧ ∀ x ∈ N y, G.Adj y x) (D : ℕ) :
    Low G s D ∨ Y.card * s < 2 * ∑ x ∈ X with D < load Y N x, load Y N x := by
  let B := X.filter (fun x => ¬D < load Y N x)
  have hb : B ⊆ X := filter_subset _ _
  have htot : ∑ x ∈ X, load Y N x = Y.card * s :=
    load_total (fun y h => ⟨(hn y h).1,(hn y h).2.1⟩)
  by_cases h : Y.card * s ≤ 2 * ∑ x ∈ B, load Y N x
  · left
    have hne : B.Nonempty := by
      by_contra hem
      have hpos := Nat.mul_pos (card_pos.mpr hy) hs
      rw [not_nonempty_iff_eq_empty.mp hem,sum_empty] at h
      omega
    refine ⟨B,Y,fun y => N y ∩ B,disjoint_of_subset_left hb hd,hne,hy,?_,?_,?_⟩
    · intro y hy'
      obtain ⟨_,hcard,hadj⟩ := hn y hy'
      exact ⟨inter_subset_right, (card_le_card inter_subset_left).trans_eq hcard,
        fun x hx => hadj x (mem_inter.mp hx).1⟩
    · intro x hx
      have hle : load Y N x ≤ D := not_lt.mp (mem_filter.mp hx).2
      exact (load_mono (M := fun y => N y ∩ B) (Subset.refl Y)
        (fun _ _ => inter_subset_left) x).trans hle
    · rw [load_sum] at h
      rw [Nat.add_mul]
      have := Nat.mul_le_mul_right s ((card_le_card hb).trans hsize)
      dsimp only
      omega
  · right
    have hsum := sum_filter_add_sum_filter_not X (fun x => D < load Y N x) (load Y N)
    rw [htot] at hsum
    unfold B at h
    omega

/-- A cover suffices. No disjointness assumption on the degree bands is needed. -/
private lemma heavy_band [Fintype V] (L U : Fin p → ℕ) (hp : 0 < p)
    (cover : ∀ d : ℕ, D < d → d ≤ Fintype.card V → ∃ i, L i ≤ d ∧ d ≤ U i)
    (hm : Y.card * s < 2 * ∑ x ∈ X with D < load Y N x, load Y N x) :
    ∃ (i : Fin p) (B : Finset V), B ⊆ X ∧
      (∀ x ∈ B, L i ≤ load Y N x ∧ load Y N x ≤ U i) ∧
      Y.card * s < 2 * p * ∑ x ∈ B, load Y N x := by
  let H := X.filter (fun x => D < load Y N x)
  have sel (x : V) : ∃ i, x ∈ H → L i ≤ load Y N x ∧ load Y N x ≤ U i := by
    by_cases h : x ∈ H
    · obtain ⟨i,hi⟩ := cover _ (mem_filter.mp h).2 (card_le_univ _)
      exact ⟨i,fun _ => hi⟩
    · exact ⟨⟨0,hp⟩,fun h' => (h h').elim⟩
  let b (x : V) := (sel x).choose
  let B (i : Fin p) := H.filter (fun x => b x = i)
  have hsum : (∑ _ : Fin p, Y.card * s) <
      ∑ i : Fin p, 2 * p * ∑ x ∈ B i, load Y N x := by
    rw [sum_const, card_fin, smul_eq_mul, ← mul_sum, show
      (∑ i : Fin p, ∑ x ∈ B i, load Y N x) = ∑ x ∈ H, load Y N x from
      sum_fiberwise H b (load Y N), Nat.mul_comm 2 p, Nat.mul_assoc]
    exact Nat.mul_lt_mul_of_pos_left hm hp
  obtain ⟨i,_,hi⟩ := exists_lt_of_sum_lt hsum
  refine ⟨i,B i,(filter_subset _ H).trans (filter_subset _ X),?_,hi⟩
  intro x hx
  obtain ⟨hx',hb⟩ := mem_filter.mp hx
  change b x = i at hb
  rw [← hb]
  exact (sel x).choose_spec hx'

/-- At least a 1/(4p) fraction of the labels each meet B in h or more vertices. -/
theorem many_labels {B : Finset V} (hs : 0 < s) (hbudget : 4 * p * h ≤ s)
    (hn : ∀ y ∈ Y, (N y).card ≤ s)
    (hm : Y.card * s < 2 * p * ∑ x ∈ B, load Y N x) :
    Y.card ≤ 4 * p * #(Y.filter (fun y => h ≤ #(N y ∩ B))) := by
  let P (y : V) := h ≤ #(N y ∩ B)
  have bound : (∑ y ∈ Y, #(N y ∩ B)) ≤ (Y.filter P).card * s + Y.card * h := by
    rw [← sum_filter_add_sum_filter_not Y P]
    apply Nat.add_le_add
    · exact (sum_le_card_nsmul _ _ s (fun y hy =>
        (card_le_card inter_subset_left).trans (hn y (mem_filter.mp hy).1)))
    · refine (sum_le_card_nsmul _ _ h (fun y hy =>
        (Nat.lt_of_not_ge (mem_filter.mp hy).2).le)).trans ?_
      exact Nat.mul_le_mul_right h (card_filter_le _ _)
  rw [load_sum] at hm
  have hbig := hm.trans_le (Nat.mul_le_mul_left (2*p) bound)
  have hsmall : 4 * p * (Y.card * h) ≤ Y.card * s := by
    calc
      _ = Y.card * (4 * p * h) := by ac_rfl
      _ ≤ _ := Nat.mul_le_mul_left _ hbudget
  have htwice := Nat.mul_lt_mul_of_pos_left hbig (by decide : 0 < 2)
  rw [← Nat.mul_assoc 2 (2*p), ← Nat.mul_assoc 2 2 p, show 2 * 2 = 4 by rfl,
    Nat.mul_add (4*p)] at htwice
  apply Nat.le_of_mul_le_mul_right _ hs
  change Y.card * s ≤ 4 * p * (Y.filter P).card * s
  rw [Nat.mul_assoc (4*p)]
  omega

private lemma high_of_band {B : Finset V} {L U : Fin p → ℕ} {i : Fin p}
    (hd : Disjoint X Y) (hy : Y.Nonempty) (hs : 0 < s) (hh : 0 < h)
    (hbudget : 4 * p * h ≤ s)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = s ∧ ∀ x ∈ N y, G.Adj y x)
    (hb : B ⊆ X) (hr : ∀ x ∈ B, L i ≤ load Y N x ∧ load Y N x ≤ U i)
    (hm : Y.card * s < 2 * p * ∑ x ∈ B, load Y N x) : High G s h L U := by
  let Z := Y.filter (fun y => h ≤ #(N y ∩ B))
  have hz : Z ⊆ Y := filter_subset _ _
  have hcount : Y.card ≤ 4 * p * Z.card :=
    many_labels hs hbudget (fun y hy' => (hn y hy').2.1.le) hm
  have hne : Z.Nonempty := by
    by_contra hem
    rw [not_nonempty_iff_eq_empty.mp hem, card_empty, Nat.mul_zero] at hcount
    exact (card_pos.mpr hy).not_ge hcount
  have hsel (y : V) : ∃ M : Finset V, y ∈ Z → M ⊆ N y ∩ B ∧ M.card = h := by
    by_cases hy' : y ∈ Z
    · obtain ⟨M,hsub,hcard⟩ := exists_subset_card_eq (mem_filter.mp hy').2
      exact ⟨M,fun _ => ⟨hsub,hcard⟩⟩
    · exact ⟨∅,fun h' => (hy' h').elim⟩
  let M (y : V) := (hsel y).choose
  have hM (y : V) (hy' : y ∈ Z) : M y ⊆ N y ∩ B ∧ (M y).card = h :=
    (hsel y).choose_spec hy'
  refine ⟨i,B,Z,M,Disjoint.mono hb hz hd,?_,hne,?_,?_,?_⟩
  · obtain ⟨y,hy'⟩ := hne
    have hle := card_le_card ((hM y hy').1.trans inter_subset_right)
    exact card_pos.mp (hh.trans_le ((hM y hy').2.symm.trans_le hle))
  · intro y hy'
    refine ⟨(hM y hy').1.trans inter_subset_right,(hM y hy').2,?_⟩
    intro x hx
    exact (hn y (hz hy')).2.2 x (mem_inter.mp ((hM y hy').1 hx)).1
  · intro x hx
    exact (load_mono hz (fun y hy' => (hM y hy').1.trans inter_subset_left) x).trans (hr x hx).2
  · have ht : ∑ x ∈ X, load Y N x = Y.card * s :=
      load_total (fun y hy' => ⟨(hn y hy').1,(hn y hy').2.1⟩)
    have hl : L i * B.card ≤ 4 * p * Z.card * s := by
      calc
        _ = ∑ _ ∈ B, L i := by rw [sum_const,smul_eq_mul,Nat.mul_comm]
        _ ≤ ∑ x ∈ B, load Y N x := sum_le_sum (fun x hx => (hr x hx).1)
        _ ≤ ∑ x ∈ X, load Y N x := sum_le_sum_of_subset hb
        _ = Y.card * s := ht
        _ ≤ _ := Nat.mul_le_mul_right _ hcount
    calc
      _ = h * (L i * B.card) := Nat.mul_assoc _ _ _
      _ ≤ h * (4 * p * Z.card * s) := Nat.mul_le_mul_left _ hl
      _ = _ := by ac_rfl

/-- The initial dense reduction for arbitrary simple graphs. The intervals
    [Lᵢ,Uᵢ] need only cover the possible degrees strictly above D. -/
theorem dense_labels [Fintype V] (G : SimpleGraph V) {s D h p : ℕ}
    (L U : Fin p → ℕ) (hn : 0 < Fintype.card V) (hs : 0 < s)
    (he : 4 * Fintype.card V * s ≤ G.edgeSet.ncard)
    (hh : 0 < h) (hp : 0 < p) (hbudget : 4 * p * h ≤ s)
    (cover : ∀ d : ℕ, D < d → d ≤ Fintype.card V → ∃ i, L i ≤ d ∧ d ≤ U i) :
    Low G s D ∨ High G s h L U := by
  obtain ⟨X,Y,N,hd,hsize,hy,hN⟩ := dense_start G hn hs he
  rcases low_or_mass hd hsize hy hs hN D with hl | hm
  · exact Or.inl hl
  obtain ⟨i,B,hb,hr,hb'⟩ := heavy_band L U hp cover hm
  exact Or.inr (high_of_band hd hy hs hh hbudget hN hb hr hb')

#print axioms dense_start
#print axioms load_total
#print axioms many_labels
#print axioms dense_labels
end Erdos585.Dense
