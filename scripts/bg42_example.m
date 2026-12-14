function x = bg42_example()
%BG42_EXAMPLE Deterministic toy signals with two separate cliques per side.
%   X = BG42_EXAMPLE() returns 240 x 42 sinusoids, with no file access.
%   On the left, the pallidum shares a signal with the striatum.
%   On the right, it shares a signal with the thalamus instead.
time = (0:239)'/240;
waves = sin(2*pi*time*(1:46));
block = repelem(1:4,[12,9,10,11]);
x = waves(:,block) + 0.2*waves(:,5:46);
end
