/- Apache-2.0. Integral factors in the separated classes, on the same vertices. -/
import Dichotomy
import Factor
import FactorBridge

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {g₀ a : ℕ} {d C : ℝ}
    {x y : Sym2 V → V} {F : Finset (Sym2 V)} {Z : Finset V}

def RegularEdges (E : Finset (Sym2 V)) (k : ℕ) : Prop := by
  classical
  exact (Split.sub E).IsRegularOfDegree k

private lemma small_tau (hd : (2:ℝ)^3000 ≤ d) : tau d ≤ 1 :=
  (tau_small ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : 400 ≤ 3000)).trans hd)).trans (by norm_num)

theorem regular_factor (h : Ready G x y (side right) F C d (tau d) g₀)
    (hd : (2:ℝ)^3000 ≤ d) (k : ℕ) (hk : (2:ℝ)*k ≤ d) :
    ∃ U ⊆ F, RegularEdges U k := by
  classical
  obtain ⟨U,hu,hdeg⟩ := factor_of_balance h.2.2.1 h.2.2.2.2.1
    (lt_of_lt_of_le (by positivity) hd) (small_tau hd) k hk
  exact ⟨U,hu,factor_degree G x y (hu.trans h.1) (fun i hi => h.2.1 i (hu hi)) hdeg⟩

theorem cycle_cover (h : Ready G x y (side right) F C d (tau d) g₀)
    (hd : (2:ℝ)^3000 ≤ d) :
    ∃ U ⊆ F, RegularEdges U 2 ∧ ∃ M ⊆ U, RegularEdges M 1 ∧ RegularEdges (U \ M) 1 := by
  classical
  have h4 : (2:ℝ)*(↑(2:ℕ):ℝ) ≤ d := (show (2:ℝ)*(↑(2:ℕ):ℝ) ≤ 2^2 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 2 ≤ 3000)).trans hd)
  obtain ⟨U,hu,hdeg⟩ := factor_of_balance h.2.2.1 h.2.2.2.2.1
    (lt_of_lt_of_le (by positivity) hd) (small_tau hd) 2 h4
  have hs := hu.trans h.1
  have he : ∀ i ∈ U, s(x i,y i) = i := fun i hi => h.2.1 i (hu hi)
  obtain ⟨M,hm,h₁,h₂⟩ := two_matchings G x y hs he (right:=right)
    (fun i hi => h.2.2.1 _ (hu hi)) hdeg
  have hh : U \ M ⊆ U := sdiff_subset
  exact ⟨U,hu,factor_degree G x y hs he hdeg,M,hm,
       factor_degree G x y (hm.trans hs) (fun i hi => he i (hm hi)) h₁,
       factor_degree G x y (hh.trans hs) (fun i hi => he i (hh hi)) h₂⟩

theorem Finish.two_covers (h : Finish G right x y F Z d C a g₀)
    (ha : 1 < (2:ℕ)^a) (hd : (2:ℝ)^3000 ≤ d) :
    let A := univ \ Z
    let J := G.induce (↑A : Set V)
    A.Nonempty ∧ ∃ R W : Finset (Sym2 ↥A),
      R ⊆ J.edgeFinset ∧ W ⊆ J.edgeFinset ∧ Disjoint R W ∧
      RegularEdges R 2 ∧ RegularEdges W 2 := by
  let A := univ \ Z
  let J := G.induce (↑A : Set V)
  obtain ⟨u,v,U,L,_,hp⟩ := h
  obtain ⟨R,hr,W,hw,hne⟩ := Finset.one_lt_card.mp (ha.trans_eq hp.card.symm)
  obtain ⟨hneR,hR,_⟩ := hp.good R hr
  have hW := (hp.good W hw).2.1
  obtain ⟨i,_⟩ := hneR
  obtain ⟨P,hP,hp',_⟩ := cycle_cover hR hd
  obtain ⟨Q,hQ,hq',_⟩ := cycle_cover hW hd
  exact ⟨⟨(u i).val,(u i).property⟩,P,Q,hP.trans hR.1,hQ.trans hW.1,
    (hp.sep R hr W hw hne).mono hP hQ,hp',hq'⟩

#print axioms regular_factor
#print axioms cycle_cover
#print axioms Finish.two_covers
end
end Erdos585.Common
