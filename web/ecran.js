// Toujours en paysage : sur un telephone tenu droit, l'image entiere pivote d'un quart de tour (et les touches avec elle)
export const E={w:innerWidth,h:innerHeight,tourne:false,bas:false};
const gros=matchMedia('(pointer:coarse)');
export function mesure(){const t=E.tourne=gros.matches&&innerHeight>innerWidth;E.w=t?innerHeight:innerWidth;E.h=t?innerWidth:innerHeight;E.bas=gros.matches&&E.h<=560;const r=document.documentElement,e=E.w<=720&&E.h>E.w;for(const[c,v]of[['tourne',t],['bas',E.bas],['etroit',e],['large',!e]])r.classList.toggle(c,v);r.style.setProperty('--vw',E.w/100+'px');r.style.setProperty('--vh',E.h/100+'px')}
export const pt=e=>E.tourne?[e.clientY,innerWidth-e.clientX]:[e.clientX,e.clientY];
// plein ecran et verrouillage quand le navigateur l'accepte ; sinon la rotation ci-dessus suffit
export async function paysage(){if(!gros.matches)return;try{const r=document.documentElement;if(!document.fullscreenElement)await(r.requestFullscreen?.({navigationUI:'hide'})??r.webkitRequestFullscreen?.());await screen.orientation?.lock?.('landscape')}catch{}}
addEventListener('resize',mesure);mesure();
