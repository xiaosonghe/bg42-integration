function fig = bg42_plot(out)
%BG42_PLOT Display node co-assignment probabilities for both hemispheres.
%   FIG = BG42_PLOT(OUT) accepts BG42_FEATURES or BG42_SUMMARY output.
%   Thin lines indicate boundaries between anatomical systems.
if ~isfield(out,'allegiance') || ~isequal(size(out.allegiance),[21 21 2])
    error('bg42:InvalidAllegiance','Expected two 21 by 21 allegiance matrices.');
end
fig = figure('Name','BG42 integration','NumberTitle','off', ...
    'Color','w','Units','pixels','Position',[80 80 1120 540]);
ticks = [5.5 11.5 13 14 18];
names = {'Str','GP','SN','STN','Tha'};
stops = [245 249 249; 174 217 212; 61 161 157; 17 100 118; 19 50 77]/255;
colormap(fig,interp1(linspace(0,1,size(stops,1)),stops,linspace(0,1,256)));
sides = {'Left hemisphere','Right hemisphere'};
for h = 1:2
    ax = axes('Parent',fig,'Units','pixels','Position',[76+(h-1)*492 95 392 392]);
    imagesc(ax,out.allegiance(:,:,h),[0 1]);
    axis(ax,'image');
    set(ax,'XTick',ticks,'YTick',ticks,'XTickLabel',names,'YTickLabel',names, ...
        'XTickLabelRotation',48,'TickLength',[0 0],'FontName','Helvetica', ...
        'FontSize',10,'XColor',[.16 .25 .33],'YColor',[.16 .25 .33]);
    for edge = [10.5 12.5 13.5 14.5]
        line(ax,[edge edge],[.5 21.5],'Color',[.6 .71 .74],'LineWidth',.65);
        line(ax,[.5 21.5],[edge edge],'Color',[.6 .71 .74],'LineWidth',.65);
    end
    heading = sides{h};
    if isfield(out,'empty_graph') && out.empty_graph(h)
        heading = [sides{h} ' (empty graph)'];
    end
    title(ax,heading,'Color',[.06 .19 .3],'FontSize',15);
    if isfield(out,'integration')
        text(ax,.5,-.176,sprintf('Str-GP   %.2f      |      GP-Tha   %.2f', ...
            out.integration(h,1),out.integration(h,8)), ...
            'Units','normalized','HorizontalAlignment','center', ...
            'Color',[.07 .32 .36],'FontWeight','bold','FontSize',11);
    end
    ax.Units = 'normalized';
end
bar = colorbar(ax,'Units','pixels','Position',[993 95 17 392]);
bar.Ticks = 0:.25:1;
bar.Label.String = 'Co-assignment probability';
bar.Label.FontSize = 11;
bar.Color = [.16 .25 .33];
bar.Units = 'normalized';
end
