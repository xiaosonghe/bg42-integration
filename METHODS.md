# Methods and interpretation

## Data and regions

Let X have one row per retained frame and one column per parcel in [BG42 order](docs/nodes.tsv). The left and right halves are analyzed separately. One call processes one scan. The implementation requires finite, real, dense doubles, at least four frames, and variation in every column. Four frames is a numerical input check. Study-specific minimum duration, censoring, temporal filtering, nuisance regression and registration checks remain with the investigator.

| Within-side indices | System | Subdivision |
|---|---|---|
| 1–4, 5, 6–10 | Striatum | Caudate, ventral striatum, putamen |
| 11, 12 | Globus pallidus | External (GPe), internal (GPi) |
| 13 | SN | Substantia nigra |
| 14 | STN | Subthalamic nucleus |
| 15, 16, 17–19, 20–21 | Thalamus | Anterior, mediodorsal, lateral ventral, posterior groups |

## Constructing a graph

For each hemisphere, MATLAB `corr` provides Pearson coefficients and nominal two-sided p-values for 21 parcels. The [Benjamini–Hochberg procedure](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x) is applied to the 210 unique off-diagonal p-values at 0.05. Find the largest rank k satisfying p(k) ≤ 0.05 k / 210 and retain all ties at or below p(k). Exact zero p-values are included. Surviving weights equal the absolute correlations. The graph is symmetric and has a zero diagonal.

The edge filter defines the graph. Serial dependence of fMRI time series is not modeled in the nominal p-values. The filter does not establish corrected inference on anatomical connections or group contrasts. Taking absolute values discards the sign of a correlation.

## Partitions and integration

For a nonempty weighted adjacency matrix W, define F = W / sum(W) using the sum over **all entries**. With d equal to the row sums of F and resolution 1, the modularity matrix is B = F − d dᵀ. For node-by-community indicator matrix H the objective is trace(Hᵀ B H).

A [Louvain-style search](https://doi.org/10.1088/1742-5468/2008/10/P10008) starts from singleton communities. Each random sweep compares a node's summed off-diagonal links in the modularity matrix to each candidate community. A move requires an increase above 10⁻¹⁰ in that sum. Once no node moves, the algorithm collapses communities using Hᵀ B H. The next level runs only while coarsening improves the objective. The resulting assignment is refined again at the original node resolution until the modularity gain is at most 10⁻⁸. The implementation raises an error if it reaches the safety limits of 500 local sweeps or 100 refinement passes without convergence.

Each hemisphere uses a separate Twister stream with seeds s and s + 1. The caller's random state is restored. Record MATLAB version, repetition count, seeds, preprocessing, parcel order and retained frames. Optimization is stochastic and different solvers or numerical environments can produce different partitions.

For nodes i and j the allegiance entry A(i,j) is the fraction of runs in which they share a community. The integration of two disjoint regions is the arithmetic mean of the entries in their cross-region block of A. No matching of community numbers across runs is needed. For GPe and GPi the block consists of one pallidal row and the target columns.

When a hemisphere has no surviving edges, its assignment is set to singletons. Its allegiance matrix is the identity and between-region scores are zero by convention. Always inspect `out.empty_graph` before interpreting zeros. A large value means frequent co-assignment under this graph construction and search. It cannot determine the direction of signal transmission or a clinical outcome.

## Working with external partitions

```matlab
% Two partitions per hemisphere. The numeric labels may differ by run.
labels = ones(21,2,2);
labels(:,2,1) = (1:21)';
S = bg42_summary(labels);
disp(S.integration(:,strcmp(S.pairs,'GP-Tha')))  % [0.5; 1]
```

The shape is [node, repetition, hemisphere]. Labels must be positive integers. Record the external method and settings yourself. This entry point computes allegiance and integration alone. Graph density, frame count and seeds cannot be recovered from partitions alone.

## Reading a result

- `out.weights` and `out.allegiance` are 21 × 21 × 2. `out.partitions` is 21 × repetitions × 2.
- `out.integration` is 2 × 10. Use `out.pairs` for column labels.
- `out.gpe` and `out.gpi` are each 2 × 9. Use `out.targets` for column labels.
- `out.edge_count`, `out.density`, `out.empty_graph` and `out.seeds` follow the left, right order.
- `out.frames`, `out.repetitions`, `out.seed`, `out.version` and `out.matlab` describe the run.

## Validation scope

The example uses 240 equally spaced samples of orthogonal sinusoids. Shared signals generate disconnected cliques of sizes 12 and 9 on the left and 10 and 11 on the right. This gives 102 and 100 edges, respectively. The pallidal parcels belong to different cliques across sides by construction.

The included tests check these analytic values, seed reproducibility, hemisphere order, input rejection, sign reversal, zero and tied p-values, empty networks, independently supplied partition labels, export ordering and restoration of the random stream. The tests assess the implementation. They supply no evidence of clinical performance.
