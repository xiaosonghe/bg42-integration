function out = bg42_summary(labels)
%BG42_SUMMARY Pool community assignments, including from an external solver.
%   LABELS is 21 nodes x K partitions x 2 hemispheres (left, right).
%   Positive integer labels need only be consistent within a partition.
%   Output row order is left, right. Off-diagonal entries are probabilities.

if ~isnumeric(labels) || ~isreal(labels) || ndims(labels) ~= 3 || ...
        size(labels,1) ~= 21 || size(labels,2) < 1 || size(labels,3) ~= 2 || ...
        any(~isfinite(labels(:)) | labels(:) < 1 | labels(:) ~= fix(labels(:)))
    error('bg42:InvalidLabels','Expected a 21 x K x 2 positive integer array, K >= 1.');
end
out.hemispheres = {'left';'right'};
out.repetitions = size(labels,2);
out.allegiance = zeros(21,21,2);
out.pairs = {'Str-GP','Str-SN','GP-SN','Str-STN','GP-STN','SN-STN', ...
    'Str-Tha','GP-Tha','SN-Tha','STN-Tha'};
out.targets = {'caudate','ventral_striatum','putamen','SN','STN', ...
    'anterior_Tha','mediodorsal_Tha','lateral_ventral_Tha','posterior_Tha'};
nodes = bg42_nodes();
systems = nodes.system(1:21);
areas = nodes.region(1:21);
out.integration = zeros(2,10);
out.gpe = zeros(2,9);
out.gpi = zeros(2,9);
for h = 1:2
    % Average the within-partition indicators in blocks to bound memory.
    total = zeros(21);
    for first = 1:256:out.repetitions
        last = min(out.repetitions,first+255);
        z = reshape(labels(:,first:last,h),21,1,[]);
        total = total + sum(z == permute(z,[2 1 3]),3);
    end
    a = total / out.repetitions;
    out.allegiance(:,:,h) = a;
    for j = 1:numel(out.pairs)
        pair = strsplit(out.pairs{j},'-');
        block = a(strcmp(systems,pair{1}),strcmp(systems,pair{2}));
        out.integration(h,j) = mean(block(:));
    end
    for j = 1:numel(out.targets)
        target = strcmp(areas,out.targets{j});
        out.gpe(h,j) = mean(a(strcmp(areas,'GPe'),target));
        out.gpi(h,j) = mean(a(strcmp(areas,'GPi'),target));
    end
end
end
