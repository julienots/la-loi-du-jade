# reglages d'import : ASTC/ETC2 pour tout, tableaux de matieres decoupes en 16 couches
import os,sys
T='/home/user/jade-godot/tex/'
def tex(n,mode=2,normal=0,hq=False,mip=True,rough=0,slices=None,alpha=1):
    if slices:
        t=f'''[remap]\nimporter="2d_array_texture"\ntype="CompressedTexture2DArray"\n[params]\ncompress/mode=2\ncompress/high_quality=false\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/channel_pack=0\nmipmaps/generate=true\nmipmaps/limit=-1\nslices/horizontal={slices[0]}\nslices/vertical={slices[1]}\n'''
    else:
        t=f'''[remap]\nimporter="texture"\ntype="CompressedTexture2D"\n[params]\ncompress/mode={mode}\ncompress/high_quality={'true' if hq else 'false'}\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/normal_map={normal}\ncompress/channel_pack=0\nmipmaps/generate={'true' if mip else 'false'}\nmipmaps/limit=-1\nroughness/mode=0\nroughness/src_normal=""\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\nprocess/normal_map_invert_y=false\nprocess/hdr_as_srgb=false\nprocess/hdr_clamp_exposure=false\nprocess/size_limit=0\ndetect_3d/compress_to=0\n'''
    open(T+n+'.png.import','w').write(t)
for f in os.listdir(T):
    if not f.endswith('.png') or (os.path.exists(T+f+'.import') and 'force' not in sys.argv):continue
    n=f[:-4]
    if n in('val_c','val_n'):tex(n,slices=(4,4))
    elif n in('mat_c','mat_n'):tex(n,slices=(4,3))
    elif n in('obj_c','obj_n'):tex(n,slices=(6,5))
    elif n.startswith('coffre_br'):tex(n,normal=0)
    elif n in("val_a","val_b","courant","teinte","zones"):tex(n,mode=0,mip=False)
    elif n in('ton','ton_nuit'):pass
    elif n in('bruit','nuages','rides'):tex(n,mode=0)
    elif n in('peau_n','brocart_n','toile_n','anneaux_n'):tex(n,normal=1,hq=True)
    elif n=='plan':tex(n,mode=1,mip=False)
    else:tex(n,hq=n in('feuillage','duan_peau','anneaux_c','anneaux_d','poils'))
