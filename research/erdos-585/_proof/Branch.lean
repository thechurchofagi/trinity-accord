/- Apache-2.0. Partition on one fixed vertex type through any number of splits. -/
import EdgeSign
import EdgeBisect
import CycleEnd
import State

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}

structure Parts {E : Type*} [DecidableEq E] (F : Finset E) (n : ℕ)
    (P : Finset E → Prop) (L : Finset (Finset E)) : Prop where
  card : #L = n
  cover : L.biUnion id = F
  sep : ∀ U∈L, ∀ W∈L, U ≠ W → Disjoint U W
  good : ∀ U∈L, U.Nonempty ∧ P U

section
variable {E : Type*} [DecidableEq E] {U W : Finset E} {P : Finset E → Prop}
    {L J : Finset (Finset E)} {n : ℕ}

theorem Parts.sub (h : Parts U n P L) {Z} (hz : Z ∈ L) : Z ⊆ U := by
  rw [← h.cover]
  exact subset_biUnion_of_mem id hz

theorem Parts.combine {F : Finset E} (hl : Parts U n P L) (hj : Parts (F \ U) n P J)
    (hu : U ⊆ F) : Parts F (2*n) P (L ∪ J) := by
  have hsep (a) (ha : a∈L) (b) (hb : b∈J) : Disjoint a b :=
    Finset.disjoint_left.mpr fun _ ha' hb' => (mem_sdiff.mp (hj.sub hb hb')).2 (hl.sub ha ha')
  have hd : Disjoint L J := by
    apply Finset.disjoint_left.mpr
    intro a ha ha'
    obtain ⟨e,he⟩ := (hl.good a ha).1
    exact Finset.disjoint_left.mp (hsep a ha a ha') he he
  refine ⟨?_,?_,?_,?_⟩
  · rw [card_union_of_disjoint hd,hl.card,hj.card,two_mul]
  · rw [union_biUnion,hl.cover,hj.cover,union_sdiff_of_subset hu]
  · intro a ha b hb hn
    rcases mem_union.mp ha with h|h <;> rcases mem_union.mp hb with g|g
    · exact hl.sep a h b g hn
    · exact hsep a h b g
    · exact (hsep b g a h).symm
    · exact hj.sep a h b g hn
  · intro a ha
    exact (mem_union.mp ha).elim (hl.good a) (hj.good a)
end

def stretch (i : ℕ) (c : ℝ) := (1001/999:ℝ)^i * c

/-- One universal degree threshold. The number of rounds and the initial
Poincaré coefficient are arbitrary and fixed before the size threshold. -/
theorem split_all :
    ∃ M : ℝ, 2^400 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, ∀ c : ℝ, 0 ≤ c →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (b : V → V → B) (F : Finset (Sym2 V)),
    (Fintype.card V:ℝ) ≤ Real.exp T → Cycles G right b g₀ →
    State G x y right b F (2^a) (d*2^a) (c*T^2) →
    ∃ L, Parts F (2^a) (fun U => State G x y right b U 1 d (stretch a c * T^2) ∧
      Ready G x y (side right) U (stretch a c * T^2) d (tau d) g₀) L := by
  obtain ⟨M,_,hm⟩ := available54.{u,w} (show (0:ℝ)<1/1000 by norm_num)
  refine ⟨max (2^400) M,le_max_left _ _,?_⟩
  intro d hd a
  obtain ⟨hd',hdM⟩ := max_le_iff.mp hd
  have hp : 0 < d := lt_of_lt_of_le (by positivity) hd'
  induction a with
  | zero =>
    intro c hc
    refine ⟨1,1,by norm_num,le_rfl,?_⟩
    intro T _ g₀ _ V B _ _ _ _ G _ x y right _ b F _ hcy H
    simp only [pow_zero,mul_one] at H
    refine ⟨{F},card_singleton _,by simp,?_,?_⟩
    · simp
    · intro U hu
      obtain rfl := mem_singleton.mp hu
      simp only [stretch,pow_zero,one_mul]
      exact ⟨H.nonempty hd',H,H.sub,H.ends,H.oriented,H.gap,H.bal,
        no_short H.sub H.ends H.sides hcy H.size⟩
  | succ a ih =>
    intro c hc
    let D := d*2^(a+1)
    have h1 : 1 ≤ (2:ℝ)^(a+1) := one_le_pow₀ (by norm_num)
    have hD : (2:ℝ)^400 ≤ D := hd'.trans (le_mul_of_one_le_right hp.le h1)
    obtain ⟨A,S,hA,hS,ha⟩ := hm D _ h1 (mul_le_mul_of_nonneg_right hdM (by positivity)) c hc
    obtain ⟨E,L,hE,hL,he⟩ := ih (1001/999*c) (by positivity)
    refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
    intro T ht g₀ hg V B _ _ _ _ G _ x y right _ b F hv hcy H
    obtain ⟨hs,hl⟩ := max_le_iff.mp ht
    have hlog := Real.log_nonneg (hS.trans hs)
    have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
    have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
    have av := ha T hs g₀ hA' G x y right b F hv H.sub H.ends H.sides (H.degrees hD)
      (fun j => by exact_mod_cast H.size j) hcy H.gap
    rw [pow_succ' (2:ℕ)] at H ⊢
    obtain ⟨R,hr,sr,fr,br,bl⟩ := bisect av H.size
    have down (U : Finset (Sym2 V)) (hU : U ⊆ F) (su : Spectral F U x y)
        (fu : FlowError F U x y univ (err D)) (bu : ∀ j, Split.deg U (blockOf x y b) j ≤ 2^a) :=
      H.child hD (by positivity) hU su fu bu
    have h₁ := down R hr sr fr br
    have h₂ := down (F \ R) sdiff_subset (sr.other hr) (fr.other hr) bl
    rw [show d*2^(a+1)/2 = d*2^a by ring,← mul_assoc] at h₁ h₂
    have ht' := he T hl g₀ hE' G x y right b
    obtain ⟨P,hP⟩ := ht' R hv hcy h₁
    obtain ⟨Q,hQ⟩ := ht' (F \ R) hv hcy h₂
    rw [show stretch (a+1) c = stretch a (1001/999*c) by unfold stretch; ring]
    exact ⟨P ∪ Q,Parts.combine hP hQ hr⟩

#print axioms Parts.combine
#print axioms split_all
end
end Erdos585.Common
