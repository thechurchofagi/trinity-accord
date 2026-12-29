/- Apache-2.0. Adaptive second pass through the load bands. This time
   the degree bound 2^d is used in place of the ambient vertex count.
   A heavy band yields an almost q-regular incidence graph. -/
import MidTrim
import PetalGrow
import MildDef
import Incidence

open Finset SimpleGraph
namespace Erdos585.Dense
noncomputable section
variable {V : Type} [DecidableEq V] {G : SimpleGraph V}
    {h b p z d s D : ℕ} {X Y : Finset V} {N : V → Finset V}

private lemma mid_cover (hh : 0 < h) (hb : 0 < b) (hd : d ≤ 2^z) :
    ∀ a : ℕ, 2 ^ (9 * h * b) < a → a ≤ 2^d →
      ∃ i : Fin (3 * h * z), 2 ^ exponent h b i.val ≤ a ∧ a ≤ 2 ^ exponent h b (i.val + 1) := by
  have hm : 0 < 9 * h * b := by positivity
  have hn : 2^d ≤ 2 ^ exponent h b (3*h*z) :=
    Nat.pow_le_pow_right (by decide) (hd.trans ((Nat.le_mul_of_pos_left _ hm).trans
      (double_exponent hh b z)))
  intro d hd hdn
  have hx : ∃ i, d ≤ 2 ^ exponent h b i := ⟨_,hdn.trans hn⟩
  have hmin := Nat.find_spec hx
  have hmax := Nat.find_min' hx (m := 3 * h * z) (hdn.trans hn)
  have hne : Nat.find hx ≠ 0 := by
    intro h
    rw [h,exponent] at hmin
    omega
  obtain ⟨i,hi⟩ := Nat.exists_eq_succ_of_ne_zero hne
  have hp := Nat.find_min hx (m := i) (by omega)
  rw [hi] at hmin
  exact ⟨⟨i,by omega⟩,(lt_of_not_ge hp).le,hmin⟩

private lemma mid_heavy (L U : Fin p → ℕ) (hp : 0 < p)
    (cover : ∀ a : ℕ, D < a → a ≤ 2^d → ∃ i, L i ≤ a ∧ a ≤ U i)
    (hmax : ∀ x ∈ X, load Y N x ≤ 2^d)
    (hm : Y.card * s < 32 * ∑ x ∈ X with D < load Y N x, load Y N x) :
    ∃ (i : Fin p) (B : Finset V), B ⊆ X ∧
      (∀ x ∈ B, L i ≤ load Y N x ∧ load Y N x ≤ U i) ∧
      Y.card * s < 32 * p * ∑ x ∈ B, load Y N x := by
  let H := X.filter (fun x => D < load Y N x)
  have sel (x : V) : ∃ i, x ∈ H → L i ≤ load Y N x ∧ load Y N x ≤ U i := by
    by_cases h : x ∈ H
    · obtain ⟨i,hi⟩ := cover _ (mem_filter.mp h).2 (hmax x (mem_filter.mp h).1)
      exact ⟨i,fun _ => hi⟩
    · exact ⟨⟨0,hp⟩,fun h' => (h h').elim⟩
  let b (x : V) := (sel x).choose
  let B (i : Fin p) := H.filter (fun x => b x = i)
  have hsum : (∑ _ : Fin p, Y.card * s) <
      ∑ i : Fin p, 32 * p * ∑ x ∈ B i, load Y N x := by
    rw [sum_const, card_fin, smul_eq_mul, ← mul_sum, show
      (∑ i : Fin p, ∑ x ∈ B i, load Y N x) = ∑ x ∈ H, load Y N x from
      sum_fiberwise H b (load Y N), Nat.mul_comm 32 p, Nat.mul_assoc]
    exact Nat.mul_lt_mul_of_pos_left hm hp
  obtain ⟨i,_,hi⟩ := exists_lt_of_sum_lt hsum
  refine ⟨i,B i,(filter_subset _ H).trans (filter_subset _ X),?_,hi⟩
  intro x hx
  obtain ⟨hx',hb⟩ := mem_filter.mp hx
  change b x = i at hb
  rw [← hb]
  exact (sel x).choose_spec hx'

private lemma mid_high {B : Finset V} {L U : Fin p → ℕ} {i : Fin p}
    (hd : Disjoint X Y) (hy : Y.Nonempty) (hs : 0 < s) (hh : 0 < h)
    (hbudget : 64 * p * h ≤ s)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card ≤ s ∧ ∀ x ∈ N y, G.Adj y x)
    (hb : B ⊆ X) (hr : ∀ x ∈ B, L i ≤ load Y N x ∧ load Y N x ≤ U i)
    (hm : Y.card * s < 32 * p * ∑ x ∈ B, load Y N x) : High G (16*s) h L U := by
  let Z := Y.filter (fun y => h ≤ #(N y ∩ B))
  have hz : Z ⊆ Y := filter_subset _ _
  have hcount : Y.card ≤ 4 * (16*p) * Z.card := by
    rw [show 32*p = 2*(16*p) by ring] at hm
    rw [show 64*p = 4*(16*p) by ring] at hbudget
    exact many_labels hs hbudget (fun y hy' => (hn y hy').2.1) hm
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
  · have ht : ∑ x ∈ X, load Y N x ≤ Y.card * s := by
      rw [load_sum]
      exact sum_le_card_nsmul _ _ s (fun y h =>
        (card_le_card inter_subset_left).trans (hn y h).2.1)
    have hl : L i * B.card ≤ 4 * (16*p) * Z.card * s := by
      calc
        _ = ∑ _ ∈ B, L i := by rw [sum_const,smul_eq_mul,Nat.mul_comm]
        _ ≤ ∑ x ∈ B, load Y N x := sum_le_sum (fun x hx => (hr x hx).1)
        _ ≤ ∑ x ∈ X, load Y N x := sum_le_sum_of_subset hb
        _ ≤ Y.card * s := ht
        _ ≤ _ := Nat.mul_le_mul_right _ hcount
    calc
      _ = h * (L i * B.card) := Nat.mul_assoc _ _ _
      _ ≤ h * (4 * (16*p) * Z.card * s) := Nat.mul_le_mul_left _ hl
      _ = _ := by ring

private lemma mid_nearly (hd : Disjoint X Y) (hx : X.Nonempty) (hy : Y.Nonempty)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x)
    (hh : 0 < h) (hu : (2*(8*h)^h*(1024*h))^2 < 2^b)
    (havg : 2^b * X.card ≤ Y.card*h)
    (hm : ∀ x ∈ X, load Y N x ^ (2*h) * X.card ^ (2*h+1) ≤ (Y.card*h)^(2*h+1)) :
    Nearly G h := by
  classical
  obtain ⟨B,hB,hne,Z,hZ,hn',hl,hc⟩ := Petal.near_regular
    (fun y hy' => ⟨(hn y hy').1,(hn y hy').2.1⟩) hx hy hh hh hm
    ((Nat.mul_lt_mul_of_pos_right hu (card_pos.mpr hx)).trans_le havg)
  let J := incidence Z B N
  obtain ⟨hg,hbip,hl',hr',he⟩ := incidence_info G (Disjoint.mono hZ hB hd.symm) hn'
    (fun y hy' x hx' => ((hn y (hZ hy')).2.2 x hx').symm)
  let _ : Nonempty ↥B := hne.to_subtype
  refine ⟨↥Z ⊕ ↥B,inferInstance,inferInstance,inferInstance,J,inferInstance,
    isRight Z B,hg,hbip,?_,?_⟩
  · rintro (y|x)
    · rw [hl',(hn y.val (hZ y.property)).2.1]
    · rw [hr']
      exact hl _ x.property
  · rw [Fintype.card_sum,Fintype.card_coe,Fintype.card_coe,he]
    rw [sum_const_nat (s:=Z) (m:=h) (fun y hy' => (hn y (hZ hy')).2.1)]
    rw [Nat.mul_assoc 1023, Nat.add_mul]
    rw [Nat.mul_assoc 1023,Nat.mul_assoc 1024] at hc
    omega

private lemma mid_finish (hh : 0 < h) (hp : 0 < p) (hs : 0 < s) (hc : 4*p*s ≤ h*2^b)
    (hu : (2*(8*h)^h*(1024*h))^2 < 2^b)
    (H : High G s h
      (fun i : Fin p => 2 ^ exponent h b i.val)
      (fun i => 2 ^ exponent h b (i.val + 1))) :
    Nearly G h := by
  obtain ⟨i,X,Y,N,hd,hx,hy,hN,hmax,havg⟩ := H
  let A := 4 * p * s
  let L := 2 ^ exponent h b i.val
  let U := 2 ^ exponent h b (i.val + 1)
  change h * L * X.card ≤ A * (Y.card * h) at havg
  have ha : 0 < A := Nat.mul_pos (Nat.mul_pos (by decide) hp) hs
  refine mid_nearly hd hx hy hN hh hu ?_ ?_
  · have he : b + b ≤ exponent h b i.val := by
      have hb' : b ≤ h * b := Nat.le_mul_of_pos_left _ hh
      have hz' := exponent_lower h b i.val
      rw [Nat.mul_assoc 9] at hz'
      omega
    apply Nat.le_of_mul_le_mul_left _ ha
    rw [← Nat.mul_assoc]
    refine (Nat.mul_le_mul_right _ ?_).trans havg
    refine (Nat.mul_le_mul_right _ hc).trans ?_
    rw [Nat.mul_assoc, ← Nat.pow_add]
    exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by decide) he)
  · intro x hx'
    have hb : A ^ (2*h+1) * U ^ (2*h) ≤ (h * L) ^ (2*h+1) :=
      band_power hh (p := p) (s := s) hc i.val
    have ht : load Y N x ≤ U := hmax x hx'
    apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (n := 2*h+1) ha)
    rw [← Nat.mul_assoc]
    refine (Nat.mul_le_mul_right _ ((Nat.mul_le_mul_left _
      (Nat.pow_le_pow_left ht (2*h))).trans hb)).trans ?_
    rw [← Nat.mul_pow, ← Nat.mul_pow]
    exact Nat.pow_le_pow_left havg _

theorem mid_split {q : ℕ} (hl : Low G s (2^d)) (hq : 0 < q) (hz : 0 < z)
    (hb : 0 < b) (hd : d ≤ 2^z) (hs : 64*(3*q*z)*q ≤ s)
    (hc : 64*(3*q*z)*s ≤ q*2^b) (hu : (2*(8*q)^q*(1024*q))^2 < 2^b) :
    Low G (s/2) (2^(9*q*b)) ∨ Nearly G q := by
  obtain ⟨X,Y,N,hXY,_,hy,hN,hmax,ht⟩ := hl
  let p := 3*q*z
  have hp : 0 < p := by unfold p; positivity
  have hs' : 192 ≤ s := by
    have hp' : 3 ≤ p := (Nat.le_mul_of_pos_right 3 hq).trans (Nat.le_mul_of_pos_right _ hz)
    exact le_trans (by omega : 192 ≤ 64*p) ((Nat.le_mul_of_pos_right (64*p) hq).trans hs)
  rcases mid_low hXY hy hs' hN ht (2^(9*q*b)) with lo | hi
  · exact .inl lo
  right
  obtain ⟨i,B,hB,hr,hm⟩ := mid_heavy
    (fun i : Fin p => 2 ^ exponent q b i.val)
    (fun i => 2 ^ exponent q b (i.val+1)) hp (mid_cover hq hb hd) hmax hi
  have hhigh := mid_high
    (L:=fun i : Fin p => 2 ^ exponent q b i.val)
    (U:=fun i => 2 ^ exponent q b (i.val+1)) (i:=i)
    hXY hy (by omega) hq hs hN hB hr hm
  refine mid_finish hq hp (by positivity : 0 < 16*s) ?_ hu hhigh
  rw [show 4*p*(16*s) = 64*p*s by ring]
  exact hc

#print axioms mid_split
end
end Erdos585.Dense
