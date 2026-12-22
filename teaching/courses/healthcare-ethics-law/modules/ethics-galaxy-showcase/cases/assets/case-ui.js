(function(){
"use strict";
const cfg=CASE_CONFIG, $=id=>document.getElementById(id);
const offline=!!cfg.embedded, stage=$('stage-container'), intro=$('case-intro'), mediaImage=$('scene-image'), introImage=$('intro-image'), video=$('intro-video');
let phase=0,isStarted=false, currentMediaPhase=0, photoCounter=0, imageModalFrom=null;
const prefix=cfg.assetBase;
function assetCandidates(n){const base=prefix+'/scene-'+String(n).padStart(2,'0');return offline?(cfg.embeddedMedia[n]?[cfg.embeddedMedia[n]]:[]):[base+'.webp',base+'.png',base+'.jpg']}
function introCandidates(){return offline?(cfg.embeddedMedia[1]?[cfg.embeddedMedia[1]]:[]):[prefix+'/intro.webp',prefix+'/intro.png',prefix+'/intro.jpg',...assetCandidates(1)]}
function imageLoader(el,urls,onLoad,onMissing){
 const version=String(++photoCounter);el.dataset.req=version;
 const next=()=>{
  if(el.dataset.req!==version)return;
  if(!urls.length){el.hidden=true;el.removeAttribute('src');onMissing();return}
  el.onload=()=>{if(el.dataset.req!==version)return;el.hidden=false;onLoad()};
  el.onerror=()=>{if(el.dataset.req!==version)return;next()};
  el.src=urls.shift();
 };el.hidden=true;next();
}
function initIntro(){
 const fall=$('intro-fallback'),cap=$('intro-caption');
 if(cfg.video){
  video.src=offline?cfg.videoData:prefix+'/intro.mp4';
  if(offline&&cfg.embeddedMedia[1])video.poster=cfg.embeddedMedia[1];
  else if(!offline&&cfg.n===4)video.poster=prefix+'/video-poster.jpg';
  video.hidden=false;fall.hidden=true;
  video.addEventListener('error',()=>{video.hidden=true;imageLoader(introImage,introCandidates(),()=>{fall.hidden=true;cap.textContent='影片暫不可用，改以情境圖導入。'},()=>{fall.hidden=false;cap.textContent='可直接閱讀情境並開始案例。'})});
  cap.textContent=cfg.n===4?'8 秒情境影片（含處理結果預覽），自行選擇播放或直接開始。':'情境導入影片（可選擇播放或直接開始）。';
 }else{
  // Optional video for any case: never reference a missing video by default.
  imageLoader(introImage,introCandidates(),()=>{fall.hidden=true;cap.textContent=cfg.coverCaption||'AI 生成臨床情境示意，非實際病人照片。'},()=>{fall.hidden=false;cap.textContent='閱讀情境導讀後開始互動；圖片可於備課時補入。'});
 }
}
function updateProgress(n){
 phase=n;
 document.querySelectorAll('#phase-track span').forEach((x,i)=>{
 const step=i+1;x.classList.toggle('current',step===n);x.classList.toggle('done',step<n);
 if(step===n)x.setAttribute('aria-current','step');else x.removeAttribute('aria-current');
 });
 $('reflection-panel').hidden=n!==4;
}
function updateMedia(n){
 if(currentMediaPhase===n)return;currentMediaPhase=n;
 const frame=$('scene-image-frame'),caption=$('scene-caption');
 $('scene-observation').textContent=cfg.observations[n-1];
 $('scene-observation').hidden=true;$('observe-btn').textContent='觀察提示';
 frame.classList.add('is-empty');$('zoom-btn').hidden=true;
 caption.textContent='閱讀本段情境，點「觀察提示」引導思考。';
 imageLoader(mediaImage,assetCandidates(n),()=>{
  frame.classList.remove('is-empty');$('zoom-btn').hidden=false;
  caption.textContent=cfg.n===4&&n===1?'影片情境截圖（示意）':'AI 情境圖（示意）';
 },()=>{frame.classList.add('is-empty');$('zoom-btn').hidden=true;caption.textContent='閱讀本段情境，點「觀察提示」引導思考。'});
}
const originalRender=renderScene;
renderScene=function(sceneId){
 const s=scenes[sceneId]; if(!s)return;
 if(s.segment){
   const m=s.segment.match(/Segment\s*(\d+)/i);let n=m?Number(m[1]):phase||1;
   updateProgress(n);updateMedia(n);
 }
 originalRender(sceneId);
 if(s.next_scene==="case_complete"&&controls.lastElementChild)controls.lastElementChild.textContent="完成案例 →";
 if(s.next_scene==="case_complete"&&controls.lastElementChild)controls.lastElementChild.textContent="完成案例 →";
 if(s.next_scene==="case_complete"&&controls.lastElementChild)controls.lastElementChild.textContent="完成案例 →";
 if(s.next_scene==="case_complete"&&controls.lastElementChild)controls.lastElementChild.textContent="完成案例 →";
 if(phase===4) $('reflection-panel').hidden=false;
};
function showIntro(){
 if(video&&!video.hidden)video.pause();
 intro.hidden=false;stage.hidden=true;$('back-intro').hidden=true;
 $('start-case').textContent=isStarted?'繼續案例 →':'開始案例 →';
 intro.scrollTop=0;
}
function start(){
 if(video&&!video.hidden)video.pause();
 intro.hidden=true;stage.hidden=false;$('back-intro').hidden=false;
 if(!isStarted){isStarted=true;renderScene('start')}
}
$('start-case').onclick=start;$('back-intro').onclick=showIntro;
$('fullscreen-btn').onclick=async()=>{
 try{if(document.fullscreenElement)await document.exitFullscreen();else await document.documentElement.requestFullscreen();}
 catch(e){$('fullscreen-btn').textContent='請按 F11 全螢幕';}
};
document.addEventListener('fullscreenchange',()=>$('fullscreen-btn').textContent=document.fullscreenElement?'退出全螢幕':'全螢幕');
$('vocab-open').onclick=toggleVocab;
$('observe-btn').onclick=()=>{const x=$('scene-observation');x.hidden=!x.hidden;$('observe-btn').textContent=x.hidden?'觀察提示':'收起提示'};
$('zoom-btn').onclick=()=>{if(mediaImage.hidden)return;imageModalFrom=$('zoom-btn');$('large-image').src=mediaImage.src;$('image-modal').hidden=false;$('close-image').focus()};
function closeZoom(){$('image-modal').hidden=true;imageModalFrom?.focus()}
$('close-image').onclick=closeZoom;$('image-modal').onclick=e=>{if(e.target===$('image-modal'))closeZoom()};
document.addEventListener('keydown',e=>{if(e.key==='Escape'){if(!$('image-modal').hidden){e.preventDefault();closeZoom()}else if($('vocab-modal').style.display==='flex'){toggleVocab()}}});
function reflectText(){
 const prompts=['我觀察到的倫理衝突','我的判斷依據','我會如何回應，以及下一次要改進什麼'];
 return ['案例 '+cfg.n+'｜'+cfg.title,...prompts.map((p,i)=>p+'：\n'+$('reflect-'+(i+1)).value.trim())].join('\n\n');
}
$('copy-reflection').onclick=async()=>{
 const status=$('reflection-status'),text=reflectText();
 try{await navigator.clipboard.writeText(text);status.textContent='已複製反思，可貼至 TronClass。'}
 catch{let box=$('reflection-export-text');box.value=text;box.hidden=false;box.focus();box.select();status.textContent='請按 Ctrl+C 複製已選取的文字。'}
};
$('export-reflection').onclick=()=>{
 const blob=new Blob([reflectText()],{type:'text/plain;charset=utf-8'}),url=URL.createObjectURL(blob),a=document.createElement('a');
 a.href=url;a.download='case-'+String(cfg.n).padStart(2,'0')+'-reflection.txt';document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),3000);
 $('reflection-status').textContent='已建立反思文字檔。';
};
if(offline)$('back-index').onclick=e=>{e.preventDefault();parent.postMessage({type:'CASE_EXIT'},'*')};
initIntro();showIntro();
})();
