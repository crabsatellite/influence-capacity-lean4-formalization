#!/usr/bin/env python3
"""Fail-closed verification for the paper's Lean theorem map."""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent
CURRENT = ROOT / "InfluenceCapacity" / "CurrentPaper"

EXPECTED_STATUS = (
    "current-paper theorem map: entries=18 closed=18 unfinished=0 scopeOnly=3"
)
EXPECTED_CONTRACTS = {
    "protocolDefinitionContract",
    "continuityAssumptionContract",
    "strictMonotonicityAssumptionContract",
    "coordinateScalingAssumptionContract",
    "cobbDouglasCharacterizationContract",
    "dimensionNeutralRepresentationContract",
    "relaxationDiagnosticsContract",
    "boundaryAnnihilationContract",
    "boundaryDivergenceContract",
    "finiteShareElasticityContract",
    "tullockMechanismFactorizationContract",
    "finiteShareElasticityLimitContract",
    "dependenceElasticityContract",
    "smallShareApproximationContract",
    "aggregatePathContract",
    "aggregateThresholdTimeContract",
    "coupledDynamicsDefinitionContract",
    "hittingTimeFormulaContract",
    "diagonalCrossingUniquenessContract",
    "diagonalCrossingOrderContract",
    "diagonalHittingTimesContract",
    "hittingTimeSensitivityContract",
    "smallCouplingOrderPreservationContract",
    "dynamicRegimeDefinitionContract",
    "lockedDynamicRegimeDefinitionContract",
}

EXPECTED_DERIVATIONS = {
    "dimensionScalingFactor_pos",
    "dimensionScalingFactor_strict",
    "dimensionScalingFactor_mul",
    "strictMono_additive_linear",
    "strictMono_multiplicative_power",
    "dimension_factorization",
    "dimensionNeutralRepresentation_unique",
    "zeroExponent_scalingWitness",
    "negativeExponent_scalingWitness",
    "additiveAggregator_not_coordinateScaling",
    "paretoOrder_not_scalarRepresentable",
    "exists_nonregular_multiplicative",
    "requiredProduction_cobbDouglas_level",
    "requiredProduction_tendsto_atTop",
    "threeContestProduct_factorization",
    "Contracts.tullockMechanismFactorizationContract",
    "logTullockShare_hasDerivAt",
    "finiteShareElasticity_tendsto_nominal",
    "uniformSmallShareLogError",
    "dependentLogProduct_hasDerivAt",
    "Contracts.dependenceElasticityContract",
    "cobbDouglas_diagonal",
    "aggregatePath_at_threshold",
    "axisPath_at_hittingTime",
    "axisPath_crossesExactlyOnce",
    "diagonalCrossingOrder_iff",
    "hittingTime_hasDerivAt_initial",
    "hittingTime_hasDerivAt_threshold",
    "hittingTime_hasDerivAt_decay",
    "matrixTrajectory_zero",
    "Contracts.coupledDynamicsDefinitionContract",
    "thresholdResidual_hasStrictDerivAt_time",
    "continuous_thresholdResidual",
    "continuous_trajectoryTimeDerivative",
    "trajectoryTimeDerivative_at_diagonalCrossing",
    "matrixTrajectory_localCrossing_stable",
    "matrixTrajectory_threeAxis_order_stable",
    "Contracts.dynamicRegimeDefinitionContract",
}


def run(command: list[str], *, input_text: str | None = None) -> str:
    completed = subprocess.run(
        command,
        cwd=ROOT,
        input=input_text,
        text=True,
        encoding="utf-8",
        errors="replace",
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        check=False,
    )
    if completed.returncode:
        print(completed.stdout)
        raise SystemExit(completed.returncode)
    return completed.stdout


def strip_comments_and_strings(source: str) -> str:
    out: list[str] = []
    index = 0
    block_depth = 0
    in_string = False
    escaped = False
    while index < len(source):
        pair = source[index : index + 2]
        char = source[index]
        if block_depth:
            if pair == "/-":
                block_depth += 1
                index += 2
            elif pair == "-/":
                block_depth -= 1
                index += 2
            else:
                out.append("\n" if char == "\n" else " ")
                index += 1
        elif in_string:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == '"':
                in_string = False
            out.append("\n" if char == "\n" else " ")
            index += 1
        elif pair == "/-":
            block_depth = 1
            out.extend("  ")
            index += 2
        elif pair == "--":
            while index < len(source) and source[index] != "\n":
                out.append(" ")
                index += 1
        elif char == '"':
            in_string = True
            out.append(" ")
            index += 1
        else:
            out.append(char)
            index += 1
    if block_depth or in_string:
        raise SystemExit("current-paper Lean source contains an unterminated comment or string")
    return "".join(out)


def check_source_policy() -> None:
    files = sorted(CURRENT.glob("*.lean"))
    required_files = {
        "Definitions.lean",
        "AnalyticCore.lean",
        "Representation.lean",
        "Dynamics.lean",
        "Diagnostics.lean",
        "Perturbation.lean",
        "Contracts.lean",
        "Ledger.lean",
        "Status.lean",
        "TheoremMap.lean",
        "AxiomAudit.lean",
        "PublicationRoot.lean",
        "FirstCrossing.lean",
        "SemanticMutationAudit.lean",
    }
    if {path.name for path in files} != required_files:
        raise SystemExit("current-paper formal source roster drifted")
    forbidden = re.compile(r"\b(?:sorry|admit|axiom|opaque|unsafe|native_decide)\b")
    hits: list[str] = []
    for path in files:
        clean = strip_comments_and_strings(path.read_text(encoding="utf-8"))
        for line_number, line in enumerate(clean.splitlines(), 1):
            if forbidden.search(line):
                hits.append(f"{path.name}:{line_number}:{line.strip()}")
    if hits:
        raise SystemExit("current-paper proof escape or project axiom found:\n" + "\n".join(hits))


def check_theorem_map() -> None:
    contracts_source = (CURRENT / "Contracts.lean").read_text(encoding="utf-8")
    observed_contracts = set(
        re.findall(r"^theorem\s+([A-Za-z0-9_]+Contract)\b", contracts_source, re.MULTILINE)
    )
    if observed_contracts != EXPECTED_CONTRACTS:
        raise SystemExit(
            "current theorem-contract roster drifted: "
            f"expected={sorted(EXPECTED_CONTRACTS)} observed={sorted(observed_contracts)}"
        )
    theorem_map_source = (CURRENT / "TheoremMap.lean").read_text(encoding="utf-8")
    checked = set(
        re.findall(r"^#check\s+(?:InfluenceCapacity\.CurrentPaper\.)?([A-Za-z0-9_.]+)\s*$", theorem_map_source, re.MULTILINE)
    )
    missing = EXPECTED_DERIVATIONS - checked
    if missing or len(EXPECTED_DERIVATIONS) != 38:
        raise SystemExit(
            f"current derivation-map roster drifted: missing={sorted(missing)}"
        )


import hashlib
import json
def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def source_identity():
    files = [ROOT/'lean-toolchain',ROOT/'lake-manifest.json',ROOT/'lakefile.lean',ROOT/'InfluenceCapacity.lean',*sorted(CURRENT.glob('*.lean'))]
    return {p.relative_to(ROOT).as_posix():digest(p) for p in files}

def check_kernel(*, cache_only: bool) -> None:
    cache_root = ROOT / ".lake" / "build" / "lib" / "InfluenceCapacity" / "CurrentPaper"
    receipt = ROOT / ".lake" / "build" / "current-sources.json"
    files = sorted(CURRENT.glob("*.lean"))
    if not cache_only:
        print(run(["lake","build","InfluenceCapacity"]),end="")
    missing = [p.stem for p in files if not (cache_root / (p.stem + ".olean")).is_file()]
    if missing:
        raise SystemExit(f"Missing modules {missing}")
    state = {"source":source_identity(),"compiled":{p.stem:digest(cache_root/(p.stem+".olean")) for p in files}}
    if cache_only and (not receipt.is_file() or json.loads(receipt.read_bytes())!=state):
        raise SystemExit("This cache does not match a checked local build. Run --check.")
    strict = ["lake","env","lean","--trust=0","-DwarningAsError=true"]
    for module in ["PublicationRoot","TheoremMap","FirstCrossing","SemanticMutationAudit"]:
        run(strict + [f"InfluenceCapacity/CurrentPaper/{module}.lean"])
    status = run(strict + ["InfluenceCapacity/CurrentPaper/Status.lean"])
    if EXPECTED_STATUS not in status:
        raise SystemExit("Theorem-map inventory drifted")
    audit_path=CURRENT/'AxiomAudit.lean'
    audit=run(strict+[str(audit_path.relative_to(ROOT))])
    checks=re.findall(r"^#print axioms (\S+)",audit_path.read_text(encoding="utf8"),re.M)
    if len(set(checks))!=31 or len(checks)!=31:
        raise SystemExit("Unexpected audit inventory")
    for key in checks:
        name='InfluenceCapacity.CurrentPaper.'+key
        hit=re.search("'"+re.escape(name)+r"' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)",audit)
        if not hit or not set((hit[1]or'').replace(',',' ').split()) <= {'propext','Classical.choice','Quot.sound'}:
            raise SystemExit("Unexpected dependency for "+name)
    print(audit)
    if not cache_only:
        receipt.write_text(json.dumps(state,indent=2)+"\n",encoding="utf8")
    print("checked_modules=14 checked_declarations=31")

def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean-stdin", action="store_true")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--cache-only", action="store_true")
    args = parser.parse_args()
    if args.lean_stdin == args.check:
        raise SystemExit("choose exactly one of --lean-stdin or --check")
    if args.cache_only and not args.check:
        raise SystemExit("--cache-only requires --check")
    if args.lean_stdin:
        source = sys.stdin.read()
        completed = subprocess.run(
            ["lake", "env", "lean", "--stdin", "--trust=0", "-DwarningAsError=true"],
            cwd=ROOT,
            input=source,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        return completed.returncode
    check_source_policy()
    check_theorem_map()
    check_kernel(cache_only=args.cache_only)
    print("selected_contracts_and_extensions=passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
