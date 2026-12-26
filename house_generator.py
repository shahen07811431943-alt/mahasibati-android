import bpy, math, os
from mathutils import Vector
# Prompt-driven starter scene: traditional Iraqi countryside house exterior.
# Blender headless script creates editable geometry and a PNG render.
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
def mat(name,color,rough=0.85):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.roughness=rough; return m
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
cube("Roof slab",(0,0,3.08),(6.35,5.05,.22),roof,.04)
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
# lighting/world/camera
world=bpy.context.scene.world; world.color=(.25,.25,.25)
bpy.ops.object.light_add(type='SUN',location=( -5,-7,10)); sun=bpy.context.object; sun.data.energy=2.0; sun.rotation_euler=(math.radians(25),math.radians(-25),math.radians(-30))
bpy.ops.object.camera_add(location=(10,-13,9)); cam=bpy.context.object; direction=Vector((0,0,1.4))-cam.location; cam.rotation_euler=direction.to_track_quat('-Z','Y').to_euler(); cam.data.lens=48; bpy.context.scene.camera=cam
scene=bpy.context.scene; scene.render.engine='BLENDER_EEVEE_NEXT'; scene.render.resolution_x=1400; scene.render.resolution_y=1000; scene.render.resolution_percentage=100
scene.world.color=(.48,.48,.48); scene.view_settings.view_transform='AgX'
out=os.environ.get("OUTPUT_DIR","output"); os.makedirs(out,exist_ok=True)
scene.render.image_settings.file_format='PNG'; scene.render.filepath=os.path.join(out,"iraqi_house_render.png")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,"iraqi_house.blend")); bpy.ops.render.render(write_still=True)
