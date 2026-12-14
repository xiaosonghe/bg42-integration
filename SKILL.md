---
name: bg42-integration
description: Compute and check within-hemisphere basal ganglia and thalamic integration from ordered 42-column BG42 time series, or summarize externally computed module assignments. Use for a MATLAB synthetic demonstration, input-order review, pathway extraction, or reproducible local reporting.
---

# BG42 integration

Use [README.md](README.md) and [METHODS.md](METHODS.md) in this directory. MATLAB is required. Time-series analysis also uses Statistics and Machine Learning Toolbox.

## Start with the synthetic test

In the directory containing this file, run the following commands in MATLAB.

```matlab
addpath('scripts')
test_bg42
out = bg42_features(bg42_example(), 1000, 42);
results = bg42_table(out);
```

Check that Str-GP and GP-Tha are 1 and 0 on the left, 0 and 1 on the right. The corresponding edge counts are 102 and 100. The test signals encode these answers. If MATLAB is unavailable, explain what remains untested.

## Work with a specified local input

1. Use only an input the researcher has identified. Keep time series, identifiers, clinical tables and outputs local. Do not upload them or print raw signals.
2. Check [docs/nodes.tsv](docs/nodes.tsv) against the extraction dictionary. Column count alone cannot establish the anatomical order. If order is unknown, stop at the synthetic example and identify the missing mapping.
3. For ordered, preprocessed time series, run `out = bg42_features(x, 1000, 42)`. Report any nondefault arguments. Rows are retained frames and columns are parcels. No imputation or column reordering is implicit.
4. For previously computed labels, use `bg42_summary(labels)` with 21 nodes by K repetitions by 2 hemispheres. Document the external solver, its version, settings and randomization separately. Do not invent graph metadata.
5. Check both hemispheres independently. Flag an empty graph explicitly. The default zero in this case is a computational convention. Keep left and right anatomical unless a separate, verified mapping was provided.
6. Return the version, frame count, repetition count, seeds, edge counts and requested pathways when available. Locate columns by name in `out.pairs` and `out.targets`. Offer `bg42_table(out)` for the time-series workflow. Write results only to an agreed destination.
7. For an illustration, call `bg42_plot(out)`. Distinguish the constructed example from empirical results. These outputs do not establish diagnosis, seizure propagation, treatment response or clinical utility.
