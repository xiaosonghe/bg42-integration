function nodes = bg42_nodes()
%BG42_NODES Expected column dictionary. Rows correspond to labels 1 to 42.
%   Labels refer to physical left and right, independent of clinical status.
column = (1:42)';
hemisphere = [repmat({'left'},21,1); repmat({'right'},21,1)];
local = mod(column-1,21)+1;
names = {'caudate','ventral_striatum','putamen','GPe','GPi','SN','STN', ...
    'anterior_Tha','mediodorsal_Tha','lateral_ventral_Tha','posterior_Tha'};
segments = repelem(names,[4 1 5 1 1 1 1 1 1 3 2]);
region = reshape(segments(local),[],1);
pooled = repelem({'Str','GP','SN','STN','Tha'},[10 2 1 1 7]);
system = reshape(pooled(local),[],1);
nodes = table(column,hemisphere,local,system,region);
end
