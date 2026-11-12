% Reads VOI betas from VGD file and writes to a csv with:
%   - one row per [VOI x participant] (grouped by VOI)
%   - 2 columns with the VOI and participant
%   - 1 column per POI
%
% Intended for created VGD with:
%   BetaStatistics:     no
%   SepSubjPreds:       yes
%   SepStudyPreds:      no


function vgd2csv_SepSubjPreds(filepath_vgd)

arguments
    filepath_vgd (1,:) char
end

%%
filepath_csv = [filepath_vgd '.csv'];

%%

% load
vgd = xff(filepath_vgd);

% confirm vgd settings
if ~strcmp(vgd.BetaStatistics, 'no')
    error("BetaStatistics must be disabled when creating VGD")
end
if ~strcmp(vgd.SepSubjPreds, 'yes')
    error("SepSubjPreds must be enabled when creating VGD (could write a version for SepSubjPreds=no)")
end
if ~strcmp(vgd.SepStudyPreds, 'no')
    error("SepStudyPreds must be disabled when creating VGD")
end

%%

pat = '(?<sub>sub-\d+):\s*(?<cond>.*?)\s+\W+';
info = regexp(vgd.RowLabels, pat, 'names', 'once');
info = struct2table(cell2mat(info));
info = convertvars(info, @iscell, "string");

subs = unique(info.sub);
conds = unique(info.cond);
vois = string(vgd.VOILabels);

subs_count = length(subs);
conds_count = length(conds);
vois_count = length(vois);


%%

rows = subs_count * vois_count;

vars = ["VOI"         "string"
        "Participant" "string"
        conds         repmat("double", [conds_count 1])
        ];

tbl = table(Size=[rows size(vars,1)], VariableNames=vars(:,1), VariableTypes=vars(:,2));
tbl{:,:} = nan;

%%

row = 0;
for v = 1:vois_count
    voi = vois(v);
    for s = 1:subs_count
        sub = subs(s);

        row = row + 1;
        tbl.VOI(row) = voi;
        tbl.Participant(row) = sub;

        for c = 1:conds_count
            cond = conds(c);

            select = find( (info.sub == sub) & (info.cond == cond) );
            if length(select) ~= 1
                error
            else
                tbl.(cond)(row) = vgd.GLMData(select,v);
            end
        end
    end
end

disp(tbl)

%%
if exist(filepath_csv, "file")
    delete(filepath_csv)
end
writetable(tbl, filepath_csv)
disp Done!