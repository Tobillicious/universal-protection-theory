import Init

/-! Pure modus ponens at the decision-composition layer.
The four premises are explicit; physical truth is not asserted. -/
namespace ChooseGPureMP

theorem choose_G_pure_MP
    (P D R L : Prop)
    (hP : P)
    (hPD : P → D)
    (hDR : D → R)
    (hRL : R → L) : L :=
  hRL (hDR (hPD hP))

end ChooseGPureMP

#print axioms ChooseGPureMP.choose_G_pure_MP
