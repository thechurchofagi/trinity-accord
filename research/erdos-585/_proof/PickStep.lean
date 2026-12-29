/- Apache-2.0. Halve the current graph, with two tests on the original edge space. -/
import PickFrame
import PickHalf
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T c r ε τ : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]
    {F : (V → ℝ) → V → ℝ}

lemma context_sub (a : HamInput H d C T g) (A : Finset V)
    {q : ↥A → Prop} (hb : ∀ i j : ↥A, H.Adj i.val j.val → (q i ↔ ¬q j)) :
    Context (H.induce (↑A : Set V)) q (fun _ v => v) 1 g T := by
  let K := H.induce (↑A : Set V)
  refine ⟨?_,hb,?_,?_⟩
  · change (Fintype.card ↥A:ℝ) ≤ Real.exp T
    rw [Fintype.card_coe]
    exact (Nat.cast_le.mpr (card_le_univ _)).trans a.1
  · intro v _ j
    exact Nat.cast_le.mpr (card_le_one.mpr fun _ hx _ hy =>
      (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm)
  · intro v _ w hw hl
    let e : K ↪g H := Embedding.induce (↑A : Set V)
    have h := a.2.1 _ (w.map e.toHom) (hw.map e.injective)
    rw [Walk.length_map] at h
    exact (h.not_ge hl).elim

def charge (H : SimpleGraph V) [DecidableRel H.Adj] (x y : Sym2 V → V)
    (A : Finset V) (l : Fin 3) (f : V → ℝ) :=
  let v := grad (X H x) (X H y) f
  v ⬝ᵥ (mat (X H x) (X H y) l A *ᵥ v)

def Halve (r c C τ T : ℝ) (g : ℕ) :=
  ∀ {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V} [DecidableRel H.Adj]
    {d : ℝ} {F : (V → ℝ) → V → ℝ} {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p],
    HamInput H d C T g → 2^400 ≤ d → 2*d ≤ (2*r)^2 →
    (∀ i ∈ H.edgeFinset, s(x i,y i) = i) → (∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i)) →
    (∀ i j, H.Adj i j → (p i ↔ ¬p j)) → InvertibleBand H F →
    ∀ ε : ℝ, (2*r)^(-(1:ℝ)/16) ≤ ε → ε ≤ 1/8 →
    ∀ A, Extra.Good H A r ε c T →
    ∃ B, Extra.Good H B (r/2) (4*ε) (216*c) T ∧
      ∀ l f, charge H x y B l (F f) ≤
        rate l * charge H x y A l (F f) + τ * massEn H (F f)

set_option maxRecDepth 5000 in
set_option maxHeartbeats 1000000 in
lemma step (hr : 2^2000 ≤ 2*r) (hc : 1 ≤ c) (hC : 1 ≤ C) (htau : 0 < τ) :
    ∃ L T₀ : ℝ, 0 < L ∧ 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ T →
      ∀ g : ℕ, L * Real.log T ≤ (g:ℝ) → Halve r c C τ T g := by
  obtain ⟨n,hn⟩ := pow_unbounded_of_one_lt (2*r) (by norm_num : (1:ℝ)<2)
  obtain ⟨m,hm⟩ := walsh_cost (Extra.width (2*r) n) (Extra.width (2*r) n)
  obtain ⟨j,hj⟩ := cost τ htau (fan (2*r) n) (fan (2*r) n)
  obtain ⟨L,T₀,hL,hT₀,hT⟩ := scale_radius 0 (max m j) (max c C)
  refine ⟨L,T₀,hL,hT₀,?_⟩
  intro T ht g hg V _ _ H _ d F x y p _ a hd hcol he hp hb hF ε heps heps' A ha
  obtain ⟨s,_,hℓ,hC',hg',hv⟩ := hT T ht
  obtain ⟨hw,hw'⟩ := hm s (max_le_iff.mp hℓ).1
  obtain ⟨hf,hf'⟩ := hj s (max_le_iff.mp hℓ).2
  have hlen : 2*(16*s)+2 ≤ g := by
    have h₀ : 2*((32*0+64)*s)+2 ≤ g := by exact_mod_cast hg'.trans hg
    omega
  rw [max_mul_of_nonneg _ _ (sq_nonneg _),max_le_iff] at hC'
  obtain ⟨P,hsize,hfix,hrow,hcon⟩ :=
    ambient_frame a hd hC (hT₀.trans ht) hC'.2 hlen hv he hp hb hF
  obtain ⟨hne,hrows,q,_,hside,hgap⟩ := ha
  let _ : Nonempty ↥A := hne.to_subtype
  let G := H.induce (↑A : Set V)
  have hr₂ : 0 < 2*r := lt_of_lt_of_le (by positivity) hr
  have hr₀ : 0 < r := by linarith only [hr₂]
  have hε₀ : 0 ≤ ε := (Real.rpow_nonneg (by positivity) _).trans heps
  have hpos : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hdeg (v) : (H.degree v:ℝ) ≤ (2*r)^2 :=
    (pool_degrees a hd v).2.trans ((by linarith only [hpos] : 6*d/5 ≤ 2*d).trans hcol)
  have h₁ (v) : (1-ε)*r ≤ (#(Extra.rows H A v):ℝ) ∧
      (#(Extra.rows H A v):ℝ) ≤ (1+ε)*r := by rw [Extra.row_card]; exact hrows v
  have h₂ (i : ↥A) : (1-ε)*r ≤ (G.degree i:ℝ) ∧ (G.degree i:ℝ) ≤ (1+ε)*r := by
    have h := h₁ i.val
    rw [Extra.row_self,card_neighborFinset_eq_degree] at h
    exact h
  have hu := mul_le_mul_of_nonneg_right heps' hr₀.le
  have htop (i) : (G.degree i:ℝ) ≤ 9/16*(2*r) := by linarith only [hu,(h₂ i).2]
  have h₃ (i) : 2*r/3 ≤ (G.degree i:ℝ) ∧ (G.degree i:ℝ) ≤ 2*r := by
    constructor <;> linarith only [hu,(h₂ i).1,(h₂ i).2,hr₀]
  have h₄ (i) : 2*r/3 ≤ (#(Extra.rows H A i):ℝ) ∧ (#(Extra.rows H A i):ℝ) ≤ 2*r := by
    constructor <;> linarith only [hu,(h₁ i).1,(h₁ i).2,hr₀]
  obtain ⟨hadj,hinj⟩ := ambient_index he
  obtain ⟨S,hs,hsr,hsg,htest⟩ := half G q (Extra.rows H A) hr hc (hT₀.trans ht) htau hn.le
    hC'.1 hlen hv hw hw' hf hf' (context_sub a A hside) htop hgap
    (fun i => ⟨i.val,Extra.row_self H A i⟩) h₃ h₄
    (fun i => by rw [Extra.row_col]; exact hdeg i.val) hdeg (X H x) (X H y) hadj hinj P hrow hcon hsize
  refine ⟨S.image Subtype.val,⟨hs.image _,?_,Extra.gap_next H A S q hside hsg⟩,?_⟩
  · intro v
    have h := Extra.half_rows hr₀ hε₀ heps' heps h₂ _ (h₁ v) (hsr v)
    rw [Extra.row_next] at h
    exact h
  · intro l f
    have h := htest l _ (hfix f)
    rw [(ambient_eq he A (F f)).1] at h
    exact h

#print axioms step
end
end Erdos585.Pick

