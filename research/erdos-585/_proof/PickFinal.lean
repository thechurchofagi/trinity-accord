/- Apache-2.0. Trim the preliminary sample once. Neither original energy
   increases and every original row still meets the final set. -/
import PickRounds
import PickTrim
import DropUResidual
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T c r ε τ : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]
    {F : (V → ℝ) → V → ℝ}

open Weave Separate

def trimmed (H : SimpleGraph V) [DecidableRel H.Adj] (p : V → Prop) [DecidablePred p]
    (d c T : ℝ) (A U : Finset V) :=
  U ⊆ A ∧ U.Nonempty ∧ (∀ v, ∃ u ∈ U, H.Adj v u) ∧
  Gap (H.induce (↑U : Set V)) (fun i => p i.val) ((2*c)*T^2) ∧
  CutOK (H.induce (↑U : Set V)) d

lemma trim_rule (hr : 2^6000 ≤ r) (hc : 1 ≤ c) :
    ∃ L T₀ : ℝ, 0 < L ∧ 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ T →
    ∀ g : ℕ, L * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V]
      {H : SimpleGraph V} [DecidableRel H.Adj] {C d ε : ℝ} {p : V → Prop} [DecidablePred p],
      HamInput H d C T g → (∀ i j, H.Adj i j → (p i ↔ ¬p j)) →
      2^400 ≤ d → 2*d ≤ r^2 → ε ≤ r^(-(1:ℝ)/48)/2 →
      ∀ A : Finset V, Extra.Good H A r ε c T → ∃ U, trimmed H p r c T A U := by
  obtain ⟨L,T₀,hL,hT,h⟩ := trim_ambient r c hr hc
  refine ⟨L,T₀,hL,hT,?_⟩
  intro T ht g hg V _ _ H _ C d ε p _ a hb hd hd' hε A hA
  obtain ⟨hne,hw,p',_,hb',hgap⟩ := hA
  let _ : Nonempty ↥A := hne.to_subtype
  let G := H.induce (↑A : Set V)
  let q := fun v : ↥A => p v.val
  have hq (i j : ↥A) (hij : G.Adj i j) : q i ↔ ¬q j := hb _ _ hij
  have hgap' : Gap G q (c*T^2) := gap_recolour hb' hq hgap
  have hctx := context_sub a A (q:=q) hq
  have hcy : Split.NoShort G g := by
    intro v w hW
    let e : G ↪g H := Embedding.induce (↑A : Set V)
    simpa only [Walk.length_map] using a.2.1 _ (w.map e.toHom) (hW.map e.injective)
  have hpos : 0 < r := lt_of_lt_of_le (by positivity) hr
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hrow (v) : |(#(Extra.rows H A v):ℝ) - r| ≤ r^(-(1:ℝ)/48)/2*r := by
    rw [Extra.row_card,abs_le]
    constructor <;> linarith only [(hw v).1,(hw v).2,mul_le_mul_of_nonneg_right hε hpos.le]
  have hcol (i : ↥A) : (#(univ.filter fun v => i ∈ Extra.rows H A v):ℝ) ≤ r^2 := by
    rw [Extra.row_col]
    exact (pool_degrees a hd i.val).2.trans (by linarith only [hd',hd₀])
  obtain ⟨J,hj,hn,hj',hcut⟩ := h T ht g hg G q hctx.size hcy hq hgap' (Extra.rows H A)
    (fun i => ⟨i.val,Extra.row_self H A i⟩) hrow hcol
  refine ⟨J.image Subtype.val,?_,hj.image _,?_,gap_cut_next H A J p hb hj' hcut⟩
  · intro v hv
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    exact i.property
  · intro v
    obtain ⟨i,hi⟩ := hn v
    obtain ⟨h₁,h₂⟩ := mem_inter.mp hi
    exact ⟨i.val,mem_image_of_mem _ h₂,(mem_filter.mp h₁).2⟩

lemma last_load (a : HamInput H d C T g) (hd : 2^400 ≤ d) {A U : Finset V} {q : ℝ}
    (hq : 0 < q) (hε : ε ≤ 1/8) (hA : Extra.Good H A (q*d) ε c T)
    (hu : U ⊆ A) (v : V) : Link.load (W H v) U ≤ 4*q := by
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hl := (pool_degrees a hd v).1
  have hp : 0 < (H.degree v:ℝ) := lt_of_lt_of_le (by positivity) hl
  rw [pool_load,div_le_iff₀ hp]
  refine (Nat.cast_le.mpr (card_le_card (inter_subset_inter Subset.rfl hu))).trans ?_
  exact (hA.2.1 v).2.trans (by
    linarith only [mul_le_mul_of_nonneg_right hε (mul_pos hq hd₀).le,
      mul_le_mul_of_nonneg_left hl hq.le,mul_pos hq hd₀])

lemma last_energy {U A : Finset V} (hs : U ⊆ A) (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    {a b : ℝ} (f : V → ℝ) (ha : charge H x y A 0 f ≤ a * massEn H f)
    (hb : charge H x y A 1 f ≤ b * massEn H f) :
    zoneMass H U f ≤ a * massEn H f ∧
      en (inside H.edgeFinset x y U) x y f ≤ b * massEn H f := by
  obtain ⟨_,hv,hw⟩ := ambient_eq he U f
  rw [← hv,← hw]
  exact ⟨(mask_mono _ _ hs _ _).trans ha,(mask_mono _ _ hs _ _).trans hb⟩

#print axioms trim_rule
#print axioms last_energy
end
end Erdos585.Pick

