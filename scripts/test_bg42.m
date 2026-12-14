function test_bg42()
%TEST_BG42 Verify integration, graph construction and exports without files.
original = rng;
x = bg42_example();
assert(isequal(size(x),[240,42]));
a = bg42_features(x);
assert(isequal(original,rng), 'The caller RNG was changed.');
assert(isequal(a,bg42_features(x,1000,42)), 'Fixed seed reproducibility');
assert(isequal(a.integration(:,[1,8]),[1 0;0 1]), 'Left/right pathway mapping');
assert(isequal(a.gpe(:,3),[1;0]) && isequal(a.gpi(:,9),[0;1]));
assert(isequal(a.edge_count,[102;100]) && ~any(a.empty_graph));
assert(isequal(a.seeds,[42;43]));
for h = 1:2
    assert(issymmetric(a.weights(:,:,h)));
    assert(all(diag(a.weights(:,:,h)) == 0));
    assert(all(diag(a.allegiance(:,:,h)) == 1));
    assert(issymmetric(a.allegiance(:,:,h)));
end
% A sign reversal should leave all absolute edge weights unchanged.
signed = x;
signed(:,1:2:42) = -signed(:,1:2:42);
assert(isequal(a.weights,bg42_features(signed,3,42).weights));
swapped = bg42_features(x(:,[22:42 1:21]),7,0);
assert(isequal(swapped.integration,flipud(a.integration)));
% Ties and exact zero probabilities must survive step-up screening.
r = eye(21);
r(1,2) = -1; r(1,3) = .6; r(1,4) = -.5; r(1,5) = .2;
p = ones(21);
p(1,2:5) = [0 .0006 .0006 .001];
w = bg42_graph(r,p);
assert(nnz(w)==6 && isequal(w(1,2:5),[1 .6 .5 0]));
% Empty halves are flagged, so a default zero can be identified.
independent = sin(2*pi*(0:239)'/240*(1:42));
empty = bg42_features(independent,2,42);
assert(all(empty.empty_graph) && ~any(empty.integration(:)));
oneEmpty = bg42_features([independent(:,1:21),x(:,22:42)],3,42);
assert(isequal(oneEmpty.empty_graph,[true;false]));
% Partition labels need not be aligned between runs or hemispheres.
z = ones(21,2,2);
z(:,2,1) = (1:21)';
z(:,1,2) = 27;
s = bg42_summary(z);
assert(all(s.integration(1,:)==.5) && all(s.gpi(2,:)==1));
assert(all(s.gpe(1,:)==.5));
z = ones(21,1,2);
z(1:4,1,:) = 3;
s = bg42_summary(z);
assert(s.integration(1,1)==.6 && s.gpi(1,1)==0 && s.gpi(1,2)==1);
nodes = bg42_nodes();
assert(height(nodes)==42 && strcmp(nodes.region{33},'GPi'));
t = bg42_table(a);
assert(height(t)==56 && all(t.seed(1:28)==42) && all(t.seed(29:56)==43));
assert(isequal(t.value(strcmp(t.pathway,'GP-Tha')),[0;1]));
assert(strcmp(t.pathway{28},'GPi-posterior_Tha'));
assert(all(t.value>=0 & t.value<=1));
% Error cases
bad = x; bad(2,2) = NaN;
reject(@() bg42_features(bad,2,1),'bg42:InvalidSeries');
bad = x; bad(:,3) = 9;
reject(@() bg42_features(bad,2,1),'bg42:ConstantColumn');
reject(@() bg42_features(x(:,1:41),2,1),'bg42:InvalidSeries');
reject(@() bg42_features(x(1:3,:),2,1),'bg42:InvalidSeries');
reject(@() bg42_features(x,0,1),'MATLAB:');
reject(@() bg42_features(x,2,2^32-1),'MATLAB:');
reject(@() bg42_summary(zeros(21,1,2)),'bg42:InvalidLabels');
reject(@() bg42_table(s),'bg42:MissingMetadata');
assert(isequal(original,rng));
fprintf('BG42 tests passed on MATLAB %s.\n',version);
disp(t(ismember(t.pathway,{'Str-GP','GP-Tha'}), ...
    {'hemisphere','pathway','value','density','empty_graph'}));
end

function reject(f,prefix)
try
    f();
catch failure
    if strncmp(failure.identifier,prefix,numel(prefix)), return; end
    rethrow(failure)
end
error('test_bg42:MissingError','Invalid input passed validation.');
end
