function cl_apply_slice_zoom(ax, zoom, voxel_size_mm, mri_shift_mm)
%CL_APPLY_SLICE_ZOOM  Crop slice axes to the central portion of the image.
%
%   zoom = 1 (default): full image, MRI_shift_mm ignored
%   zoom = 2: central 50% (linear zoom factor 2)
%   zoom = 4: central 25%
%
%   mri_shift_mm: vertical pan in mm, applied only when zoom > 1.
%   Negative moves the image and markers up (MRI_shift_mm = -20 -> 20 mm up).
%
% Example:
%   cl_apply_slice_zoom(gca, 2, 0.5, -20);

if nargin < 1 || isempty(ax)
    ax = gca;
end
if nargin < 2 || isempty(zoom) || zoom <= 1
    return;
end
if nargin < 3 || isempty(voxel_size_mm)
    voxel_size_mm = 1;
end
if nargin < 4 || isempty(mri_shift_mm)
    mri_shift_mm = 0;
end

full_yl = ylim(ax);
xl = xlim(ax);
yl = full_yl;
xc = mean(xl);
yc = mean(yl);
half_w = diff(xl) / (2 * zoom);
half_h = diff(yl) / (2 * zoom);
xlim(ax, [xc - half_w, xc + half_w]);
ylim(ax, [yc - half_h, yc + half_h]);
axis(ax, 'square');

if mri_shift_mm ~= 0 && voxel_size_mm > 0
    % YDir is reverse: increasing ylim moves image content up on screen.
    yl = ylim(ax) + (-mri_shift_mm / voxel_size_mm);
    span = diff(yl);
    if yl(1) < full_yl(1)
        yl = [full_yl(1), full_yl(1) + span];
    end
    if yl(2) > full_yl(2)
        yl = [full_yl(2) - span, full_yl(2)];
    end
    ylim(ax, yl);
end

end
