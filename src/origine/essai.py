import sys,os;sys.path.insert(0,'/home/user/maitre-des-anneaux/src')
import bpy,numpy as np
from corps import *
from mathutils import Vector
def nettoie(): bpy.ops.wm.read_factory_settings(use_empty=True)
def maille(nom,v,f,uv=None,fuv=None,mat=None,lisse=True):
    f=np.asarray(f);k=np.unique(f);r=np.full(f.max()+1,-1);r[k]=np.arange(len(k));f=r[f];v=np.asarray(v)[k]
    me=bpy.data.meshes.new(nom);me.vertices.add(len(v));me.vertices.foreach_set('co',v.astype('f4').ravel())
    if f.shape[1]==4:
        tri=f[:,3]==f[:,0];n=np.where(tri|(f[:,3]==f[:,2]),3,4)
    else: n=np.full(len(f),f.shape[1])
    ml=np.arange(f.shape[1])[None]<n[:,None];st=np.r_[0,np.cumsum(n)[:-1]]
    me.loops.add(int(n.sum()));me.loops.foreach_set('vertex_index',f[ml].astype('i4'));me.polygons.add(len(f));me.polygons.foreach_set('loop_start',st.astype('i4'))
    if uv is not None: me.uv_layers.new(name='UV').data.foreach_set('uv',np.asarray(uv)[np.asarray(fuv)[ml]].astype('f4').ravel())
    me.update()
    if lisse: me.shade_smooth()
    if mat: me.materials.append(mat)
    o=bpy.data.objects.new(nom,me);bpy.context.scene.collection.objects.link(o);o['idx']=0;return o,k
def lampe(loc,cib,t,w,c=(1,1,1)):
    l=bpy.data.lights.new('L','AREA');l.shape='RECTANGLE';l.size,l.size_y=t;l.energy=w;l.color=c;o=bpy.data.objects.new('L',l);bpy.context.scene.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(cib)-Vector(loc)).to_track_quat('-Z','Y').to_euler();return o
def cam(loc,cib,mm):
    c=bpy.data.cameras.new('C');c.lens=mm;c.clip_start=.01;o=bpy.data.objects.new('C',c);bpy.context.scene.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(cib)-Vector(loc)).to_track_quat('-Z','Y').to_euler();bpy.context.scene.camera=o;return o
def fond(c=(.05,.05,.06)):
    w=bpy.data.worlds.new('W');bpy.context.scene.world=w;w.use_nodes=True;next(n for n in w.node_tree.nodes if n.type=='BACKGROUND').inputs[0].default_value=(*c,1)
def rend(f,x,y,sp):
    s=bpy.context.scene;bpy.ops.preferences.addon_enable(module='cycles');s.render.engine='CYCLES';s.cycles.samples=sp;s.cycles.use_denoising=True;s.cycles.max_bounces=6;s.cycles.transparent_max_bounces=24;s.render.resolution_x,s.render.resolution_y=x,y;s.view_settings.view_transform='AgX';s.render.filepath=f;bpy.ops.render.render(write_still=True)
def matiere(nom,tex=None,coul=(.5,.5,.5),rug=.5,alpha=False,sss=0,teinte=None,spec=.5):
    m=bpy.data.materials.new(nom);m.use_nodes=True;N=m.node_tree.nodes;L=m.node_tree.links;b=next(n for n in N if n.type=='BSDF_PRINCIPLED');b.inputs['Base Color'].default_value=(*coul,1);b.inputs['Roughness'].default_value=rug;b.inputs['Specular IOR Level'].default_value=spec
    if tex:
        t=N.new('ShaderNodeTexImage');t.image=bpy.data.images.load(tex,check_existing=True);o=t.outputs[0]
        if teinte:
            x=N.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;i=[q for q in x.inputs if q.type=='RGBA'];i[1].default_value=(*teinte,1);L.new(o,i[0]);o=next(q for q in x.outputs if q.type=='RGBA')
        L.new(o,b.inputs['Base Color'])
        if alpha: L.new(t.outputs[1],b.inputs['Alpha'])
    if sss: b.inputs['Subsurface Weight'].default_value=sss;b.inputs['Subsurface Radius'].default_value=(1,.35,.2);b.inputs['Subsurface Scale'].default_value=.006
    return m
