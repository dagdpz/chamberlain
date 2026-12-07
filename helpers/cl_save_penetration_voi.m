function voi_path = cl_save_penetration_voi(data, grid_spacing, vmr_ud, radius_vox)
%CL_SAVE_PENETRATION_VOI  One spherical VOI per site for one experiment_id.
%
%   voi_path = cl_save_penetration_voi(data, grid_spacing, vmr_ud)
%   voi_path = cl_save_penetration_voi(data, grid_spacing, vmr_ud, radius_vox)
%
% data: struct from cl_load_penetration_experiment (xyz, penetration_date,
%       vmr_path, z_offset_mm, monkey_prefix).
% Writes {vmr_stem}_{experiment_id}.voi and runs ne_voicoord2tal.
% Voxel order matches cl_plot_electrode_localization: [y z x].

if nargin < 4 || isempty(radius_vox)
    radius_vox = 2;
end

n = size(data.xyz, 1);
if n == 0
    error('cl_save_penetration_voi:empty', 'No sites in %s.', data.experiment_id);
end

xyz_mm = zeros(n, 3);
xyz_mm(:, 1:2) = data.xyz(:, 1:2) * grid_spacing;
xyz_mm(:, 3) = data.xyz(:, 3) + data.z_offset_mm;

half = round(vmr_ud.voxel_dim / 2);
y = half - round(xyz_mm(:, 2) / vmr_ud.voxel_size);
x = xyz_mm(:, 1) / vmr_ud.voxel_size + half;
z = half - xyz_mm(:, 3) / vmr_ud.voxel_size;

voi = xff('new:voi');
voi.FileVersion = 4;
voi.ReferenceSpace = 'ACPC';
voi.Convention = 2;
voi.NrOfVOIs = n;

for i = 1:n
    voi.VOI(i).Name = [data.monkey_prefix data.penetration_date{i}];
    voi.VOI(i).Color = [255 0 0];
    voi.VOI(i).Voxels = sortrows(ne_voi_sphere_around_voxel([y(i) z(i) x(i)], radius_vox), -3);
    voi.VOI(i).NrOfVoxels = length(voi.VOI(i).Voxels);
end

[vmr_dir, vmr_stem, ~] = fileparts(data.vmr_path);
voi_path = fullfile(vmr_dir, [vmr_stem '_' data.experiment_id '.voi']);
voi.SaveAs(voi_path);
fprintf('Saved VOI: %s (%d sites, radius %g vox)\n', voi_path, n, radius_vox);
ne_voicoord2tal(voi_path);

end
