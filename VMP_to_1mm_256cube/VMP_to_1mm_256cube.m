% VMP_to_1mm_256cube
%
% Converts any VMP with any integer resolution to 1mm in a 0-255 bounding
% box. When upsampling, data is NOT interpolated (i.e., uses nearest
% neighbour).
%
% Voxel count (for Bonferroni/FDR) is set to the number of non-NaN,
% non-zero voxels in the ORIGINAL box/resolution (i.e., not inflated by
% upsampling).
%
% Useful for combining or comparing VMPs with different resolutions and/or
% bounding boxes.


%% Enter filename without extension
% filename = 'MultipleDemand';
filename = 'Play-React_without-ref-to-baseline';






%% Load and prep
vmp = xff([filename '.vmp']);

res = vmp.Resolution;
if mod(res, 1) ~= 0 || res < 1
    vmp.ClearObject;
    error('VMP resolution must be a positive integer.');
end


%% Loop over all maps stored in the VMP
for m = 1:numel(vmp.Map)
    origData = vmp.Map(m).VMPData;
    
    % 1. Upsample data to 1mm using exact voxel replication (Kronecker product)
    if res > 1
        upData = repelem(origData, res, res, res);
    else
        upData = origData;
    end
    
    % 2. Create an empty 256x256x256 cube matching original data class
    fullCube = zeros(256, 256, 256, class(origData));
    
    % 3. Insert upsampled data into the 0-based bounding box coordinates
    % (+1 converts BrainVoyager's 0-based Start to MATLAB's 1-based indexing)
    xIdx = (vmp.XStart + 1) : vmp.XEnd;
    yIdx = (vmp.YStart + 1) : vmp.YEnd;
    zIdx = (vmp.ZStart + 1) : vmp.ZEnd;
    
    fullCube(xIdx, yIdx, zIdx) = upData;
    
    % Store back into the map
    vmp.Map(m).VMPData = fullCube;

    % calculate BonferroniValue from original space/resolution
    %   number of non-NaN, non-zero voxels
    vmp.Map(m).BonferroniValue = sum(~isnan(origData(:)) & ~(origData(:)==0));

    % also set lower thresh to 0
    vmp.Map(m).LowerThreshold = 0;
end

%% 4. Update VMP header fields to 1mm and 0-256 bounding box
vmp.Resolution = 1;
vmp.XStart = 0; vmp.XEnd = 256;
vmp.YStart = 0; vmp.YEnd = 256;
vmp.ZStart = 0; vmp.ZEnd = 256;

%% 5. Save
vmp.SaveAs([filename '_1mm_256cube.vmp']);
vmp.ClearObject;
