# Credits and software provenance

**BG42 Integration v1.0.0** is maintained by [Xiaosong He](https://github.com/xiaosonghe). The public package implements within-hemisphere BG42 graph construction, community co-assignment and anatomical pooling. Its examples and tests use synthetic data. Development of the software was supported by the National Natural Science Foundation of China (grant **82271491**).

## Scientific work

- **Xiaosong He, Ganne Chaitanya, Burcu Asma, Lorenzo Caciagli, Danielle S. Bassett, Joseph I. Tracy and Michael R. Sperling** described the basal ganglia and thalamic framework in [*Brain*, 2020](https://doi.org/10.1093/brain/awz361). The package addresses the within-hemisphere subcortical integration component. It does not implement the complete study.
- **Marcelo G. Mattar, Michael W. Cole, Sharon L. Thompson-Schill and Danielle S. Bassett** developed the module allegiance, recruitment and integration framework described in [*A Functional Cartography of Cognitive Systems*, 2015](https://doi.org/10.1371/journal.pcbi.1004533). See also the [Network Community Toolbox](https://commdetect.weebly.com/).
- **Lucy R. Chai and colleagues** described the application of module allegiance to functional networks in [*Functional Network Dynamics of the Language System*, 2016](https://doi.org/10.1093/cercor/bhw238).
- The graph filter follows [Benjamini and Hochberg, 1995](https://doi.org/10.1111/j.2517-6161.1995.tb02031.x). The optimizer follows the multilevel strategy of [Blondel, Guillaume, Lambiotte and Lefebvre, 2008](https://doi.org/10.1088/1742-5468/2008/10/P10008).

## Historical MATLAB workflow

The following attribution is based on the actual call sites and function headers in the archived analysis. The public release uses its own graph filter, dense indicator-matrix optimizer and block averaging. None of the external MATLAB source files below is distributed here.

| Historical code | Credit and role |
|---|---|
| `community_louvain.m`, `weight_conversion.m` | **Mika Rubinov**, [Brain Connectivity Toolbox](https://sites.google.com/site/bctnet/home), [January 2017 release](https://sites.google.com/site/bctnet/latest-releases/version-2017-15-01-major-update). The archived within-hemisphere workflow called these routines for modularity optimization and matrix preparation. |
| `integration_sub.m`, `recruitment.m` | The headers credit **Marcelo G. Mattar**. The former documents a subsequent adaptation by **Xiaosong He** in 2017 for system-specific integration. Recruitment is outside the scope of this release. |
| `allegiance.m` | The historical function header identifies an in-house implementation by **Xiaosong He** in 2016, following Chai and colleagues. |
| `fdr_bh.m` | **David M. Groppe**, [MATLAB Central File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/27418-fdr_bh). The current filter computes the step-up threshold directly on all 210 tests, including exact zeros. |

The archive also contains [**GenLouvain**](https://github.com/GenLouvain/GenLouvain) by **Lucas G. S. Jeub, Marya Bazzi, Inderjit S. Jutla and Peter J. Mucha**. The archived within-hemisphere entry point reviewed for this release called the Brain Connectivity Toolbox routine. GenLouvain is a separate project with its [own license](https://github.com/GenLouvain/GenLouvain/blob/master/License.txt). It is neither bundled nor called by this package.

## Reuse

The [MIT license](LICENSE) covers the implementation and documentation in this repository. External software, publications and atlases retain their own terms. If you supply partitions from another package through `bg42_summary`, cite that package and version as well. Different optimizers can yield different solutions even for the same graph.
