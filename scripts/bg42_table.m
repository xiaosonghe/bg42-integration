function result = bg42_table(out)
%BG42_TABLE Tidy results from BG42_FEATURES, 28 rows for each hemisphere.
%   T = BG42_TABLE(OUT) retains graph status and run settings.
%   Use writetable(T,'features.csv') to save to a chosen, unused filename.
if ~isstruct(out) || ~isscalar(out) || ~all(isfield(out, ...
        {'frames','edge_count','density','seeds','empty_graph','version','matlab'}))
    error('bg42:MissingMetadata','Call bg42_table on a bg42_features result.');
end
hemisphere = repelem(out.hemispheres,28,1);
family = repmat(repelem({'pooled';'GPe';'GPi'},[10;9;9],1),2,1);
pathway = repmat([out.pairs, strcat('GPe-',out.targets), ...
    strcat('GPi-',out.targets)].',2,1);
value = reshape([out.integration,out.gpe,out.gpi].',[],1);
frames = repmat(out.frames,56,1);
repetitions = repmat(out.repetitions,56,1);
seed = repelem(out.seeds,28,1);
edges = repelem(out.edge_count,28,1);
density = repelem(out.density,28,1);
empty_graph = repelem(out.empty_graph,28,1);
software_version = repmat({out.version},56,1);
matlab_version = repmat({out.matlab},56,1);
result = table(hemisphere,family,pathway,value,frames,repetitions,seed, ...
    edges,density,empty_graph,software_version,matlab_version);
end
