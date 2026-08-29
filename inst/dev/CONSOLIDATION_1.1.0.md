# bayesAgriFlow 1.1.0 consolidation

## Baseline

Version 1.1.0 is an additive expansion of the user-validated 1.0.0 source baseline. Existing 1.0.0 API semantics are preserved.

## Added module

Advanced Experimental Designs and Bayesian Response-Surface Workflows.

### Implemented

- central composite designs: circumscribed, face-centered, inscribed;
- Box-Behnken designs;
- A/D/I/G candidate-set optimal designs;
- matrix audit and relative efficiency;
- integrated and maximum prediction variance;
- region sensitivity and cost-efficiency;
- pseudoquadratic response surfaces;
- prior-informed design information and assurance;
- Bayesian RSM fitting, canonical geometry, bounded optima, ridge and steepest paths;
- sequential augmentation and multiresponse desirability;
- optional response-surface bridge.

### Reference-only legacy matrices

Double-square/cube, San Cristóbal, and Plan Puebla coordinates are not invented. They remain reference-only until primary-source coordinates and coding conventions are independently verified.

## Validation status

Static source gates can be run in this environment. R/runtime validation cannot be claimed unless R/Rscript and optional sampling backends are available.
