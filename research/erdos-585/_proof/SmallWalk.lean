/- Apache-2.0. Charge a short cycle to the more probable orientation of a
   walk from its basepoint. The transition kernel may depend on that point. -/
import Endpoints
namespace Erdos585.Dense.Small
open SimpleGraph Finset
noncomputable section
variable {V : Type} {J : SimpleGraph V} {v u z : V}

private lemma union_bound {ι α : Type*} [DecidableEq α] (s : Finset ι)
    (t : ι → Finset α) {f : α → ℝ} (hf : ∀ a, 0 ≤ f a) :
    ∑ a ∈ s.biUnion t, f a ≤ ∑ i ∈ s, ∑ a ∈ t i, f a := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [biUnion_insert,sum_insert hi]
    have he := sum_union_inter (s₁:=t i) (s₂:=s.biUnion t) (f:=f)
    have hz : 0 ≤ ∑ a ∈ t i ∩ s.biUnion t, f a := sum_nonneg fun a _ => hf a
    linarith

def NearRoot (J : SimpleGraph V) (v : V) (g : ℕ) (u : V) :=
  ∃ p : J.Walk v u, p.length ≤ g

def mass (t : V → V → ℝ) (p : J.Walk u z) :=
  (p.darts.map (fun e => t e.fst e.snd)).prod

lemma mass_nn {t : V → V → ℝ} (hn : ∀ a b, 0 ≤ t a b) (p : J.Walk u z) :
    0 ≤ mass t p := by
  induction p with
  | nil => simp [mass]
  | @cons a b _ ha p ih =>
    change 0 ≤ t a b * mass t p
    exact mul_nonneg (hn a b) ih

lemma mass_reverse {t : V → V → ℝ} {g : ℕ} {r : ℝ}
    (hn : ∀ a b, 0 ≤ t a b)
    (he : ∀ a b, NearRoot J v g a → NearRoot J v g b → J.Adj a b →
      r^2 ≤ t a b * t b a)
    (p : J.Walk u z) (l : J.Walk v u) (hl : l.length + p.length ≤ g) :
    (r^2)^p.length ≤ mass t p * mass t p.reverse := by
  induction p with
  | nil => simp [mass]
  | @cons a b _ ha p ih =>
    have hlen : (l.append ha.toWalk).length = l.length + 1 := by simp
    rw [Walk.length_cons] at hl ⊢
    have htail := ih (l.append ha.toWalk) (by omega)
    have hhead := he a b ⟨l,by omega⟩ ⟨l.append ha.toWalk,by omega⟩ ha
    rw [pow_succ,Walk.reverse_cons]
    have hr : mass t (p.reverse.append (Walk.cons ha.symm .nil)) =
        mass t p.reverse * t b a := by
      simp [mass,Walk.darts_append]
    rw [hr]
    change (r^2)^p.length * r^2 ≤ t a b * mass t p * (mass t p.reverse * t b a)
    exact (mul_le_mul htail hhead (sq_nonneg _) (mul_nonneg (mass_nn hn _) (mass_nn hn _))).trans_eq
      (by ring)

variable [Fintype V] [DecidableEq V] [DecidableRel J.Adj]

def rooted (J : SimpleGraph V) [DecidableRel J.Adj] (b : V) :
    (n : ℕ) → (a : V) → Finset (J.Walk a b)
  | 0, a => if h : a = b then by subst a; exact {.nil} else ∅
  | n+1, a => Finset.univ.biUnion fun w : J.neighborSet a =>
      (rooted J b n w.val).map ⟨Walk.cons w.property, fun _ _ h => by cases h; rfl⟩

lemma rooted_mem (p : J.Walk u z) : p ∈ rooted J z p.length u := by
  induction p with
  | nil => simp [rooted]
  | @cons a b _ h p ih =>
    rw [Walk.length_cons,rooted]
    exact mem_biUnion.mpr ⟨⟨b,h⟩,mem_univ _,mem_map.mpr ⟨p,ih,rfl⟩⟩

lemma mass_sum {t : V → V → ℝ} (hn : ∀ a b, 0 ≤ t a b)
    (hs : ∀ a, ∑ b ∈ J.neighborFinset a, t a b ≤ 1/2) (n : ℕ) (a b : V) :
    (∑ p ∈ rooted J b n a, mass t p) ≤ (1/2:ℝ)^n := by
  classical
  induction n generalizing a with
  | zero =>
    by_cases h : a = b
    · subst a; simp [rooted,mass]
    · simp [rooted,h]
  | succ n ih =>
    rw [rooted]
    refine (union_bound _ _ (fun p => mass_nn hn p)).trans ?_
    rw [pow_succ']
    have htotal : ∑ w : J.neighborSet a, t a w.val ≤ 1/2 := by
      rw [← sum_subtype (J.neighborFinset a) (p:=fun w => w ∈ J.neighborSet a)
        (fun w => mem_neighborFinset _ _ _) (t a)]
      exact hs a
    apply le_trans _ (mul_le_mul_of_nonneg_right htotal (by positivity : 0 ≤ (1/2:ℝ)^n))
    rw [sum_mul]
    apply sum_le_sum
    intro w _
    rw [sum_map]
    change (∑ p ∈ rooted J b n w.val, t a w.val * mass t p) ≤ _
    rw [← mul_sum]
    exact mul_le_mul_of_nonneg_left (ih w.val) (hn a w.val)


variable {g : ℕ} {r : ℝ}

/-- A substochastic-kernel certificate within each ball. No consistency
    of the different kernels beyond the indicated condition is needed. -/
def Tilt (J : SimpleGraph V) [DecidableRel J.Adj] (g : ℕ) (r : ℝ) :=
  ∀ v : V, ∃ t : V → V → ℝ, (∀ a b, 0 ≤ t a b) ∧
    (∀ a, ∑ b ∈ J.neighborFinset a, t a b ≤ 1/2) ∧
    ∀ a b, NearRoot J v g a → NearRoot J v g b → J.Adj a b → r^2 ≤ t a b * t b a

theorem bad_budget (hr : 0 ≤ r) (ht : Tilt J g r) :
    ∃ bad : Finset (Finset (Sym2 V)),
      (∀ B ∈ bad, B ⊆ J.edgeFinset ∧ B.Nonempty) ∧
      (∀ v, ∀ p : J.Walk v v, p.IsCycle → p.length ≤ g →
        ∃ B ∈ bad, ∀ e ∈ B, e ∈ p.edges) ∧
      ∑ B ∈ bad, r^B.card ≤ Fintype.card V := by
  classical
  choose t hn hs he using ht
  let pay (v : V) (p : J.Walk v v) : Finset (Finset (Sym2 V)) :=
    if p.IsCycle ∧ r^p.length ≤ mass (t v) p then {p.edges.toFinset} else ∅
  let bills (v : V) (n : ℕ) := (rooted J v (n+1) v).biUnion (pay v)
  let allBills (v : V) := (range g).biUnion (bills v)
  let bad := univ.biUnion allBills
  have insert_cycle (v) (p : J.Walk v v) (hc : p.IsCycle) (hl : p.length ≤ g)
      (hm : r^p.length ≤ mass (t v) p) : p.edges.toFinset ∈ bad := by
    have hpos := (Walk.isCycle_iff_isPath_tail_and_le_length.mp hc).2
    refine mem_biUnion.mpr ⟨v,mem_univ _,mem_biUnion.mpr ⟨p.length-1,
      mem_range.mpr (by omega),mem_biUnion.mpr ⟨p,?_,?_⟩⟩⟩
    · rw [Nat.sub_add_cancel (by omega)]
      exact rooted_mem p
    · simp [pay,hc,hm]
  refine ⟨bad,?_,?_,?_⟩
  · intro B hB
    obtain ⟨v,_,hB⟩ := mem_biUnion.mp hB
    obtain ⟨n,_,hB⟩ := mem_biUnion.mp hB
    obtain ⟨p,_,hB⟩ := mem_biUnion.mp hB
    unfold pay at hB
    split at hB
    · rename_i hc
      obtain rfl := mem_singleton.mp hB
      refine ⟨fun e h => mem_edgeFinset.mpr (p.edges_subset_edgeSet (List.mem_toFinset.mp h)),?_⟩
      rw [← card_pos,List.toFinset_card_of_nodup hc.1.isCircuit.isTrail.edges_nodup,
        Walk.length_edges]
      exact lt_of_lt_of_le (by decide : 0 < 3) (Walk.isCycle_iff_isPath_tail_and_le_length.mp hc.1).2
    · simp at hB
  · intro v p hc hl
    refine ⟨p.edges.toFinset,?_,fun e h => List.mem_toFinset.mp h⟩
    by_cases hh : r^p.length ≤ mass (t v) p
    · exact insert_cycle v p hc hl hh
    have hh' : r^p.length ≤ mass (t v) p.reverse := by
      by_contra! hh'
      have hrp := mass_reverse (hn v) (he v) p .nil (by simpa using hl)
      rw [← pow_mul,Nat.mul_comm,pow_mul,sq] at hrp
      exact not_lt.mpr hrp (mul_lt_mul' (lt_of_not_ge hh).le hh' (mass_nn (hn v) p.reverse)
        ((mass_nn (hn v) p).trans_lt (lt_of_not_ge hh)))
    simpa using insert_cycle v p.reverse hc.reverse (by simpa using hl) (by simpa using hh')
  · let cost (B : Finset (Sym2 V)) := r^B.card
    have hz (B) : 0 ≤ cost B := pow_nonneg hr _
    have hpay (v) (p : J.Walk v v) : ∑ B ∈ pay v p, cost B ≤ mass (t v) p := by
      unfold pay
      split
      · rename_i hp
        rw [sum_singleton]
        unfold cost
        rw [List.toFinset_card_of_nodup hp.1.isCircuit.isTrail.edges_nodup, Walk.length_edges]
        exact hp.2
      · rw [sum_empty]
        exact mass_nn (hn v) p
    have hbill (v) (n) : ∑ B ∈ bills v n, cost B ≤ (1/2:ℝ)^(n+1) :=
      (union_bound _ _ hz).trans
        ((sum_le_sum (fun p _ => hpay v p)).trans (mass_sum (hn v) (hs v) _ v v))
    have hg : ∑ i ∈ range g, (1/2:ℝ)^(i+1) ≤ 1 := by
      simp_rw [pow_succ, ← sum_mul]
      linarith only [geom_sum_mul (1/2:ℝ) g,pow_nonneg (by norm_num : (0:ℝ) ≤ 1/2) g]
    have htotal (v) : ∑ B ∈ allBills v, cost B ≤ 1 :=
      (union_bound _ _ hz).trans ((sum_le_sum (fun n _ => hbill v n)).trans hg)
    apply (union_bound _ _ hz).trans
    simpa using (sum_le_sum (s:=(univ:Finset V)) (fun v _ => htotal v))

#print axioms bad_budget
end
end Erdos585.Dense.Small
