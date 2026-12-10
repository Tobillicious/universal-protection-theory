import PhysicalBridges.BCRDComplexWGenericAction

/-!
# Source-local operational obstruction, not a cross-fixture control model

M3d's actual W, controlled LM, MR, and local phase interventions all
preserve the one-dimensional L0 cut and its complement. Port probes
and any of their finite pullbacks therefore miss cross-cut coherence.
This is an upper bound even granting independently schedulable stages,
which are not all established as independently accessible operations.
-/
namespace PhysicalBridges.KoruM3dOperationalBoundary

open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.BCRDComplexM3dStage
open PhysicalBridges.BCRDComplexWGenericAction

set_option maxRecDepth 4096
set_option maxHeartbeats 1500000

def side (i : Index) : Bool := i.val == 0

def Block (A : StageMatrix) : Prop :=
  ∀ i j : Index, side i ≠ side j → A i j = cz

theorem bit_split (a b c : Bool) : a ≠ b → (a ≠ c ∨ c ≠ b) := by
  cases a <;> cases b <;> cases c <;> decide

theorem block_product (A B : StageMatrix) (ha : Block A) (hb : Block B) :
    Block (matrixProduct A B) := by
  intro i j hij
  have hz : ∀ k : Index, cmul (A i k) (B k j) = cz := by
    intro k
    rcases bit_split (side i) (side j) (side k) hij with hk | hk
    · rw [ha i k hk, zero_mul_complex]
    · rw [hb k j hk, complex_mul_zero]
  simp only [matrixProduct, hz, zero_add_complex]

theorem block_adjoint (A : StageMatrix) (ha : Block A) : Block (adjoint A) := by
  intro i j hij
  have hji : side j ≠ side i := fun e => hij e.symm
  change cconj (A j i) = cz
  rw [ha j i hji] <;> decide +kernel

theorem source_W_block : Block sourceW := by unfold Block; decide +kernel
theorem source_LM_block : Block sourceCLM := by unfold Block; decide +kernel
theorem source_MR_block : Block sourceUMR6 := by unfold Block; decide +kernel

/-- The pinned M3d fixture also uses phase i on a selected matter port,
with identity on the complementary ports. -/
def imaginaryOne : Cx := ⟨sz,so⟩
def localPhase (port : Fin 3) : StageMatrix :=
  fun i j => if i = j then
    if i.val / 2 = port.val then imaginaryOne else co
    else cz

def portProbe (port : Fin 3) : StageMatrix :=
  fun i j => if i = j ∧ i.val / 2 = port.val then co else cz

theorem local_phase_block (port : Fin 3) : Block (localPhase port) := by
  intro i j hij
  have h : i ≠ j := fun e => hij (congrArg side e)
  simp [localPhase,h]

theorem port_probe_block (port : Fin 3) : Block (portProbe port) := by
  intro i j hij
  have h : i ≠ j := fun e => hij (congrArg side e)
  simp [portProbe,h]

inductive Gate where
  | stage : SourceStage → Gate
  | phase : Fin 3 → Gate

def gateMatrix : Gate → StageMatrix
  | .stage s => operatorFor s
  | .phase p => localPhase p

theorem gate_block (g : Gate) : Block (gateMatrix g) := by
  cases g with
  | stage s =>
    cases s with
    | endogenousW => exact source_W_block
    | enabledLM => exact source_LM_block
    | middleRight => exact source_MR_block
  | phase p => exact local_phase_block p

def pull (g : Gate) (O : StageMatrix) : StageMatrix :=
  matrixProduct (adjoint (gateMatrix g)) (matrixProduct O (gateMatrix g))

def pullHistory : List Gate → StageMatrix → StageMatrix
  | [], O => O
  | g :: gs, O => pull g (pullHistory gs O)

/-- Every finite word of source stages and local phase interventions
leaves the same cross-cut coefficients unreadable. -/
theorem all_pullbacks_block (gs : List Gate) (O : StageMatrix) (hO : Block O) :
    Block (pullHistory gs O) := by
  induction gs with
  | nil => exact hO
  | cons g gs ih =>
    exact block_product _ _ (block_adjoint _ (gate_block g))
      (block_product _ _ ih (gate_block g))

def plusState : State := fun i => if i = 0 ∨ i = 2 then alpha else cz
def minusState : State := fun i => if i = 0 then alpha else if i = 2 then cneg alpha else cz

theorem pair_normalized : norm2 plusState = so ∧ norm2 minusState = so := by decide +kernel

theorem pair_distinct : density plusState ≠ density minusState := by
  intro h
  have he := congrArg (fun A : StageMatrix => A 0 2) h
  exact (by decide +kernel : density plusState 0 2 ≠ density minusState 0 2) he

def half : Cx := ⟨⟨1/2,0⟩,sz⟩
def minusHalf : Cx := ⟨⟨-1/2,0⟩,sz⟩

theorem plus_entries : ∀ i j : Index, density plusState i j =
    (if (i = 0 ∨ i = 2) ∧ (j = 0 ∨ j = 2) then half else cz) := by decide +kernel

theorem minus_entries : ∀ i j : Index, density minusState i j =
    (if (i = 0 ∧ j = 0) ∨ (i = 2 ∧ j = 2) then half
     else if (i = 0 ∧ j = 2) ∨ (i = 2 ∧ j = 0) then minusHalf else cz) := by decide +kernel

def traceCx (A : StageMatrix) : Cx :=
  cadd (A 0 0) (cadd (A 1 1) (cadd (A 2 2) (cadd (A 3 3) (cadd (A 4 4) (A 5 5)))))

def expect (O rho : StageMatrix) : Cx := traceCx (matrixProduct O rho)

theorem block_blind_pair (O : StageMatrix) (hO : Block O) :
    expect O (density plusState) = expect O (density minusState) := by
  have h02 := hO 0 2 (by decide)
  have h20 := hO 2 0 (by decide)
  simp (config := {decide := true})
    [expect,traceCx,matrixProduct,plus_entries,minus_entries,h02,h20]

theorem all_port_histories_blind_pair (gs : List Gate) (p : Fin 3) :
    expect (pullHistory gs (portProbe p)) (density plusState) =
    expect (pullHistory gs (portProbe p)) (density minusState) :=
  block_blind_pair _ (all_pullbacks_block gs _ (port_probe_block p))

/-- Exact non-identifiability for an overgenerous source-stage
schedule, hence also for any restriction thereof. -/
theorem operational_collision :
    density plusState ≠ density minusState ∧
    ∀ gs : List Gate, ∀ p : Fin 3,
      expect (pullHistory gs (portProbe p)) (density plusState) =
      expect (pullHistory gs (portProbe p)) (density minusState) :=
  ⟨pair_distinct, all_port_histories_blind_pair⟩

/-! ## Conditional cross-fixture repair

H1 is sourced from M6/M7, not from the M3d permitted control inventory.
The candidate pulse is its two disjoint weighted partial swaps at pi/4:
weight one gives angle pi/4, weight two gives pi/2. The following
certifies the exact unitary matrix and the readout witness; it does not
prove that the pulse is available in an M3d episode.
-/
def candidatePulse : StageMatrix := fun i j =>
  if i = j then
    if i = 0 ∨ i = 2 then alpha else if i = 1 ∨ i = 3 then cz else co
  else if h1 i j = 1 then beta
  else if h1 i j = 2 then cneg imaginaryOne else cz

theorem candidatePulse_unitary : ∀ i j : Index,
    matrixProduct (adjoint candidatePulse) candidatePulse i j =
    unitMatrix i j := by decide +kernel

def repairedState (v : State) : State :=
  matVec candidatePulse (matVec (localPhase 0) v)

def leftPortProbability (v : State) : Surd :=
  sadd (cabs2 (v 0)) (cabs2 (v 1))

/-- With the additional source-crossing pulse, the formerly blind
pair has maximally different readouts (zero versus one). -/
theorem candidate_repair_distinguishes_pair :
    leftPortProbability (repairedState plusState) = sz ∧
    leftPortProbability (repairedState minusState) = so := by decide +kernel

#print axioms candidatePulse_unitary
#print axioms candidate_repair_distinguishes_pair

#print axioms source_W_block
#print axioms source_LM_block
#print axioms source_MR_block
#print axioms all_pullbacks_block
#print axioms pair_normalized
#print axioms operational_collision

end PhysicalBridges.KoruM3dOperationalBoundary
