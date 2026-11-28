import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Tactic.Ring
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Data.Fintype.BigOperators
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Topology.Separation.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace QuarticWitness

abbrev Point := ℝ × (Fin 9 → ℝ)

def rad (t : ℝ) (i : Fin 9) : ℝ :=
  if i = 0 then t * (8 - t) else (t - i.val + 1) * (t - i.val)

def P (p : Point) : ℝ := ∑ i : Fin 9, ((p.2 i)^2 - rad p.1 i)^2

abbrev Zero := {p : Point // P p = 0}

theorem zero_iff (p : Point) : P p = 0 ↔ ∀ i, (p.2 i)^2 = rad p.1 i := by
  unfold P
  rw [Fintype.sum_eq_zero_iff_of_nonneg (fun i => sq_nonneg _)]
  constructor
  · intro h i
    have hs := congrFun h i
    change ((p.2 i)^2 - rad p.1 i)^2 = 0 at hs
    exact sub_eq_zero.mp (by simpa using hs)
  · intro h
    funext i
    simp [h i]

/-- A real point with all radicands nonnegative lies on an integral slice. -/
theorem only_slices (t : ℝ) (h : ∀ i, 0 ≤ rad t i) :
    ∃ j : Fin 9, t = j.val := by
  have b := h 0
  norm_num [rad] at b
  have hl : 0 ≤ t := by nlinarith [sq_nonneg t]
  have hr : t ≤ 8 := by nlinarith [sq_nonneg (t-8)]
  have gap (i : Fin 9) (hi : i ≠ 0) : t ≤ i.val - 1 ∨ (i.val : ℝ) ≤ t := by
    have hg := h i
    simp [rad,hi] at hg
    by_contra! hn
    exact (not_lt_of_ge hg) (mul_neg_of_pos_of_neg (by linarith) (by linarith))
  have g1 := gap 1 (by decide)
  norm_num at g1
  rcases g1 with low1 | hi1
  · exact ⟨0, by norm_num; linarith⟩
  have g2 := gap 2 (by decide)
  norm_num at g2
  rcases g2 with low2 | hi2
  · exact ⟨1, by norm_num; linarith⟩
  have g3 := gap 3 (by decide)
  norm_num at g3
  rcases g3 with low3 | hi3
  · exact ⟨2, by norm_num; linarith⟩
  have g4 := gap 4 (by decide)
  norm_num at g4
  rcases g4 with low4 | hi4
  · exact ⟨3, by norm_num; linarith⟩
  have g5 := gap 5 (by decide)
  norm_num at g5
  rcases g5 with low5 | hi5
  · exact ⟨4, by norm_num; linarith⟩
  have g6 := gap 6 (by decide)
  norm_num at g6
  rcases g6 with low6 | hi6
  · exact ⟨5, by norm_num; linarith⟩
  have g7 := gap 7 (by decide)
  norm_num at g7
  rcases g7 with low7 | hi7
  · exact ⟨6, by norm_num; linarith⟩
  have g8 := gap 8 (by decide)
  norm_num at g8
  rcases g8 with low8 | hi8
  · exact ⟨7, by norm_num; linarith⟩
  exact ⟨8, by norm_num; linarith⟩

/-- Integer radicands on a slice allow exact checks of the zero coordinates. -/
def irad (j i : Fin 9) : ℤ :=
  if i = 0 then j.val * (8 - (j.val : ℤ))
  else ((j.val : ℤ) - i.val + 1) * ((j.val : ℤ) - i.val)

theorem cast_rad (j i : Fin 9) : (irad j i : ℝ) = rad j.val i := by
  by_cases h : i = 0 <;> simp [rad, irad, h]

theorem rad_nonneg (j i : Fin 9) : 0 ≤ irad j i := by
  revert i j
  decide +kernel

abbrev Active (j : Fin 9) := {i : Fin 9 // 0 < irad j i}
abbrev Codes := Σ j : Fin 9, Active j → Bool

theorem seven_active (j : Fin 9) : Fintype.card (Active j) = 7 := by
  revert j
  decide +kernel

noncomputable def coord (j : Fin 9) (s : Active j → Bool) (i : Fin 9) : ℝ :=
  if h : 0 < irad j i then
    if s ⟨i,h⟩ then Real.sqrt (rad j.val i) else -Real.sqrt (rad j.val i)
  else 0

theorem coord_sq (j : Fin 9) (s : Active j → Bool) (i : Fin 9) :
    (coord j s i)^2 = rad j.val i := by
  have hn : 0 ≤ rad j.val i := by
    rw [← cast_rad]
    exact_mod_cast rad_nonneg j i
  by_cases hi : 0 < irad j i
  · simp only [coord, dif_pos hi]
    split <;> simpa using Real.sq_sqrt hn
  · have hz : irad j i = 0 := le_antisymm (le_of_not_gt hi) (rad_nonneg j i)
    simp [coord,← cast_rad,hz]

noncomputable def decode (c : Codes) : Zero :=
  ⟨(c.1.val, coord c.1 c.2), (zero_iff _).mpr (coord_sq c.1 c.2)⟩

theorem decode_injective : Function.Injective decode := by
  rintro ⟨j,f⟩ ⟨k,g⟩ he
  have ht := congrArg (fun z : Zero => z.val.1) he
  change (j.val : ℝ) = k.val at ht
  have hj : j = k := Fin.ext (by exact_mod_cast ht)
  subst k
  have hf : f = g := by
    funext i
    have hx := congrArg (fun z : Zero => z.val.2 i.val) he
    have hpos : 0 < rad j.val i.val := by
      rw [← cast_rad]
      exact_mod_cast i.property
    have hs := Real.sqrt_pos_of_pos hpos
    change coord j f i.val = coord j g i.val at hx
    simp only [coord, dif_pos i.property] at hx
    cases ef : f i <;> cases eg : g i <;> simp [ef,eg] at hx ⊢ <;> linarith only [hx,hs]
  cases hf
  rfl

theorem decode_surjective : Function.Surjective decode := by
  rintro ⟨⟨t,x⟩,hp⟩
  have hx : ∀ i, (x i)^2 = rad t i := (zero_iff _).mp hp
  obtain ⟨j,rfl⟩ := only_slices t (fun i => hx i ▸ sq_nonneg (x i))
  classical
  let s : Active j → Bool := fun i => decide (0 ≤ x i.val)
  refine ⟨⟨j,s⟩, Subtype.ext (Prod.ext rfl (funext fun i => ?_))⟩
  change coord j s i = x i
  by_cases h : 0 < irad j i
  · have hs : Real.sqrt (rad j.val i) = |x i| := by
      rw [← hx, Real.sqrt_sq_eq_abs]
    by_cases hsign : 0 ≤ x i
    · simp [coord,h,s,hsign,hs,abs_of_nonneg hsign]
    · simp [coord,h,s,hsign,hs,abs_of_neg (lt_of_not_ge hsign)]
  · have hz : irad j i = 0 := le_antisymm (le_of_not_gt h) (rad_nonneg j i)
    have hr : rad j.val i = 0 := by rw [← cast_rad,hz]; norm_num
    have hx0 := hx i
    simp [coord,h]
    nlinarith

noncomputable def codeEquiv : Codes ≃ Zero :=
  Equiv.ofBijective decode ⟨decode_injective, decode_surjective⟩

theorem count_zeros : Nat.card Zero = 1152 := by
  rw [← Nat.card_congr codeEquiv, Nat.card_eq_fintype_card, Fintype.card_sigma]
  simp [seven_active]

theorem finite_zero_set : {p : Point | P p = 0}.Finite := by
  change Finite Zero
  exact Finite.of_equiv Codes codeEquiv

theorem isolated_zeros : IsDiscrete {p : Point | P p = 0} :=
  finite_zero_set.isDiscrete

theorem exceeds_product_bound : 2^10 < Nat.card Zero := by
  rw [count_zeros]
  decide

#print axioms count_zeros
#print axioms isolated_zeros
#print axioms exceeds_product_bound

open MvPolynomial

abbrev Poly := MvPolynomial (Fin 10) ℝ

noncomputable def affineT (a b : ℝ) : Poly := C a * X 0 + C b

theorem affine_degree (a b : ℝ) : (affineT a b).totalDegree ≤ 1 := by
  apply (totalDegree_add _ _).trans
  apply max_le
  · apply (totalDegree_mul _ _).trans
    simp
  · simp

/-- The first variable is t. The other nine variables are the coordinates xᵢ. -/
noncomputable def quadratic (i : Fin 9) : Poly :=
  X i.succ^2 +
    if i = 0 then affineT 1 0 * affineT 1 (-8)
    else affineT (-1) (i.val - 1) * affineT 1 (-(i.val : ℝ))

theorem quadratic_degree (i : Fin 9) : (quadratic i).totalDegree ≤ 2 := by
  apply (totalDegree_add _ _).trans
  apply max_le
  · simp
  · split <;> exact (totalDegree_mul _ _).trans (Nat.add_le_add (affine_degree _ _) (affine_degree _ _))

noncomputable def polynomial : Poly := ∑ i : Fin 9, quadratic i ^ 2

theorem polynomial_degree : polynomial.totalDegree ≤ 4 := by
  apply totalDegree_finsetSum_le
  intro i _
  exact (totalDegree_pow _ _).trans (by have := quadratic_degree i; omega)

def coords (p : Point) : Fin 10 → ℝ := Fin.cons p.1 p.2

theorem eval_quadratic (p : Point) (i : Fin 9) :
    eval (coords p) (quadratic i) = (p.2 i)^2 - rad p.1 i := by
  by_cases h : i = 0 <;> simp [quadratic, h, affineT, rad, coords] <;> ring

theorem eval_polynomial (p : Point) : eval (coords p) polynomial = P p := by
  simp [polynomial, P, eval_quadratic]

theorem polynomial_witness :
    (∀ i, (quadratic i).totalDegree ≤ 2) ∧ polynomial.totalDegree ≤ 4 ∧
    Nat.card {p : Point // eval (coords p) polynomial = 0} = 1152 ∧
    IsDiscrete {p : Point | eval (coords p) polynomial = 0} := by
  simpa only [eval_polynomial] using
    (show (∀ i, (quadratic i).totalDegree ≤ 2) ∧ polynomial.totalDegree ≤ 4 ∧
          Nat.card Zero = 1152 ∧ IsDiscrete {p : Point | P p = 0} from
      ⟨quadratic_degree, polynomial_degree, count_zeros, isolated_zeros⟩)

#print axioms polynomial_witness
end QuarticWitness
