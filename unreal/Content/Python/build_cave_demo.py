# -*- coding: utf-8 -*-
# SOLSTICE - Demo technique HD-2D (Unreal Engine 5)
# A executer DANS l'editeur : menu Tools > Execute Python Script > choisir ce fichier.
# Construit la caverne 3D (pixel art + Lumen + brume volumetrique) et la sauvegarde.

import os
import unreal

TEX_DIR = os.path.join(unreal.Paths.project_content_dir(), 'Textures')
NAMES = ['CaveFloor', 'CaveWall', 'Crystal', 'Sand', 'Rock2', 'Kelp', 'Corail', 'Luce', 'Fog']

mm = unreal.MaterialEditingLibrary


def log(msg):
    unreal.log('[SOLSTICE] ' + str(msg))


# ---------------------------------------------------------------- 1) textures
at = unreal.AssetToolsHelpers.get_asset_tools()
tasks = []
for n in NAMES:
    t = unreal.AssetImportTask()
    t.filename = os.path.join(TEX_DIR, n + '.png')
    t.destination_path = '/Game/Textures'
    t.destination_name = n
    t.automated = True
    t.save = True
    tasks.append(t)
at.import_asset_tasks(tasks)
log('textures importees')


def tex(name):
    t = unreal.EditorAssetLibrary.load_asset('/Game/Textures/' + name)
    if t is not None:
        t.set_editor_property('filter', unreal.TextureFilter.TF_NEAREST)
        t.set_editor_property('mip_gen_settings', unreal.TextureMipGenSettings.TMGS_NO_MIPMAPS)
    return t


# ---------------------------------------------------------------- 2) materiaux
def make_mat(path, name, unlit=False, translucent=False, two_sided=True):
    m = mm.create_material(path, name)
    if unlit:
        m.set_editor_property('shading_model', unreal.MaterialShadingModel.MSM_UNLIT)
    if translucent:
        m.set_editor_property('blend_mode', unreal.BlendMode.BLEND_TRANSLUCENT)
    if two_sided:
        m.set_editor_property('two_sided', True)
    return m


def add_tex(mat, texture, u=1.0, v=1.0, y=0):
    tc = mm.create_material_expression(mat, unreal.MaterialExpressionTextureCoordinate, -460, y)
    tc.set_editor_property('u_tiling', u)
    tc.set_editor_property('v_tiling', v)
    ts = mm.create_material_expression(mat, unreal.MaterialExpressionTextureSample, -240, y)
    ts.set_editor_property('texture', texture)
    mm.connect_material_expressions(tc, '', ts, 'UVS')
    return ts


def boost_emissive(mat, ts, r=3.0, g=2.6, b=2.0, y=140):
    c = mm.create_material_expression(mat, unreal.MaterialExpressionConstant3Vector, -460, y)
    c.set_editor_property('constant', unreal.LinearColor(r, g, b, 1.0))
    mul = mm.create_material_expression(mat, unreal.MaterialExpressionMultiply, -240, y)
    mm.connect_material_expressions(ts, 'RGB', mul, 'A')
    mm.connect_material_expressions(c, '', mul, 'B')
    mm.connect_material_property(mul, '', unreal.MaterialProperty.MP_EMISSIVE_COLOR)


def surf_mat(path, name, texture, u, v):
    m = make_mat(path, name)
    ts = add_tex(m, texture, u, v)
    mm.connect_material_property(ts, 'RGB', unreal.MaterialProperty.MP_BASE_COLOR)
    mm.recompile_material(m)
    return m


m_floor = surf_mat('/Game/M_Floor', 'M_Floor', tex('CaveFloor'), 30.0, 17.0)
m_wall = surf_mat('/Game/M_Wall', 'M_Wall', tex('CaveWall'), 30.0, 6.0)
m_sand = surf_mat('/Game/M_Sand', 'M_Sand', tex('Sand'), 10.0, 17.0)

m_crystal = make_mat('/Game/M_Crystal', 'M_Crystal', unlit=True)
ts = add_tex(m_crystal, tex('Crystal'))
try:
    boost_emissive(m_crystal, ts, 3.0, 2.2, 1.4)
    log('emissif cristal OK')
except Exception as e:
    mm.connect_material_property(ts, 'RGB', unreal.MaterialProperty.MP_EMISSIVE_COLOR)
    log('emissif simple (boost ignore): ' + str(e))
mm.connect_material_property(ts, 'RGB', unreal.MaterialProperty.MP_BASE_COLOR)
mm.recompile_material(m_crystal)

m_luce = make_mat('/Game/M_Luce', 'M_Luce', unlit=True, translucent=True)
ts = add_tex(m_luce, tex('Luce'))
mm.connect_material_property(ts, 'RGB', unreal.MaterialProperty.MP_EMISSIVE_COLOR)
mm.connect_material_property(ts, 'A', unreal.MaterialProperty.MP_OPACITY)
mm.recompile_material(m_luce)

m_deco = make_mat('/Game/M_Dec', 'M_Dec', unlit=True, translucent=True)


def deco_mat(path, name, texture):
    m = make_mat(path, name, unlit=True, translucent=True)
    ts = add_tex(m, texture)
    mm.connect_material_property(ts, 'RGB', unreal.MaterialProperty.MP_EMISSIVE_COLOR)
    mm.connect_material_property(ts, 'A', unreal.MaterialProperty.MP_OPACITY)
    mm.recompile_material(m)
    return m


m_kelp = deco_mat('/Game/M_Kelp', 'M_Kelp', tex('Kelp'))
m_corail = deco_mat('/Game/M_Corail', 'M_Corail', tex('Corail'))
m_fog = deco_mat('/Game/M_Fog', 'M_Fog', tex('Fog'))
log('materiaux OK')

# ---------------------------------------------------------------- 3) niveau
if unreal.EditorAssetLibrary.does_asset_exist('/Game/CaveDemo'):
    unreal.EditorLevelLibrary.open_level('/Game/CaveDemo')
else:
    unreal.EditorLevelLibrary.new_level('/Game/CaveDemo')
esa = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
CUBE = unreal.EditorAssetLibrary.load_asset('/Engine/BasicShapes/Cube')
PLANE = unreal.EditorAssetLibrary.load_asset('/Engine/BasicShapes/Plane')


def mesh(cls_mesh, loc, scale, mat, rot=(0, 0, 0)):
    a = esa.spawn_actor_from_class(unreal.StaticMeshActor, unreal.Vector(*loc), unreal.Rotator(*rot))
    comp = a.static_mesh_component
    comp.set_static_mesh(cls_mesh)
    comp.set_material(0, mat)
    a.set_actor_scale3d(unreal.Vector(*scale))
    a.set_actor_label('SOL_' + mat.get_name() + '_' + str(len(esa.get_all_level_actors())))
    return a


# sol caverne + bande de sable (aperçu Partie 2)
mesh(PLANE, (-500, 0, 0), (20.0, 17.0, 1.0), m_floor)
mesh(PLANE, (1000, 0, 2), (10.0, 17.0, 1.0), m_sand)
# murs + plafond
mesh(CUBE, (0, -900, 300), (30.0, 1.0, 6.0), m_wall)
mesh(CUBE, (0, 900, 300), (30.0, 1.0, 6.0), m_wall)
mesh(CUBE, (-1500, 0, 300), (1.0, 17.0, 6.0), m_wall)
mesh(CUBE, (1500, 0, 300), (1.0, 17.0, 6.0), m_wall)
mesh(PLANE, (0, 0, 600), (30.0, 17.0, 1.0), m_wall)
# piliers
for px, py in ((-800, -350), (-800, 350), (-200, 0), (500, -400)):
    mesh(CUBE, (px, py, 300), (2.0, 2.0, 6.0), m_wall)

# ---------------------------------------------------------------- 4) lumières
def light(loc, color, intensity, radius, label):
    a = esa.spawn_actor_from_class(unreal.PointLight, unreal.Vector(*loc), unreal.Rotator(0, 0, 0))
    comp = a.get_component_by_class(unreal.LightComponent)
    comp.set_light_color(unreal.Color(color[0], color[1], color[2], 1.0))
    comp.set_editor_property('intensity', intensity)
    comp.set_editor_property('attenuation_radius', radius)
    a.set_actor_label('LIGHT_' + label)
    return a


light((0, 0, 110), (1.0, 0.78, 0.5), 800.0, 1600.0, 'LanterneLuce')
light((820, -380, 120), (1.0, 0.62, 0.3), 300.0, 900.0, 'Cristaux')
light((-1400, 0, 500), (0.35, 0.55, 1.0), 150.0, 3000.0, 'LueurBleue')
light((1300, 0, 400), (0.3, 0.8, 1.0), 250.0, 1400.0, 'SousMarin')

# cristaux (planes verticaux emissifs)
for i, (cx, cy, ry) in enumerate(((800, -380, 0), (860, -330, 40), (760, -430, 75))):
    a = esa.spawn_actor_from_class(unreal.StaticMeshActor, unreal.Vector(cx, cy, 70),
                                   unreal.Rotator(0, ry, 90))
    comp = a.static_mesh_component
    comp.set_static_mesh(PLANE)
    comp.set_material(0, m_crystal)
    a.set_actor_scale3d(unreal.Vector(1.2, 1.2, 1.0))
    a.set_actor_label('CRYSTAL_%d' % i)

# Luce (billboard pixel art face au joueur)
luce = esa.spawn_actor_from_class(unreal.StaticMeshActor, unreal.Vector(0, 0, 64), unreal.Rotator(0, 0, 90))
luce.static_mesh_component.set_static_mesh(PLANE)
luce.static_mesh_component.set_material(0, m_luce)
luce.set_actor_scale3d(unreal.Vector(1.0, 1.3, 1.0))
luce.set_actor_label('LUCE_HD2D')

# kelp + corail sur la bande sous-marine
for i, (kx, ky, ry) in enumerate(((1150, -400, 0), (1250, 300, 30), (1400, -150, 60))):
    a = esa.spawn_actor_from_class(unreal.StaticMeshActor, unreal.Vector(kx, ky, 80), unreal.Rotator(0, ry, 90))
    a.static_mesh_component.set_static_mesh(PLANE)
    a.static_mesh_component.set_material(0, m_kelp)
    a.set_actor_scale3d(unreal.Vector(0.8, 1.6, 1.0))
    a.set_actor_label('KELP_%d' % i)
for i, (kx, ky, ry) in enumerate(((1050, 150, 0), (1320, -420, 45))):
    a = esa.spawn_actor_from_class(unreal.StaticMeshActor, unreal.Vector(kx, ky, 40), unreal.Rotator(0, ry, 90))
    a.static_mesh_component.set_static_mesh(PLANE)
    a.static_mesh_component.set_material(0, m_corail)
    a.set_actor_scale3d(unreal.Vector(0.8, 0.8, 1.0))
    a.set_actor_label('CORAIL_%d' % i)

# nappes de brume
for i, (fx, fy, fz) in enumerate(((0, -300, 180), (600, 250, 260), (-700, 100, 320))):
    a = esa.spawn_actor_from_class(unreal.StaticMeshActor, unreal.Vector(fx, fy, fz), unreal.Rotator(0, 25 * i, 90))
    a.static_mesh_component.set_static_mesh(PLANE)
    a.static_mesh_component.set_material(0, m_fog)
    a.set_actor_scale3d(unreal.Vector(8.0, 8.0, 1.0))
    a.set_actor_label('FOG_%d' % i)

# ---------------------------------------------------------------- 5) ambiance
try:
    fog = esa.spawn_actor_from_class(unreal.ExponentialHeightFog, unreal.Vector(0, 0, 0), unreal.Rotator(0, 0, 0))
    fc = fog.get_component_by_class(unreal.ExponentialHeightFogComponent)
    fc.set_editor_property('fog_density', 0.06)
    fc.set_editor_property('volumetric_fog', True)
    fc.set_editor_property('volumetric_fog_scattering_distribution', 0.55)
    fog.set_actor_label('AMBIANCE_BRUME')
    log('brume volumetrique OK')
except Exception as e:
    log('brume volumetrique ignoree: ' + str(e))

try:
    ppv = esa.spawn_actor_from_class(unreal.PostProcessVolume, unreal.Vector(0, 0, 0), unreal.Rotator(0, 0, 0))
    ppv.set_editor_property('unbound', True)
    pc = ppv.get_component_by_class(unreal.PostProcessComponent)
    s = pc.get_editor_property('settings')
    s.set_editor_property('bloom_intensity', 1.4)
    s.set_editor_property('bloom_threshold', 0.7)
    s.set_editor_property('vignette_intensity', 0.5)
    pc.set_editor_property('settings', s)
    ppv.set_actor_label('AMBIANCE_HD2D')
    log('post-process HD-2D OK')
except Exception as e:
    log('post-process ignore: ' + str(e))

ps = esa.spawn_actor_from_class(unreal.PlayerStart, unreal.Vector(-1150, 250, 130), unreal.Rotator(0, 0, 0))
ps.set_actor_label('DEPART')

# ---------------------------------------------------------------- 6) sauvegarde
unreal.EditorLevelLibrary.save_current_level()
unreal.EditorLoadingAndSavingUtils.save_dirty_packages(True, True)
log('=============================================')
log('DEMO OK ! Caverne HD-2D generee et sauvegarde.')
log('Appuie sur JOUER (Play) dans la barre d outils.')
log('Vol : fleches / WASD + souris pour regarder.')
log('=============================================')
