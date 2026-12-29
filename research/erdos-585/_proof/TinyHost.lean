/- Apache-2.0. A bipartite graph with minimum degree above a fixed
   fraction of its maximum already suffices when q dominates an
   exponential in the desired short-cycle cutoff. -/
import TinySample
import HeavyParams
import PetalGrow
import AltScreened

namespace Erdos585.Dense
open Finset SimpleGraph
namespace Tiny

variable {q K x y h g : ℕ}

lemma load_power (hK : 0 < K) (hh : 0 < h)
    (hq : K^(2*h+1) ≤ q) (hs : q*x < K*y) :
    q^(2*h)*x^(2*h+1) ≤ (y*h)^(2*h+1) := by
  have hq0 : 0 < q := (Nat.pow_pos hK).trans_le hq
  apply Nat.le_of_mul_le_mul_left _ hq0
  calc
    q * (q^(2*h) * x^(2*h+1)) = (q*x)^(2*h+1) := by rw [mul_pow,← mul_assoc,pow_succ' q]
    _ ≤ (K*y)^(2*h+1) := Nat.pow_le_pow_left hs.le _
    _ = _ := mul_pow K y _
    _ ≤ q * (y*h)^(2*h+1) :=
      Nat.mul_le_mul hq (Nat.pow_le_pow_left (Nat.le_mul_of_pos_right _ hh) _)

lemma size_bound (hh : 0 < h) (hs : q*x < K*y)
    (hq : (K * (2*(8*h)^h*1024)^2 * (Heavy.scale h)^8)^(g+1) ≤ q) :
    (2*(8*h)^h*(1024*((Heavy.scale h)^(g+1))^4))^2 * x < y*h := by
  let a := 2*(8*h)^h*1024
  let P := (Heavy.scale h)^(g+1)
  have hP : K * (a * P^4)^2 ≤ q := by
    apply le_trans _ hq
    change _ ≤ (K * a^2 * (Heavy.scale h)^8)^(g+1)
    rw [mul_pow (K * a^2),mul_pow a,← mul_assoc,← pow_mul P]
    unfold P
    rw [← pow_mul,← pow_mul,Nat.mul_comm (g+1)]
    exact Nat.mul_le_mul_right _ (Nat.le_pow (Nat.succ_pos _))
  have he : K * ((a * P^4)^2 * x) < K * y := by
    rw [← mul_assoc]
    exact (Nat.mul_le_mul_right _ hP).trans_lt hs
  rw [← mul_assoc (2*(8*h)^h)]
  exact (Nat.lt_of_mul_lt_mul_left he).trans_le (Nat.le_mul_of_pos_right _ hh)

lemma scale_ok (hh : 256 ≤ h) (g : ℕ) :
    let P := Heavy.scale h ^ (g+1)
    h ≤ P^4 ∧ 0 < P^3 ∧ P^4*h ≤ P*h*P^3 ∧
    (3*(4*(↑(P*h:ℕ):ℝ))^3*h / (↑(P^4:ℕ):ℝ) +
      (g+1:ℝ)*(h:ℝ)^(2*g+2)*(↑(P^3:ℕ):ℝ)/(↑(P^4:ℕ):ℝ) ≤ 1/32) := by
  intro P
  have hs : 32*(192*h^4 + (g+1)*h^(2*g+2)) ≤ P := Heavy.scale_large (by omega) g
  have hp : h ≤ P := by
    have h4 : h ≤ h^4 := Nat.le_pow (by decide : 0 < 4)
    omega
  have hpos : 0 < P := by omega
  exact ⟨hp.trans (Nat.le_pow (by decide)),by positivity,le_of_eq (by ring),Heavy.cost hpos hs⟩

end Tiny

theorem tiny_host {h : ℕ} (hh : 256 ≤ h) : ∃ C : ℕ, 2 ≤ C ∧
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (r : V → Prop)
    (_ : ∀ u v, G.Adj u v → (r u ↔ ¬r v)) (_ : ¬ K44 ⊑ G)
    {q g : ℕ} {T : ℝ} (_ : (Fintype.card V:ℝ) ≤ Real.exp T)
    (_ : ∀ u, q < G.degree u * (16*h^2) ∧ G.degree u ≤ q)
    (_ : C^(g+1) ≤ q), HostCopy G h T g := by
  let K := 2*Tiny.price h
  let B := K * (2*(8*h)^h*1024)^2 * (Heavy.scale h)^8
  let C := max (max 2 (K^(2*h+1))) B
  refine ⟨C,(le_max_left ..).trans (le_max_left ..),?_⟩
  intro V _ _ _ G _ r hb hK q g T hs hd hq
  have hh' : 0 < h := by omega
  have hK' : 0 < K := by unfold K Tiny.price; positivity
  have hk : K^(2*h+1) ≤ q :=
    (le_max_right ..).trans ((le_max_left ..).trans ((Nat.le_pow (Nat.succ_pos _)).trans hq))
  have hprice : Tiny.price h ≤ q :=
    (Nat.le_mul_of_pos_left _ (by decide : 0 < 2)).trans ((Nat.le_pow (Nat.succ_pos _)).trans hk)
  obtain ⟨X,Y,N,dis,hx,hy,hn,hload,hsize⟩ := Tiny.labels G r hb hh hd hprice
  let P := Heavy.scale h ^ (g+1)
  have hl (x) (hxx : x ∈ X) : load Y N x^(2*h) * X.card^(2*h+1) ≤ (Y.card*h)^(2*h+1) :=
    (Nat.mul_le_mul_right _ (Nat.pow_le_pow_left (hload x hxx) _)).trans
      (Tiny.load_power hK' hh' hk hsize)
  have hc : (2*(8*h)^h*(1024*P^4))^2 * X.card < Y.card*h :=
    Tiny.size_bound hh' hsize ((Nat.pow_le_pow_left (le_max_right ..) (g+1)).trans hq)
  obtain ⟨hq',hr,hD,hw⟩ := Tiny.scale_ok hh g
  obtain ⟨U,hU,hu,Z,hZ,hN,hcap,hdense⟩ := Petal.near_regular
    (fun y hy => ⟨(hn y hy).1,(hn y hy).2.1⟩) hx hy hh' (hh'.trans_le hq') hl hc
  have hn' : ∀ y ∈ Z, N y ⊆ U ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x :=
    fun y hy => ⟨hN y hy,(hn y (hZ hy)).2⟩
  obtain ⟨b,bad,hsc,hsum⟩ := heavy_screen (g:=g) hK hn' hcap hr hD (by omega) hq'
  refine near_screen_to_host hsc hs hu (dis.mono hU hZ) hh hq' hn' hcap hdense ?_
  exact hsum.trans ((mul_le_mul_of_nonneg_left hw (Nat.cast_nonneg _)).trans_eq (by ring))

#print axioms tiny_host
end Erdos585.Dense
