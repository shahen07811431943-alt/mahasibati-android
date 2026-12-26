import bpy, math, os
from mathutils import Vector
# Prompt-driven starter scene: traditional Iraqi countryside house exterior.
# Blender headless script creates editable geometry and a PNG render.
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
def mat(name,color,rough=0.85):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.roughness=rough; m.use_nodes=True; bs=m.node_tree.nodes.get("Principled BSDF"); bs.inputs["Base Color"].default_value=(*color,1); bs.inputs["Roughness"].default_value=rough; return m
mud=mat("Sun baked clay",(0.66,0.43,0.27)); cream=mat("Lime plaster",(0.83,0.72,0.56)); roof=mat("Palm timber",(0.27,0.16,0.08)); dark=mat("Door wood",(0.20,0.11,0.055)); glass=mat("Deep window",(0.12,0.22,0.25),.3); sand=mat("Desert earth",(0.68,0.55,0.38)); stone=mat("Stone",(0.44,0.39,0.31)); green=mat("Palm leaves",(0.16,0.31,0.12))
def cube(name,loc,scale,ma,bev=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=bpy.context.object; o.name=name; o.dimensions=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma)
 if bev: mod=o.modifiers.new("Soft worn edges","BEVEL"); mod.width=bev; mod.segments=2; o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
 return o
def cyl(name,loc,r,depth,ma):
 bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=r,depth=depth,location=loc); o=bpy.context.object; o.name=name; o.data.materials.append(ma); return o
def roofbeam(name,a,b,width,ma):
 mid=(Vector(a)+Vector(b))/2; d=Vector(b)-Vector(a); o=cube(name,mid,(width,width,d.length),ma,.03); o.rotation_mode='QUATERNION'; o.rotation_quaternion=d.to_track_quat('Z','Y')
# ground and house body
cube("Ground",(0,0,-.18),(18,18,.35),sand)
cube("House main adobe body",(0,0,1.5),(6,4.8,3),mud,.08)
# flat parapet + traditional roof edge
roof_slab=cube("Roof slab",(0,0,3.08),(6.35,5.05,.22),roof,.04); roof_slab.hide_render=True # cutaway render exposes fully furnished interior
for x in [-2.9,-1.9,-.9,.1,1.1,2.1,2.9]: cube("Roof timber end",(x,-2.43,3.13),(.12,.32,.18),dark)
# front door and windows (front is y=-)
cube("Main door frame",(-.1,-2.43,1.15),(1.25,.12,2.25),cream,.04)
cube("Wooden entrance door",(-.1,-2.51,1.08),(1.02,.08,2.05),dark,.04)
cyl("Door handle",(.32,-2.57,1.1),.055,.06,roof)
for x in [-2.05,1.8]:
 cube("Window inset",(x,-2.44,1.75),(1.05,.12,1.0),cream,.04)
 cube("Window dark opening",(x,-2.51,1.75),(.82,.07,.76),glass,.02)
 cube("Window vertical shutter",(x-.46,-2.53,1.75),(.12,.1,.9),dark,.02)
 cube("Window vertical shutter",(x+.46,-2.53,1.75),(.12,.1,.9),dark,.02)
 cube("Window sill",(x,-2.58,1.25),(1.18,.25,.12),stone,.03)
# side small window
cube("Side window trim",(3.04,.4,1.8),(.12,1.1,.9),cream,.03); cube("Side window",(3.11,.4,1.8),(.07,.78,.62),glass,.02)
# perimeter courtyard low wall and gate
for loc,sc in [((0,-5.3,.45),(9.8,.25,.9)),((-4.8,-2.5,.45),(.25,5.8,.9)),((4.8,-2.5,.45),(.25,5.8,.9)),((0,.4,.45),(9.8,.25,.9))]: cube("Low courtyard wall",loc,sc,stone,.04)
cube("Courtyard gate",(0,-5.3,.45),(1.7,.3,.9),dark,.03)
# water jar
bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.42,location=(2.9,-3.7,.42)); bpy.context.object.name="Clay water jar"; bpy.context.object.scale=(.8,.8,1.2); bpy.context.object.data.materials.append(mud)
# palm trunk and stylized leaves
cyl("Date palm trunk",(5.7,1.7,2.2),.22,4.4,roof)
for i in range(9):
 ang=i*math.tau/9; a=(5.7,1.7,4.1); b=(5.7+math.cos(ang)*1.8,1.7+math.sin(ang)*1.8,3.65)
 roofbeam("Palm frond",a,b,.12,green)
# scattered stones
for x,y in [(-3.8,-4.1),(3.8,-4.4),(-3.4,1.4),(4.1,2.8)]:
 cube("Courtyard paving stone",(x,y,.03),(.65,.5,.12),stone,.06)

# Full interior cutaway: floor, rooms, furniture and architectural details
floor=mat("Interior polished earth",(0.72,0.61,0.47)); wall=mat("Interior plaster",(0.88,0.79,0.65)); rug=mat("Woven red rug",(0.52,0.16,0.09)); linen=mat("Cotton linen",(0.82,0.76,0.62)); blue=mat("Ceramic blue",(0.12,0.35,0.48)); wood=mat("Furniture walnut",(0.34,0.20,0.11))
cube("Interior floor",(0,0,.08),(5.8,4.6,.18),floor)
# two bedrooms at rear, living room at front, kitchen and wash area side
cube("Bedroom partition left",(-1.55,.65,1.45),(.12,2.5,2.7),wall)
cube("Bedroom partition right",(1.45,.65,1.45),(.12,2.5,2.7),wall)
cube("Rear room divider",(0,1.65,1.35),(2.9,.12,2.5),wall)
# bedroom beds with mattress, pillow and headboard
for x,y in [(-2.25,1.15),(2.15,1.15)]:
 cube("Wood bed frame",(x,y,.42),(1.25,1.9,.38),wood,.08)
 cube("Bed mattress",(x,y,.66),(1.18,1.78,.22),linen,.08)
 cube("Bed pillow",(x,y-.62,.82),(.72,.38,.16),cream,.08)
 cube("Bed headboard",(x,y+.9,.85),(1.3,.12,.9),wood,.05)
# central living room seating and coffee table
for x in [-1.0,1.0]:
 cube("Traditional low sofa",(x,-1.15,.48),(1.55,.62,.55),wood,.1)
 cube("Sofa cushions",(x,-1.15,.78),(1.42,.52,.16),linen,.08)
 for dx in [-.48,.48]: cube("Decorative cushion",(x+dx,-1.12,.9),(.32,.28,.25),rug,.06)
cube("Living room woven carpet",(0,-1.0,.2),(2.9,1.8,.04),rug,.02)
cube("Tea table",(0,-.15,.48),(1.15,.72,.16),wood,.06)
# kitchen counters, stove, shelves and pottery
cube("Kitchen counter",(2.25,-.65,.72),(1.15,1.55,.18),stone,.04)
cube("Kitchen base cabinet",(2.25,-.65,.4),(1.05,1.45,.55),wood,.04)
cube("Cooktop",(2.25,-.6,.84),(.68,.65,.06),dark,.03)
for x in [2.05,2.42]:
 cyl("Cooker burner",(x,-.55,.89),.12,.04,stone)
cube("Kitchen wall shelf",(2.35,.55,2.2),(1.0,.22,.12),wood,.04)
for x in [2.0,2.3,2.6]:
 cyl("Clay kitchen pot",(x,.52,2.38),.12,.22,mud)
# bathroom corner, basin, water pot
cube("Washroom divider",(-2.65,-.55,1.1),(.12,1.5,2.0),wall)
cube("Wash basin stand",(-2.15,-1.5,.55),(.75,.55,.85),wood,.05)
bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,radius=.3,location=(-2.15,-1.5,1.02)); bpy.context.object.name="Wash basin"; bpy.context.object.scale=(1.2,1,.35); bpy.context.object.data.materials.append(blue)
# interior doors and decorative wall niches
for x,y in [(-1.55,-.15),(1.45,-.15),(0,1.65)]:
 cube("Room doorway lintel",(x,y,2.35),(.82,.16,.16),wood,.03)
# ceiling support beams visible in cutaway
for y in [-1.8,-.8,.2,1.2,2.0]: cube("Exposed ceiling timber",(0,y,2.95),(5.8,.12,.12),roof,.03)
# exterior path, flower pots, shrubs and garden details
for x in [-3.6,-2.8,2.8,3.6]:
 cyl("Terracotta garden pot",(x,-4.2,.25),.28,.5,mud)
 bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,radius=.3,location=(x,-4.2,.58)); bpy.context.object.name="Garden shrub"; bpy.context.object.scale=(1,1,.75); bpy.context.object.data.materials.append(green)
cube("Front stone walkway",(0,-6.3,.0),(2.2,2.1,.12),stone,.04)
# architectural facade accents and wall texture blocks
for z in [.35,.55]:
 cube("Facade decorative band",(0,-2.43,z),(5.9,.08,.08),cream,.02)
for x in [-2.6,-1.4,1.1,2.6]:
 cube("Facade adobe detail",(x,-2.45,2.7),(.18,.08,.45),cream,.02)

# lighting/world/camera
world=bpy.context.scene.world; world.color=(.25,.25,.25)
bpy.ops.object.light_add(type='SUN',location=( -5,-7,10)); sun=bpy.context.object; sun.data.energy=2.0; sun.rotation_euler=(math.radians(25),math.radians(-25),math.radians(-30))
bpy.ops.object.camera_add(location=(10,-13,9)); cam=bpy.context.object; direction=Vector((0,0,1.4))-cam.location; cam.rotation_euler=direction.to_track_quat('-Z','Y').to_euler(); cam.data.lens=48; bpy.context.scene.camera=cam
scene=bpy.context.scene; scene.render.engine='BLENDER_EEVEE'; scene.render.resolution_x=1400; scene.render.resolution_y=1000; scene.render.resolution_percentage=100
scene.world.color=(.48,.48,.48); scene.view_settings.view_transform='AgX'
out=os.environ.get("OUTPUT_DIR","output"); os.makedirs(out,exist_ok=True)
scene.render.image_settings.file_format='PNG'; scene.render.filepath=os.path.join(out,"iraqi_house_render.png")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,"iraqi_house.blend")); bpy.ops.render.render(write_still=True)
