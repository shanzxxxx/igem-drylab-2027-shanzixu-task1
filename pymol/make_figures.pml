# Run from the submission root with @pymol/make_figures.pml.
# This script starts a fresh PyMOL session and writes to pymol_renders/.
reinitialize

python
from pathlib import Path
from pymol import cmd

root = Path.cwd()
output = root / 'pymol_renders'
output.mkdir(exist_ok=True)

cmd.load(str(root / 'prep' / '4EY7_A_receptor_single.pdb'), 'receptor')
cmd.load(str(root / 'prep' / '4EY7_A_E20_reference.pdb'), 'crystal')
cmd.load(str(root / 'docking' / '4EY7_E20_mode1.pdb'), 'docked')

cmd.bg_color('white')
cmd.set('ray_opaque_background', 1)
cmd.set('antialias', 2)
cmd.set('valence', 0)
cmd.set('ray_shadows', 0)
cmd.set('specular', 0.30)
cmd.set('shininess', 24)
cmd.set_color('ligand_orange', [0.94, 0.49, 0.12])
cmd.set_color('residue_violet', [0.40, 0.42, 0.70])
cmd.set_color('contact_plum', [0.55, 0.29, 0.58])

# Figure 1. Full protein and experimental ligand.
cmd.hide('everything', 'all')
cmd.show('cartoon', 'receptor')
cmd.color('slate', 'receptor')
cmd.show('sticks', 'crystal and not hydro')
cmd.color('ligand_orange', 'crystal')
cmd.set('stick_radius', 0.25, 'crystal')
cmd.viewport(1600, 1200)
cmd.set_view((
    -0.53132927, 0.78550708, -0.31723329,
    -0.11858746, -0.43973282, -0.89024854,
    -0.83880013, -0.43539435, 0.32680243,
    0.0, 0.0, -212.85621643,
    -2.96730042, -40.11300659, 30.82645416,
    59.90560532, 365.80685425, -20.0,
))
cmd.png(str(output / 'figure_1_overview_render.png'), 2400, 1800, dpi=300, ray=1)

# Figure 2. Both poses are in the original receptor coordinate frame.
cmd.hide('everything', 'all')
cmd.show('sticks', '(crystal or docked) and not hydro')
cmd.color('marine', 'docked')
cmd.set('stick_radius', 0.24, 'crystal')
cmd.set('stick_transparency', 0.40, 'crystal')
cmd.set('stick_radius', 0.14, 'docked')
cmd.set_view((
    -0.78179532, 0.48467141, -0.39228785,
    0.29108098, -0.27269349, -0.91701150,
    -0.55142367, -0.83110291, 0.07211185,
    0.0, 0.0, -49.72748184,
    -14.08529568, -43.85212326, 27.65473747,
    39.20552826, 60.24943542, -20.0,
))
cmd.png(str(output / 'figure_2_overlay_render.png'), 2400, 1800, dpi=300, ray=1)

# Figure 3. Crystal ligand and four nearby residues on a white background.
cmd.hide('everything', 'all')
cmd.set('depth_cue', 0)
cmd.set('orthoscopic', 1)
cmd.viewport(2100, 1200)
pocket = 'receptor and resi 86+286+295+337 and not hydro'
cmd.show('sticks', pocket)
cmd.color('residue_violet', pocket)
cmd.set('stick_radius', 0.165, 'receptor')
cmd.show('sticks', 'crystal and not hydro')
cmd.set('stick_radius', 0.215, 'crystal')
cmd.set('stick_transparency', 0, 'crystal')

contact = 'pocket_contact'
contact_distance = cmd.distance(
    contact, 'crystal and name O24', 'receptor and resi 295 and name N', label=0,
)
cmd.set('dash_color', 'contact_plum', contact)
cmd.set('dash_gap', 0.23, contact)
cmd.set('dash_length', 0.23, contact)
cmd.set('dash_radius', 0.069, contact)
print(f'Crystal O24 to Phe295 backbone N: {contact_distance:.2f} angstrom')

cmd.set_view((
    0.77589375, 0.58624458, 0.23303680,
    -0.14164342, -0.19807729, 0.96989822,
    0.61475688, -0.78554612, -0.07064924,
    0.0, 0.0, -83.72859192,
    -13.44862080, -43.92736816, 27.92283249,
    66.01226044, 101.44492340, 20.0,
))

cmd.set('label_color', 'black')
cmd.set('label_size', 30)
cmd.set('label_shadow_mode', 0)
cmd.set('label_relative_mode', 1)
cmd.set('label_connector', 1)
for resi, atom, label, screen_point in (
    ('295', 'CZ', 'Phe295', (0.31, 0.50, 0.9)),
    ('337', 'CZ', 'Tyr337', (0.45, 0.29, 0.9)),
    ('286', 'CA', 'Trp286', (-0.54, -0.34, 0.9)),
    ('86', 'CZ2', 'Trp86', (0.59, -0.32, 0.9)),
):
    anchor = f'receptor and resi {resi} and name {atom}'
    cmd.label(anchor, repr(label))
    cmd.set('label_screen_point', screen_point, anchor)

cmd.png(str(output / 'figure_3_pocket_render.png'), 2400, 1320, dpi=300, ray=1)
python end
