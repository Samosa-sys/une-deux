"""Le dé : un cube crème aux bords ronds. Les faces rouges et vertes sont posées par le jeu."""
import bpy, sys
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.name = 'de'
b = o.modifiers.new('b', 'BEVEL'); b.width = .13; b.segments = 5; bpy.ops.object.modifier_apply(modifier='b'); bpy.ops.object.shade_smooth()
m = bpy.data.materials.new('creme'); m.use_nodes = True; p = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value = (.95, .88, .74, 1); p.inputs['Roughness'].default_value = .35; o.data.materials.append(m)
bpy.ops.export_scene.gltf(filepath=sys.argv[-1], export_format='GLB', export_apply=True); print('OK de')
