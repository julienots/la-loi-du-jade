# Les voix : synthese libre hors ligne (Supertonic 3), plusieurs prises, la meilleure est choisie par relecture automatique, puis hauteur, timbre et niveau
# python voix.py <dossier modeles> <dossier travail> <part> <parts>   puis   python voix.py <...> <...> fin <web/data>
import sys,os,json,re,hashlib,subprocess,struct,difflib,unicodedata,numpy as np
M,O,A=sys.argv[1:4];W=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'web')
# voix : timbre, debit, hauteur+formants (1 = tel quel), grave en plus
V={'Duan':(6,.90,.985),'Lan':(4,.90,1.03),'Cahier de Lan':(4,.86,1.03),'Mei':(1,.88,1.15),'Kai':(8,.98,1.10),'Gao':(7,.90,.955),'Vieux Shen':(9,.80,1.0),'Broc':(5,1.02,.93),'Mâchefer':(9,.95,.90),'La Dîme':(8,.95,.97),'Le comptable':(5,1.08,1.04),'Le Chimiste':(7,1.04,1.05),'Marchande':(3,.95,.98),'Marchand':(9,.92,1.05),'Villageoise':(0,.90,1.02),'Villageois':(9,.88,1.03)}
HM=[(5,1.05,.97),(7,1.06,1.0),(8,1.05,.98)];CROCS=[(5,1.12,.96),(7,1.12,1.02),(8,1.12,.95),(9,1.10,1.0)]
# repliques qu'il faut dire autrement
R={'Lan… Lan. Pardon. Il en reste dehors, dans la cour…':.92,'Je sais.':.78,'Je te le promets.':.82,'Pardonne-moi.':.78,'Elle dort ?':.82,'Lan…':.75,'Tu promets ?':.84,'On marche.':.82,'Oui.':.82,'RENTRE':1,'Papa ?':.86,'Tu rentres ?':.86,'Apprends-moi.':.82,'Mei. Attends-moi.':.84,'Monsieur Duan ! Les Crocs Noirs ! Ils sont chez vous ! Courez !':1.12}
def repliques():
    s=open(W+'/histoire.js').read()+open(W+'/vie.js').read();C=dict(D='Duan',K='Kai',L='Lan',L_='Lan',M='Mei',G='Gao',HM='Homme de main');L=[]
    for m in re.finditer(r"(?:J\.dit\(|\[)(?:'([^']+)'|\b(D|K|L|L_|M|G|HM)),'((?:[^'\\]|\\.)+)'",s):
        n=m[1] or C[m[2]]
        if n in V or n in('Homme de main','Crocs'):L.append((n,m[3]))
    for m in re.finditer(r"\[G,ph===1\?'([^']+)':'([^']+)'",s):L+=[('Gao',m[1]),('Gao',m[2])]
    for m in re.finditer(r",[01],'([A-ZÀ-Ý][^']{40,})'\]",s):L.append(('Cahier de Lan',m[1]))
    L.append(('Rire','<laugh> Hi hi hi !'));L.append(('Rire','<laugh>'));return list(dict.fromkeys(L))
cle=lambda n,t:hashlib.md5((n+'|'+t).encode()).hexdigest()[:12]
# lire comme on parle : chiffres en lettres, points de suspension en souffle
def dire(t):return t.replace('« ','').replace(' »','').replace('’',"'").replace('Terminé','Terminé')
def nu(t):t=unicodedata.normalize('NFD',t.lower().replace('œ','oe').replace('’',"'"));return ' '.join(re.sub(r"[^a-z ]",' ',''.join(c for c in t if not unicodedata.combining(c))).split())
def coupe(x,sr):
    n=int(.01*sr);e=np.sqrt(np.array([(x[i:i+n]**2).mean() for i in range(0,len(x)-n,n)]));k=np.where(e>max(.004,e.max()*.018))[0]
    if not len(k):return x
    a=max(0,k[0]*n-int(.05*sr));b=min(len(x),k[-1]*n+int(.14*sr));y=x[a:b].copy();f=int(.02*sr);y[:f]*=np.linspace(0,1,f);y[-f*3:]*=np.linspace(1,0,f*3);return y
if A!='fin':
    import sherpa_onnx as so,soundfile as sf
    P,N=int(A),int(sys.argv[4]);D=M+'/voix/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/';w=M+'/asr/w/sherpa-onnx-whisper-small/small-'
    T=so.OfflineTts(so.OfflineTtsConfig(model=so.OfflineTtsModelConfig(supertonic=so.OfflineTtsSupertonicModelConfig(duration_predictor=D+'duration_predictor.int8.onnx',text_encoder=D+'text_encoder.int8.onnx',vector_estimator=D+'vector_estimator.int8.onnx',vocoder=D+'vocoder.int8.onnx',tts_json=D+'tts.json',unicode_indexer=D+'unicode_indexer.bin',voice_style=D+'voice.bin'),num_threads=2)))
    E=so.OfflineRecognizer.from_whisper(encoder=w+'encoder.int8.onnx',decoder=w+'decoder.int8.onnx',tokens=w+'tokens.txt',language='fr',task='transcribe',num_threads=2)
    os.makedirs(O,exist_ok=True)
    for i,(n,t) in enumerate(repliques()):
        k=cle(n,t);f=f'{O}/{k}.wav'
        if i%N!=P or os.path.exists(f):continue
        h=int(k[:4],16);sid,v,p=(1,1.0,1.15) if n=='Rire' else HM[h%3] if n=='Homme de main' else CROCS[h%4] if n=='Crocs' else V[n];v=R.get(t,v)
        mieux=(-1,);
        for e in range(4):
            g=so.GenerationConfig();g.sid=sid;g.speed=v/p*(1,.97,1.03,.94)[e];g.num_steps=20;g.extra={'lang':'fr'};a=T.generate(dire(t),g);x=coupe(np.array(a.samples,np.float32),a.sample_rate)
            if n=='Rire':mieux=(1,x,'');break
            z=np.interp(np.arange(0,len(x),a.sample_rate/16000),np.arange(len(x)),x).astype(np.float32);s=E.create_stream();s.accept_waveform(16000,np.concatenate([np.zeros(8000,np.float32),z,np.zeros(8000,np.float32)]));E.decode_stream(s);q=difflib.SequenceMatcher(None,nu(t),nu(s.result.text)).ratio()
            if q>mieux[0]:mieux=(q,x,s.result.text)
            if q>.97 and e>=0:break
        q,x,lu=mieux;sf.write(f,x,a.sample_rate);json.dump(dict(n=n,t=t,q=q,lu=lu,p=p),open(f'{O}/{k}.json','w'),ensure_ascii=False);print(f'{q:.2f} {n} | {t} | {lu if q<.97 else ""}',flush=True)
else:
    S=sys.argv[4];b=bytearray();H={};bas=[]
    from concurrent.futures import ThreadPoolExecutor
    def un(r):
        n,t=r;k=cle(n,t);j=json.load(open(f'{O}/{k}.json'));p=j['p'];gr={'Duan':3.0,'Gao':3.5,'Mâchefer':3,'Vieux Shen':1}.get(n,0);f=f"asetrate={int(44100*p)},aresample=44100,highpass=f={150 if n in('Mei','Rire') else 65},"+(f"bass=g={gr}:f=130:w=0.7," if gr else '')+"equalizer=f=3200:t=q:w=1:g=1.5,deesser=i=0.35,acompressor=threshold=-22dB:ratio=2.6:attack=6:release=120:makeup=2,loudnorm=I=-17:TP=-1.5:LRA=9,aresample=44100"
        m=subprocess.run(['ffmpeg','-v','error','-i',f'{O}/{k}.wav','-af',f,'-ac','1','-c:a','libmp3lame','-b:a','72k','-f','mp3','-write_xing','0','-id3v2_version','0','-'],capture_output=True);assert m.returncode==0,m.stderr;import soundfile as sf;return n,t,m.stdout,sf.info(f'{O}/{k}.wav').duration/p,j
    with ThreadPoolExecutor(4) as P:
        for n,t,m,d,j in P.map(un,repliques()):H[n+'|'+t]=[len(b),len(m),round(d,2)];b+=m;j['q']<.9 and bas.append((round(j['q'],2),n,t,j['lu']))
    j=json.dumps(H,ensure_ascii=False,separators=(',',':')).encode();j+=b' '*(-len(j)%4);open(S+'/voix.bin','wb').write(struct.pack('<I',len(j))+j+b);print(len(H),'repliques',len(b)//1024,'Ko',round(sum(v[2] for v in H.values())),'s');[print(x) for x in sorted(bas)]
