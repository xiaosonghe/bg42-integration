function labels = bg42_partitions(w, repetitions)
% Randomized multilevel modularity maximization for a small undirected graph.
% The implementation works with dense indicator matrices. See METHODS.md.
n = size(w,1);
fraction = w / sum(w(:));
degree = sum(fraction,2);
B = fraction - degree * degree.';
labels = zeros(n,repetitions);
for k = 1:repetitions
    membership = eye(n);
    previous = 0;
    for roundIndex = 1:100
        % Refine on the original nodes after every multilevel pass.
        membership = multilevel(B,membership);
        q = trace(membership.' * B * membership);
        gain = q - previous;
        if gain <= 1e-8, break; end
        previous = q;
    end
    if gain > 1e-8
        error('bg42:RefinementLimit', 'Modularity refinement did not converge.');
    end
    [~,labels(:,k)] = max(membership,[],2);
end
end

function groups = multilevel(B,start)
n = size(B,1);
groups = eye(n);
assignment = start;
priorScore = trace(start.' * B * start);
while true
    % Each column of groups is a set of original nodes in a supernode.
    objective = groups.' * B * groups;
    count = size(objective,1);
    % A diagonal term is constant for all possible destinations of a node.
    objective(1:count+1:end) = 0;
    if size(assignment,2) < count
        assignment(:,end+1:count) = 0;
    end
    for sweep = 1:500
        changed = false;
        for node = randperm(count)
            % Values give half the modularity gain relative to isolation.
            values = objective(node,:) * assignment;
            [best,destination] = max(values);
            if best > values(assignment(node,:)==1) + 1e-10
                assignment(node,:) = 0;
                assignment(node,destination) = 1;
                changed = true;
            end
        end
        if ~changed, break; end
    end
    if changed
        error('bg42:SweepLimit', 'Local modularity moves did not converge.');
    end
    assignment = assignment(:,any(assignment,1));
    groups = groups * assignment;
    % If the starting partition was already locally optimal, a redundant
    % sweep at the coarser level would shift the subsequent random streams.
    nextScore = trace(groups.' * B * groups);
    if size(groups,2) == count || nextScore-priorScore <= 1e-10, break; end
    priorScore = nextScore;
    assignment = eye(size(groups,2));
end
end
