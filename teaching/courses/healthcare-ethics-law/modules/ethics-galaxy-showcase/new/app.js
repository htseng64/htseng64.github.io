(() => {
const KEY='ethics-galaxy-showcase-v5';
let state={};
try{state=JSON.parse(localStorage.getItem(KEY)||'{}')||{}}catch(e){}
let storageOK=true;
function save(){try{localStorage.setItem(KEY,JSON.stringify(state))}catch(e){storageOK=false}}
const $=(s,r=document)=>r.querySelector(s);
const $$=(s,r=document)=>[...r.querySelectorAll(s)];
function refresh(){
  $$('[data-progress-unit]').forEach(e=>{
    const n=Number(e.dataset.progressUnit);let count=0;for(let i=1;i<=5;i++){if(state['u'+n+'-p'+i]?.complete)count++}
    e.textContent=count+' / 5 階段完成';const bar=e.parentElement.querySelector('.progress span');if(bar)bar.style.width=count/5*100+'%';
  });
  let all=0; for(let n=1;n<=6;n++)for(let i=1;i<=5;i++)if(state['u'+n+'-p'+i]?.complete)all++;
  $$('[data-total-progress]').forEach(e=>{e.textContent=all+' / 30 階段完成';let p=e.parentElement.querySelector('.progress span');if(p)p.style.width=all/30*100+'%'});
  $$('[data-phase-link]').forEach(e=>e.classList.toggle('done',!!state[e.dataset.phaseLink]?.complete));
}
function handleQuiz(el){
 const key=el.dataset.key;const record=state[key]||{}; const choices=$$('input[type=radio]',el);const fb=$('.feedback',el);
 const textarea=$('textarea',el); const status=$('.status',el);const submit=$('[data-submit]',el);
 const options=JSON.parse(el.dataset.feedback);
 const isLesson=el.dataset.type==='lesson';
 let selection=Number.isInteger(record.choice)?record.choice:null;
 if(selection!==null&&choices[selection])choices[selection].checked=true;
 if(textarea)textarea.value=record.note||'';
 function show(index){fb.hidden=false;fb.textContent=(isLesson?(index===Number(el.dataset.answer)?'答對了：':'再想一想：'):'觀點回饋：')+(options[index]||options[0]);}
 if(selection!==null)show(selection);
 if(status&&record.complete)status.textContent='已完成，可繼續修訂。';
 choices.forEach((c,i)=>c.addEventListener('change',()=>{selection=i;show(i);
   state[key]=Object.assign({},state[key],{choice:i});
   if(!isLesson)state[key].complete=false;else state[key].complete=i===Number(el.dataset.answer);
   save();if(status)status.textContent='已選擇，請填寫反思後儲存。';refresh();
 }));
 if(textarea)textarea.addEventListener('input',()=>{state[key]=Object.assign({},state[key],{note:textarea.value,complete:false});save();if(status)status.textContent=storageOK?'草稿已儲存，完成後請確認。':'目前僅保留於此頁，請下載紀錄。';refresh()});
 if(submit)submit.addEventListener('click',()=>{
   if(selection===null){status.textContent='請先選擇觀點。';return;}
   if(!textarea.value.trim()){status.textContent='請填寫你的反思。';textarea.focus();return;}
   state[key]={choice:selection,note:textarea.value.trim(),complete:true};save();status.textContent=storageOK?'✓ 已完成並儲存於此瀏覽器。':'✓ 已完成，僅保留於目前頁面。請匯出。';refresh();
 });
}
function exportState(){const records={};Object.entries(state).forEach(([k,v])=>{if(k.startsWith('u'))records[k]=v});const blob=new Blob([JSON.stringify({schema:'ethics-galaxy-showcase-v5',exportedAt:new Date().toISOString(),records},null,2)],{type:'application/json'});const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='ethics-galaxy-learning-log.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1000)}
function init(){
 $$('[data-key]').forEach(el=>{if(!el.dataset.bound){el.dataset.bound='1';handleQuiz(el)}});
 $$('[data-video]').forEach(b=>{if(b.dataset.bound)return;b.dataset.bound='1';b.onclick=()=>{const p=b.closest('.player');const f=document.createElement('iframe');f.src='https://www.youtube-nocookie.com/embed/'+b.dataset.video+'?autoplay=1&rel=0';f.title=b.dataset.title||'YouTube 影片';f.allow='accelerometer; autoplay; encrypted-media; gyroscope; picture-in-picture; web-share';f.allowFullscreen=true;f.referrerPolicy='strict-origin-when-cross-origin';p.replaceChildren(f)}});
 $$('[data-export]').forEach(b=>b.onclick=exportState);
 $$('[data-reset]').forEach(b=>b.onclick=()=>{if(confirm('確定清除本裝置所有微教學進度及反思？此動作無法復原。')){state={};save();location.reload()}});
 $$('[data-print]').forEach(b=>b.onclick=()=>window.print());
 refresh();
}
window.MicroCourse={init,refresh};init();
})();
