# BG42 Integration

**How often do two subcortical regions belong to the same network community?** This MATLAB toolbox estimates that probability separately for the left and right hemispheres. The input is a matrix of preprocessed time series from 42 basal ganglia and thalamic parcels.

[中文说明](docs/README.zh-CN.md) · [Methods](METHODS.md) · [Parcel order](docs/nodes.tsv) · [Credits](CREDITS.md) · [Citation](CITATION.cff)

![Two synthetic co-assignment matrices. The pallidum shares the striatal community on the left and the thalamic community on the right.](docs/synthetic.png)

*Constructed example.* Each half contains two groups of correlated signals. The only change of interest is where the globus pallidus (GP) falls relative to the striatum (Str) and thalamus (Tha). These values illustrate the calculation with synthetic signals.

## Run the example

From the repository root, run the following in MATLAB. The time-series workflow requires Statistics and Machine Learning Toolbox. Tested with MATLAB R2021a Update 8. The example generates every signal locally.

```matlab
addpath('scripts')
test_bg42

x = bg42_example();
out = bg42_features(x, 1000, 42);
T = bg42_table(out);
disp(T(ismember(T.pathway, {'Str-GP','GP-Tha'}), :))
bg42_plot(out);
```

| Hemisphere | Str–GP | GP–Tha | Edges retained | Density |
|---|---:|---:|---:|---:|
| Left | 1.00 | 0.00 | 102 / 210 | 0.485714 |
| Right | 0.00 | 1.00 | 100 / 210 | 0.476190 |

## Analyze one scan

Check `bg42_nodes()` against the [parcel dictionary](docs/nodes.tsv) and your extraction labels first. Columns 1–21 are left and 22–42 are right. Each row is one retained frame. Use a numeric file with **no header, index or participant identifier**. Preprocessing, anatomical registration, time-series extraction and quality control are upstream of this toolbox.

```matlab
x = readmatrix('scan.csv');
out = bg42_features(x, 1000, 42);
if any(out.empty_graph)
    warning('Review the affected hemisphere before interpreting its values.')
end
T = bg42_table(out);
disp(T(strcmp(T.pathway,'GP-Tha'), :))
% Optional. Choose an unused output filename.
% writetable(T, 'scan_integration.csv')
```

Each hemisphere has ten integration scores between five systems, plus nine scores for each of the external and internal pallidal segments (GPe, GPi). The result table contains 56 rows with run settings and graph quality indicators. Use the anatomical side labels directly. Linking hemispheres to a clinical focus requires separate information.

| Function | Purpose |
|---|---|
| `bg42_features(x, repetitions, seed)` | Build graphs, estimate communities and summarize integration. Defaults are 1,000 runs and seed 42. |
| `bg42_nodes()` | Inspect the expected anatomical label order. |
| `bg42_summary(labels)` | Summarize existing community assignments, including those from other solvers. |
| `bg42_table(out)` | Convert the time-series result to a long-format MATLAB table. |
| `bg42_plot(out)` | Show both module allegiance matrices on a common probability scale. |
| `test_bg42` | Run deterministic and negative tests without files or network access. |

The optional [agent skill](SKILL.md) documents the same local workflow. MATLAB runs independently of any agent. This repository includes no human recordings, atlas images or external community detection libraries. For research use only.

## Citation and support

**Xiaosong He (何晓松)** · [BG42 Integration, v1.0.0](https://github.com/xiaosonghe/bg42-integration) · 2026

If you use this software, cite the version you ran and the relevant methods. The BG42 framework is described in [He et al., *Brain* 143, 175–190 (2020)](https://doi.org/10.1093/brain/awz361). See [credits and software provenance](CREDITS.md) for the contributions of the community detection and network neuroscience groups.

Development of this software was supported by the **National Natural Science Foundation of China (NSFC), grant 82271491**.

[MIT License](LICENSE) · Copyright © 2026 Xiaosong He
