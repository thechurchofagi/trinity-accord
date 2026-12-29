/- Apache-2.0. At least one piece of every offending word has length at least t. -/
import MoveWindow
import WordCuts
import RevPairBound
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

variable {t : ℕ} {S : Finset I} {x : I}
def goodWords (x : I) (S : Finset I) (t : ℕ) :=
  (bag I (band t)).filter (fun l => l.Nodup ∧ ∀ v ∈ l, v ∉ insert x S)

theorem good_rev (ht : 1 ≤ t) (x : I) (S : Finset I) : Reversible x S (goodWords x S t) := by
  constructor
  · intro l hl
    obtain ⟨h,hd,ha⟩ := mem_filter.mp hl
    exact mem_filter.mpr ⟨by simpa using h,List.nodup_reverse.mpr hd,fun i hi => ha i (List.mem_reverse.mp hi)⟩
  · intro l hl
    obtain ⟨_,hd,ha⟩ := mem_filter.mp hl
    exact List.nodup_cons.mpr ⟨fun h => ha _ h (mem_insert_self ..),hd⟩
  · intro l hl he
    have ht' := (mem_Ico.mp ((bag_mem l _).mp (mem_filter.mp hl).1)).1
    rw [he,List.length_nil] at ht'
    omega
  · intro l hl i hi h
    exact (mem_filter.mp hl).2.2 i hi (mem_insert_of_mem h)

theorem word_cover (x : I) (S : Finset I) (t : ℕ) :
    bag I (band t) ⊆ ((((goodWords x S t ∪ hit (insert x S) (far t) (wide t)) ∪
      hit (insert x S) (wide t) (far t)) ∪ repeatAt I (far t) (wide t) (wide t)) ∪
      repeatAt I (wide t) (far t) (wide t)) ∪ repeatAt I (wide t) (wide t) (far t) := by
  intro l hl
  have hr := mem_Ico.mp ((bag_mem l _).mp hl)
  simp only [mem_union]
  by_cases hn : l.Nodup
  · left; left; left
    by_cases ha : ∀ v ∈ l, v ∉ insert x S
    · exact .inl (.inl (mem_filter.mpr ⟨hl,hn,ha⟩))
    push Not at ha
    obtain ⟨v,hv,hvs⟩ := ha
    obtain ⟨a,b,rfl⟩ := List.append_of_mem hv
    simp only [List.length_append,List.length_cons] at hr
    by_cases h : t ≤ a.length
    · left; right
      exact mem_biUnion.mpr ⟨v,hvs,mem_glue
        (by simp only [bag_mem,far,mem_Ico]; omega) (by simp only [bag_mem,wide,mem_range]; omega)⟩
    · right
      exact mem_biUnion.mpr ⟨v,hvs,mem_glue
        (by simp only [bag_mem,wide,mem_range]; omega) (by simp only [bag_mem,far,mem_Ico]; omega)⟩
  obtain ⟨v,a,b,c,rfl⟩ := twice_word hn
  simp only [List.length_append,List.length_cons] at hr
  have ha : a ∈ bag I (wide t) := by simp only [bag_mem,wide,mem_range]; omega
  have hb : b ∈ bag I (wide t) := by simp only [bag_mem,wide,mem_range]; omega
  have hc : c ∈ bag I (wide t) := by simp only [bag_mem,wide,mem_range]; omega
  by_cases h : t ≤ a.length
  · left; left; right
    have hf : a ∈ bag I (far t) := by simp only [bag_mem,far,mem_Ico]; omega
    exact mem_biUnion.mpr ⟨v,mem_univ _,mem_glue hf (mem_glue hb hc)⟩
  by_cases h' : t ≤ b.length
  · left; right
    have hf : b ∈ bag I (far t) := by simp only [bag_mem,far,mem_Ico]; omega
    exact mem_biUnion.mpr ⟨v,mem_univ _,mem_glue ha (mem_glue hf hc)⟩
  · right
    have hf : c ∈ bag I (far t) := by simp only [bag_mem,far,mem_Ico]; omega
    exact mem_biUnion.mpr ⟨v,mem_univ _,mem_glue ha (mem_glue hb hf)⟩

#print axioms good_rev
#print axioms word_cover
end
end Erdos585.Switching
