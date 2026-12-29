/- Apache-2.0. Unconditional assembly from a single weighted host.
   No partition, matching, permutation, labels or path family are inputs. -/
import PairedHost
namespace Erdos585.Switching
open Energy Posa SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}


def Covered (H : SimpleGraph V) [DecidableRel H.Adj] (d T : ℝ) : Prop :=
  ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (_ : Nonempty I)
      (l r : I ↪ V) (J : SimpleGraph V),
    (∀ i j, l i ≠ r j) ∧ (∀ v, (∃ i, l i = v) ∨ ∃ i, r i = v) ∧
    J ≤ H ∧ (∀ i, H.Adj (l i) (r i)) ∧ (∀ i, ¬J.Adj (l i) (r i)) ∧
    PathCovers H (Function.Embedding.refl V) J l r d T

theorem cover_from_host [Nonempty V] {D B : ℝ}
    (a : HamInput H d C T g) (hc : 0 < C)
    (b : PairedHost H D B T) (hb : 0 < B)
    (hd : 2^400 ≤ d) (hD : 4000000 ≤ D) (hdT : d ≤ T)
    (hcomp : 640^2*d ≤ D^2)
    (hT : max (10^16) (max (160*B+1) (1/B)) ≤ T)
    (hg : 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    Covered H d T := by
  obtain ⟨I,_,_,_,l,r,J,_,p,_,w,hle,hl,hr,hm,hx,hbip,hgap,hw,hs⟩ := b
  refine ⟨I,inferInstance,inferInstance,inferInstance,l,r,J,?_,?_,hle,hm,hx,?_⟩
  · exact fun i j hij => ((hl _).mp ⟨i,hij⟩) ((hr _).mp ⟨j,rfl⟩)
  · intro v
    rw [hl,hr]
    exact or_iff_not_imp_left.mpr not_not.mp
  · exact lemma62 a hc (Function.Embedding.refl V) (fun _ _ h => hle h) hl hr hm hx
      hbip hgap hw hs hd hD hdT hcomp hb hT hg

/-- Same quantifier order and input graphs as the Hamiltonicity criterion. -/
theorem cover_from_input :
    ∃ M : ℝ, ∀ d : ℝ, M ≤ d → ∀ C : ℝ, 0 < C →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V] (H : SimpleGraph V)
        [DecidableRel H.Adj], HamInput H d C T g → Covered H d T := by
  obtain ⟨M,hM,hsplit⟩ := split_all.{0,0}
  refine ⟨2 * max M (max (2^3000) 4000000),?_⟩
  intro d hd C hc
  have ha : max M (max (2^3000) 4000000) ≤ d/2 := by linarith only [hd]
  obtain ⟨hm,hb⟩ := max_le_iff.mp ha
  obtain ⟨hd',hD⟩ := max_le_iff.mp hb
  have hd₁ : 2^400 ≤ d := (hM.trans hm).trans (by linarith only [hD])
  have hp : 0 < d := by linarith only [hD]
  have he : 640^2*d ≤ (d/2)^2 := by
    nlinarith only [mul_nonneg (sub_nonneg.mpr hD) hp.le]
  obtain ⟨A,T₀,hA,hT₀,hs⟩ := hsplit (d/2) hm 1 C hc.le
  let B := stretch 1 C
  have hB : 0 < B := by unfold B stretch; positivity
  let R := 10000000000*(40000/Real.log d + 16)
  let t := max (10^16) (max (160*B+1) (1/B))
  refine ⟨max A R,max T₀ (max d t),lt_of_lt_of_le hA (le_max_left _ _),
    hT₀.trans (le_max_left _ _),?_⟩
  intro T hT g hg V _ _ _ H _ h
  obtain ⟨ht,hz⟩ := max_le_iff.mp hT
  obtain ⟨hdT,ht'⟩ := max_le_iff.mp hz
  have hl := Real.log_nonneg (hT₀.trans ht)
  obtain ⟨p,_,x,y,hsides,hstate⟩ := ham_state h
  have hcy : Cycles H p (fun _ v => v) g := fun v _ P hP hlen =>
    ((not_lt_of_ge hlen) (h.2.1 _ P hP)).elim
  have hdeg : d/2*2^1 = d := by ring
  obtain ⟨L,hL⟩ := hs T ht g ((mul_le_mul_of_nonneg_right (le_max_left _ _) hl).trans hg)
    H x y p (fun _ v => v) H.edgeFinset h.1 hcy (by rw [hdeg];exact hstate)
  obtain ⟨F,hf,U,hu,hne⟩ := one_lt_card.mp (show 1 < #L by rw [hL.card];decide)
  have hb' := paired_of_split hsides hd' (hL.good F hf).2.2 (hL.good U hu).2.2
    (hL.sep F hf U hu hne)
  exact cover_from_host h hc hb' hB hd₁ hD hdT he ht'
    ((mul_le_mul_of_nonneg_right (le_max_right A R) hl).trans hg)

#print axioms cover_from_input
end
end Erdos585.Switching
