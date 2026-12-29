/- Apache-2.0. Balance a nearly regular induced graph by deleting vertices
   while retaining a witness in every original row. -/
import PickTrimReservoir
import PickTrimInduce
namespace Erdos585.Weave
open Common Finset Energy SimpleGraph Separate
noncomputable section

theorem trim_ambient (d C : ℝ) (hd : 2^6000 ≤ d) (hc : 1 ≤ C) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
      (H : SimpleGraph V) [DecidableRel H.Adj] (p : V → Prop) [DecidablePred p],
      (Fintype.card V:ℝ) ≤ Real.exp T → Split.NoShort H g →
      (∀ i j, H.Adj i j → (p i ↔ ¬p j)) → Gap H p (C*T^2) →
      ∀ {R : Type} [Fintype R] [DecidableEq R] (N : R → Finset V),
      (∀ i, ∃ r, N r = H.neighborFinset i) →
      (∀ r, |(#(N r):ℝ) - d| ≤ d^(-(1:ℝ)/48)/2*d) →
      (∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ d^2) →
      ∃ J : Finset V, J.Nonempty ∧ (∀ r, (N r ∩ J).Nonempty) ∧
        Gap (H.induce (↑J : Set V)) (fun i => p i.val) ((2*C)*T^2) ∧
        CutOK (H.induce (↑J : Set V)) d := by
  have hbase : 65536*(↑(1:ℕ):ℝ) ≤ d :=
    ((by norm_num : 65536*(↑(1:ℕ):ℝ) ≤ 2^16).trans
      (pow_le_pow_right₀ (by norm_num) (by decide : 16 ≤ 6000))).trans hd
  obtain ⟨A,S,hA,hS,ha⟩ := trim_reservoir d C hd hc
  obtain ⟨E,L,_,_,he⟩ := trim_vertex_signing.{0,0} d 1 hd le_rfl hbase C hc
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g hg V _ _ _ H _ p _ hn hcy hb hgap R _ _ N hself hrow hcol
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  let b := fun _ v : V => v
  have hh : Context H p b 1 g T := by
    refine ⟨hn,hb,?_,?_⟩
    · intro v _ j
      exact Nat.cast_le.mpr (card_le_one.mpr fun _ hx _ hy =>
        (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm)
    · intro v _ q hq hlen
      exact ((hcy v q hq).not_ge hlen).elim
  obtain ⟨x,y,heq,hside,hblock,hp,hvol,_⟩ :=
    present_edges H p b hb (Nat.cast_nonneg 1) hh.blocks hgap
  have K : TrimNear H x y p b H.edgeFinset 1 d (C*T^2) := by
    refine ⟨Subset.rfl,heq,hside,fun j => Nat.cast_le.mp (hblock j),hp,?_⟩
    intro i
    obtain ⟨r,hr⟩ := hself i
    rw [hvol,← card_neighborFinset_eq_degree,← hr]
    exact hrow r
  obtain ⟨U,hpool,hlow,hur,htouch⟩ := ha T hs g hA' H p hh x y K N hself hrow hcol
  obtain ⟨a,hfrac⟩ := trim_fractional_pool K hd hpool hlow hur
  obtain ⟨Z,hZ,hz,hcut⟩ := trim_integral_pool hpool hfrac
    (he T hl g hE' H p b hh x y H.edgeFinset K U hpool)
  obtain ⟨herase,hg'⟩ := hpool.2.2 Z hZ hz
  have hbal : Balance (kept H.edgeFinset x y Z) x y (univ \ Z) (side p) d (trim_tau d) := by
    by_contra h
    obtain ⟨W,hw⟩ := trim_narrow_cut hd hz herase h
    exact hcut W hw
  refine ⟨univ \ Z,hz.1,?_,?_,trim_cut hd heq hside hbal⟩
  · intro r
    obtain ⟨i,hi⟩ := htouch r
    obtain ⟨hi,hi'⟩ := mem_sdiff.mp hi
    exact ⟨i,mem_inter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,fun h => hi' (hZ h)⟩⟩⟩
  · rw [mul_assoc]
    exact trim_gap hb heq hg'

#print axioms trim_ambient
end
end Erdos585.Weave
