# regroupe web_mat (images des matieres et objets) en un seul fichier : [taille entete][json nom->debut,taille][donnees]
import json,struct,glob,os
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');B=os.path.join(R,'textures','mat');h={};d=b''
for f in sorted(glob.glob(B+'/**/*.webp',recursive=True)):
    x=open(f,'rb').read();h[os.path.relpath(f,B)[:-5]]=[len(d),len(x)];d+=x
j=json.dumps(h,separators=(',',':')).encode();open(os.path.join(R,'web/data/images.bin'),'wb').write(struct.pack('<I',len(j))+j+d);print(len(h),len(d)//1024,'Ko')
