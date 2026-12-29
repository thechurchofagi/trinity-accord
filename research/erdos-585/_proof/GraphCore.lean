/- Apache-2.0. The induced expanding core for a genuine regular simple graph.
   Edge orientation is immaterial. Endpoint choices recover the original edge. -/
import Poincare
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
open Finset SimpleGraph
namespace Erdos585.Energy
noncomputable section
variable {V : Type*} [DecidableEq V]

omit [DecidableEq V] in
private lemma ends (e : Sym2 V) : ∃ a b : V, s(a,b) = e := by
  obtain ⟨a,b⟩ := e
  exact ⟨a,b,rfl⟩

def firstEnd (e : Sym2 V) := (ends e).choose
def lastEnd (e : Sym2 V) := (ends e).choose_spec.choose

omit [DecidableEq V] in
lemma ends_eq (e : Sym2 V) : s(firstEnd e,lastEnd e) = e :=
  (ends e).choose_spec.choose_spec

def edgesOn (G : SimpleGraph V) [Fintype ↑G.edgeSet] (A : Finset V) :=
  inside G.edgeFinset firstEnd lastEnd A

variable [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj]

lemma internal_eq (A : Finset V) :
    internal G.edgeFinset firstEnd lastEnd A = ((edgesOn G A).card : ℝ) := by
  unfold edgesOn inside internal
  rw [← sum_boole]
  apply sum_congr rfl
  intro e _
  by_cases h : firstEnd e ∈ A <;> by_cases h' : lastEnd e ∈ A <;> simp [bit,h,h']

lemma edge_volume {e : Sym2 V} (he : e ∈ G.edgeFinset) {A : Finset V}
    (hu : firstEnd e ∈ A) (hv : lastEnd e ∈ A) (f : V → ℝ) :
    (f (firstEnd e))^2 + (f (lastEnd e))^2 =
      ∑ v ∈ A, if v ∈ e then (f v)^2 else 0 := by
  have hne : firstEnd e ≠ lastEnd e := by
    have hh : s(firstEnd e,lastEnd e) ∈ G.edgeSet := by rw [ends_eq]; exact mem_edgeFinset.mp he
    exact ((G.mem_edgeSet).mp hh).ne
  have h : ∀ v : V, (if v ∈ e then (f v)^2 else 0) =
      (if v = firstEnd e then (f v)^2 else 0) + (if v = lastEnd e then (f v)^2 else 0) := by
    intro v
    have hm : v ∈ e ↔ v = firstEnd e ∨ v = lastEnd e := by
      exact (show v ∈ s(firstEnd e,lastEnd e) ↔ _ from Sym2.mem_iff) |>.symm.trans
        (by rw [ends_eq]) |>.symm
    by_cases a : v = firstEnd e <;> by_cases b : v = lastEnd e
    · exact (hne (a.symm.trans b)).elim
    all_goals split_ifs <;> first | ring1 | grind
  simp_rw [h]
  rw [sum_add_distrib,sum_ite_eq',sum_ite_eq',ite_eq_left hu,ite_eq_left hv]

def localDeg (G : SimpleGraph V) [Fintype ↑G.edgeSet] (A : Finset V) (v : V) :=
  #((edgesOn G A).filter (fun e => v ∈ e))

lemma volume_eq (A : Finset V) (f : V → ℝ) :
    vol (edgesOn G A) firstEnd lastEnd f = ∑ v ∈ A, (localDeg G A v : ℝ) * (f v)^2 := by
  unfold vol
  calc
    _ = ∑ e ∈ edgesOn G A, ∑ v ∈ A, if v ∈ e then (f v)^2 else 0 := by
      apply sum_congr rfl
      intro e he
      obtain ⟨h,h₁,h₂⟩ := mem_filter.mp he
      exact edge_volume G h h₁ h₂ f
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl
      intro v _
      rw [← sum_filter,sum_const,nsmul_eq_mul]
      rfl

lemma localDeg_le (A : Finset V) (v : V) : localDeg G A v ≤ G.degree v := by
  rw [← G.card_incidenceFinset_eq_degree,G.incidenceFinset_eq_filter]
  exact card_le_card (filter_subset_filter _ (filter_subset _ _))

lemma graph_cap {d : ℕ} (h : G.IsRegularOfDegree d) (A : Finset V) :
    Cap (edgesOn G A) firstEnd lastEnd A d := by
  intro f
  rw [volume_eq,mass,mul_sum]
  apply sum_le_sum
  intro v _
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  exact_mod_cast (localDeg_le G A v).trans_eq (h.degree_eq v)

lemma erase_degree (A : Finset V) (v : V) :
    (localDeg G A v : ℝ) = ((edgesOn G A).card : ℝ) - (edgesOn G (A \ {v})).card := by
  have hid : ((edgesOn G A).filter (fun e => ¬ v ∈ e)) = edgesOn G (A \ {v}) := by
    ext e
    have hm : v ∈ e ↔ v = firstEnd e ∨ v = lastEnd e := by
      have hh := @Sym2.mem_iff V v (firstEnd e) (lastEnd e)
      rwa [ends_eq] at hh
    simp only [edgesOn,inside,mem_filter,mem_sdiff,mem_singleton,hm]
    grind
  have h := card_filter_add_card_filter_not (s := edgesOn G A) (fun e => v ∈ e)
  rw [hid] at h
  exact eq_sub_of_add_eq (by unfold localDeg; exact_mod_cast h)

theorem regular_core {d k : ℕ} (hd : 0 < d) (hne : Nonempty V)
    (hn : Fintype.card V ≤ 2^k) (h : G.IsRegularOfDegree d) :
    ∃ A : Finset V, A.Nonempty ∧ (∀ v ∈ A, (d : ℝ)/3 ≤ localDeg G A v) ∧
      Expands (edgesOn G A) firstEnd lastEnd A ((d:ℝ)/(6*((k:ℝ)+1))) ∧
      Poincare (edgesOn G A) firstEnd lastEnd (72*((k:ℝ)+1)^2) := by
  have hdens : (d:ℝ) / 2 * #(univ : Finset V) ≤ internal G.edgeFinset firstEnd lastEnd univ := by
    have hh := G.sum_degrees_eq_twice_card_edges
    simp only [h.degree_eq,sum_const,smul_eq_mul] at hh
    have hh' : (#(univ : Finset V):ℝ) * d = 2 * (G.edgeFinset.card:ℝ) := by exact_mod_cast hh
    simp only [internal,bit,mem_univ,ite_true,sum_const,nsmul_eq_mul,mul_one]
    linarith only [hh']
  obtain ⟨A,_,hnA,_,hdel,he,hp⟩ := expanding_core G.edgeFinset firstEnd lastEnd
    (show 0 < (d:ℝ) by exact_mod_cast hd) univ_nonempty (by simpa using hn)
    hdens (fun B _ => graph_cap G h B)
  refine ⟨A,hnA,?_,he,hp⟩
  intro v hv
  have hlow := hdel {v} (singleton_subset_iff.mpr hv)
  rw [erase_degree]
  simpa only [card_singleton,Nat.cast_one,mul_one,internal_eq] using hlow

#print axioms volume_eq
#print axioms regular_core
end
end Erdos585.Energy
