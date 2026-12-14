function out = bg42_features(x, repetitions, seed)
%BG42_FEATURES Within-hemisphere integration for ordered BG42 time series.
%   OUT = BG42_FEATURES(X, REPETITIONS, SEED) expects frames x 42 doubles.
%   See BG42_NODES for the column order. Defaults: 1000 iterations, seed 42.
%   Example: out = bg42_features(bg42_example(), 1000, 42);
%   The second hemisphere uses SEED + 1. The caller's stream is restored.
%   See also BG42_TABLE, BG42_SUMMARY, BG42_EXAMPLE, BG42_NODES.

if nargin < 2, repetitions = 1000; end
if nargin < 3, seed = 42; end
if ~isa(x, 'double') || ~isreal(x) || ~ismatrix(x) || issparse(x) || ...
        size(x,2) ~= 42 || size(x,1) < 4 || ~all(isfinite(x(:)))
    error('bg42:InvalidSeries', ...
        'Expected a finite real double matrix with at least 4 rows and exactly 42 columns.');
end
if any(max(x,[],1) == min(x,[],1))
    error('bg42:ConstantColumn', 'Each parcel must have nonzero variation.');
end
validateattributes(repetitions, {'numeric'}, ...
    {'real','scalar','finite','integer','positive'}, mfilename,'repetitions');
validateattributes(seed, {'numeric'}, ...
    {'real','scalar','finite','integer','>=',0,'<=',2^32-2}, mfilename,'seed');
seed = double(seed);
repetitions = double(repetitions);
original = rng;
restoreStream = onCleanup(@() rng(original));

weights = zeros(21,21,2);
partitions = zeros(21,repetitions,2);
edgeCount = zeros(2,1);
for h = 1:2
    rng(seed+h-1,'twister');
    [r,p] = corr(x(:, (1:21) + 21*(h-1)));
    w = bg42_graph(r,p);
    weights(:,:,h) = w;
    edgeCount(h) = nnz(triu(w,1));
    if edgeCount(h) == 0
        % Each node occupies a separate community. The flag is essential.
        partitions(:,:,h) = repmat((1:21)',1,repetitions);
    else
        partitions(:,:,h) = bg42_partitions(w,repetitions);
    end
end
out = bg42_summary(partitions);
out.version = '1.0.0';
out.matlab = version;
out.frames = size(x,1);
out.seed = seed;
out.seeds = [seed;seed+1];
out.weights = weights;
out.edge_count = edgeCount;
out.density = edgeCount / 210;
out.empty_graph = edgeCount == 0;
out.partitions = partitions;
end
