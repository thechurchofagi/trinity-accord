/- Apache-2.0. High-degree branch of the dense graph reduction.
   The finite sunflower bound is the only extra input to this assembly. -/
import ManyMatch
import MatchBudget
import MakeScreen
import SpreadCore

open Finset Filter SimpleGraph
namespace Erdos585.Dense

/-- A finite sunflower bound at the parameters used by the matching count. -/
def Bloom : Prop :=
  ∀ (n q l : ℕ), 2 ≤ q → 0 < l → l ≤ n → ∀ M : Finset (Finset (Fin n)),
    (∀ m ∈ M, m.card = l) →
    ((4*(2*q*(Nat.clog 2 n+1))^2)^2)^l < M.card → Flower M q

/-- The bound on the maximum load guarantees enough perfect matchings.
    Remove a sunflower's common labels and the vertices they cover to
    obtain constant load q on a nonempty subset of the original vertices. -/
theorem regular_of_bloom (hf : Bloom) {n h q t : ℕ} {G : SimpleGraph (Fin n)}
    (hh : 0 < h) (hq : 2 ≤ q)
    (hb : ((2*(4*(2*q*(Nat.clog 2 n+1))^2)^2+2)*(6*h)^h)^2 ≤ 2^(t^6))
    (hs : Spread G h t) :
    ∃ (X Y : Finset (Fin n)) (N : Fin n → Finset (Fin n)),
      X.Nonempty ∧ Disjoint X Y ∧
      (∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x) ∧
      ∀ x ∈ X, load Y N x = q := by
  obtain ⟨X,Y,N,hxy,hx,hy,hu,havg,hpow⟩ := hs
  have hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h :=
    fun y h => ⟨(hu y h).1,(hu y h).2.1⟩
  let D := X.sup (load Y N)
  have hm : ∀ x ∈ X, load Y N x ≤ D := fun _ h => le_sup h
  have hd : 0 < D := by
    have htot : Y.card * h ≤ X.card * D := by
      rw [← load_total hn]
      exact sum_le_card_nsmul _ _ _ hm
    exact Nat.pos_of_mul_pos_left ((Nat.mul_pos (card_pos.mpr hy) hh).trans_le htot)
  have hp : D^(2*h)*X.card^(2*h+1) ≤ (Y.card*h)^(2*h+1) := by
    obtain ⟨x,hx',he⟩ := exists_mem_eq_sup X hx (load Y N)
    unfold D
    rw [he]
    exact hpow x hx'
  obtain ⟨l,S,M,hl,hly,hS,_,hmatch,hbig⟩ :=
    many_match hn hh hx hy hd hm hp ((Nat.mul_le_mul_right _ hb).trans havg)
  have hln : l ≤ n := hly.trans ((card_le_univ Y).trans_eq (Fintype.card_fin n))
  have hflower := hf n q l hq hl hln M (fun m h => (hmatch m h).2.1) hbig
  obtain ⟨X',hX',Y',hY',hne,hsub,hr⟩ := petal_regular hh hq hn hS hmatch hflower
  exact ⟨X',Y',N,hne,Disjoint.mono hX' hY' hxy,fun y h =>
    ⟨hsub y h,(hu y (hY' h)).2⟩,hr⟩

/-- The matching and screening parameter choices work at the same
    scale, with T = log n and g the square of the group count. -/
theorem high_of_bloom (hf : Bloom) : HighExtraction := by
  unfold HighExtraction
  filter_upwards [eventually_gt_atTop (0 : ℕ)] with h hh
  intro A L _ _
  filter_upwards [eventually_gt_atTop (0 : ℕ),match_budget h hh,label_budget h hh A L]
    with n hn hmatch hlabel
  intro G hk hs
  obtain ⟨ht,hg,hq,hq',hc,hd,hw⟩ := hlabel
  obtain ⟨X,Y,N,hx,hxy,hu,hr⟩ := regular_of_bloom hf hh hq' hmatch hs
  have hv : (Fintype.card (Fin n) : ℝ) ≤ Real.exp (Real.log n) := by
    rw [Fintype.card_fin,Real.exp_log (Nat.cast_pos.mpr hn)]
  exact ⟨Real.log n,ht,(groups n)^2,hg,make_screen hk hv hx hxy hu hr hh hq hc hd hw⟩

#print axioms regular_of_bloom
#print axioms high_of_bloom
end Erdos585.Dense
