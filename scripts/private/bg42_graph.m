function w = bg42_graph(r,p)
% Symmetric nonnegative graph from the 210 distinct off-diagonal tests.
% Benjamini and Hochberg (1995), step-up procedure at q = 0.05.
index = triu(true(21),1);
prob = p(index);
if any(~isfinite(prob) | prob < 0 | prob > 1) || any(~isfinite(r(index)))
    error('bg42:NumericalRange', ...
        'Invalid Pearson coefficients or probabilities. Check signal scaling and variance.');
end
ordered = sort(prob);
k = find(ordered <= (1:210)' * 0.05 / 210, 1, 'last');
w = zeros(21);
if ~isempty(k)
    w(index) = abs(r(index)) .* (prob <= ordered(k));
    w = w + w.';
end
end
