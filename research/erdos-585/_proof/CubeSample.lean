/- Apache-2.0. Finite dyadic vertex sampling by exchanging one block
of bits with a fresh, independent block. -/
import RepairJoint

namespace Erdos585.Common
open Energy Finset
noncomputable section
variable {V : Type*} [DecidableEq V] [Fintype V] {n : ℕ}

private abbrev Word (V : Type*) (n : ℕ) := V × Fin n → Bool

private def block (v : V) (w : Word V n) := fun j => w (v,j)

private lemma swap_block (v : V) (h : (Fin n → Bool) → ℝ) (g : Word V n → ℝ)
    (hg : ∀ w w', (∀ i, i ≠ v → ∀ j, w (i,j)=w' (i,j)) → g w=g w') :
    (∑ w, h (block v w)*g w) =
      ((∑ b, h b)/(Fintype.card (Fin n → Bool):ℝ)) * ∑ w, g w := by
  let s (p : Word V n × (Fin n → Bool)) : Word V n × (Fin n → Bool) :=
    (fun i => if i.1 = v then p.2 i.2 else p.1 i, block v p.1)
  have hi : Function.Involutive s := by
    intro p
    apply Prod.ext
    · funext i
      rcases i with ⟨u,j⟩
      by_cases hv : u = v <;> simp [s,block,hv]
    · funext j
      simp [s,block]
  let e : Equiv.Perm (Word V n × (Fin n → Bool)) := ⟨s,s,hi,hi⟩
  let F := fun p : Word V n × (Fin n → Bool) => h p.2 * g p.1
  have ht (p : Word V n × (Fin n → Bool)) : F (e p) = h (block v p.1) * g p.1 := by
    have hh : g (s p).1 = g p.1 := hg _ _ (fun _ hne _ => by simp [s,hne])
    change h (block v p.1) * g (s p).1 = _
    rw [hh]
  have he := Equiv.sum_comp e F
  simp_rw [ht] at he
  rw [Fintype.sum_prod_type,Fintype.sum_prod_type] at he
  simp only [F,sum_const,card_univ,nsmul_eq_mul,← sum_mul,← mul_sum] at he
  rw [div_mul_eq_mul_div,eq_div_iff (by positivity),mul_comm]
  exact he

theorem cube_cancel (v : V) (f g : ((V × Fin n) → Bool) → ℝ)
    (hf : ∀ w w', (∀ j, w (v,j) = w' (v,j)) → f w = f w')
    (hg : ∀ w w', (∀ i, i ≠ v → ∀ j, w (i,j)=w' (i,j)) → g w=g w') :
    (∑ w, f w*g w) = ((∑ w, f w)/(Fintype.card ((V × Fin n) → Bool):ℝ)) * (∑ w, g w) := by
  let h (b : Fin n → Bool) := f (fun i => b i.2)
  have hh (w : Word V n) : f w = h (block v w) := hf _ _ (fun _ => rfl)
  have hm := swap_block v h (fun _ => 1) (fun _ _ _ => rfl)
  simp only [mul_one,sum_const,card_univ,nsmul_eq_mul] at hm
  simp_rw [hh]
  rw [swap_block v h g hg, hm, mul_div_cancel_right₀ _ (by positivity)]

private lemma dyadic_block {D p : ℝ} (hd : 0 < D) (hp : 1/3 ≤ p ∧ p ≤ 1)
    (hn : D ≤ (2:ℝ)^n) :
    ∃ U : Finset (Fin n → Bool),
      |(∑ b, bit U b)/(Fintype.card (Fin n → Bool):ℝ) - p| ≤ 1/D := by
  let N := Fintype.card (Fin n → Bool)
  have he : D ≤ (N:ℝ) := by simpa [N,Fintype.card_fun] using hn
  have hpos := hd.trans_le he
  let k := ⌊p*(N:ℝ)⌋₊
  have hl : k ≤ #(univ : Finset (Fin n → Bool)) := by
    rw [card_univ]
    exact Nat.floor_le_of_le (mul_le_of_le_one_left hpos.le hp.2)
  obtain ⟨U,_,hU⟩ := exists_subset_card_eq hl
  refine ⟨U,?_⟩
  have hu : ∑ b, bit U b = (k:ℝ) := by simp [bit,hU]
  have hk : (k:ℝ) ≤ p*N := Nat.floor_le (mul_nonneg (by linarith only [hp.1]) hpos.le)
  have hk' : p*(N:ℝ) < k+1 := Nat.lt_floor_add_one _
  rw [hu]
  apply le_trans _ (one_div_le_one_div_of_le hd he)
  change |(k:ℝ)/N - p| ≤ 1/(N:ℝ)
  rw [div_sub' hpos.ne',abs_div,abs_of_pos hpos,div_le_div_iff_of_pos_right hpos,abs_le]
  constructor <;> linarith only [hk,hk']

theorem cube_sample {D : ℝ} (hd : (2:ℝ)^2000 ≤ D) (p : V → ℝ)
    (hp : ∀ i, 1/3 ≤ p i ∧ p i ≤ 1) (n : ℕ) (hn : D ≤ (2:ℝ)^n) :
    ∃ X : ((V × Fin n) → Bool) → Finset V,
      (∀ w w' v, (∀ j, w (v,j) = w' (v,j)) → bit (X w) v = bit (X w') v) ∧
      ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) - p v| ≤ 1/D := by
  have hd' : 0 < D := lt_of_lt_of_le (by positivity) hd
  choose U hU using fun v => dyadic_block hd' (hp v) hn
  let X := fun (w : Word V n) => univ.filter fun v => block v w ∈ U v
  have hx (w : Word V n) (v : V) : bit (X w) v = bit (U v) (block v w) := by
    simp [bit,X]
  refine ⟨X,?_,?_⟩
  · intro w w' v h
    rw [hx,hx,show block v w = block v w' from funext h]
  · intro v
    have h := swap_block v (bit (U v)) (fun _ => 1) (fun _ _ _ => rfl)
    simp only [mul_one,sum_const,card_univ,nsmul_eq_mul] at h
    simp_rw [hx]
    rw [h,mul_div_cancel_right₀ _ (by positivity)]
    exact hU v

#print axioms cube_cancel
#print axioms cube_sample
end
end Erdos585.Common
