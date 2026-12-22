(() => {
const KEY='ethics-galaxy-showcase-v5';
let state={};
try{state=JSON.parse(localStorage.getItem(KEY)||'{}')||{}}catch(e){}
let storageOK=true;
function save(){try{localStorage.setItem(KEY,JSON.stringify(state))}catch(e){storageOK=false}}
const $=(s,r=document)=>r.querySelector(s);
const $$=(s,r=document)=>[...r.querySelectorAll(s)];
function prefixCount(u){let n=0;for(let i=1;i<=5;i++){if(state['u'+u+'-p'+i]?.complete)n++;else break}return n}
function canComplete(key){const m=/^u(\d+)-p(\d+)$/.exec(key);return !m||prefixCount(Number(m[1]))>=Number(m[2])-1}
const badges=['倫理導航員','自主星守護者／自主之盾','正義天秤','善終守護者／慈悲護盾','預警守護者／守密之盾','生命週期單元完成'];
function refreshUnlock(){
 $$('[data-unlock-unit]').forEach(el=>{let u=Number(el.dataset.unlockUnit),count=prefixCount(u);$$('[data-hex]',el).forEach(x=>{let i=Number(x.dataset.hex);x.classList.toggle('done',i<=count);x.classList.toggle('current',i===count+1);$('span',x).textContent=i<=count?'已解鎖':i===count+1?'可完成':'尚鎖定'});$('[data-unlock-status]',el).textContent=count===5?(u===1?'★ SYSTEM UNLOCKED: DUTY-1785 ★':'★ 5/5 單元完成：'+badges[u-1]):'★ Progress: '+count+'/5 Modules Complete.';$('[data-unlock-message]',el).textContent=count===5?(u===1?'DUTY-1785：康德《道德形上學基礎》出版年份，象徵責任。請匯出紀錄供教師核驗。':'完成五項任務與反思；請匯出紀錄供教師核驗。本版未設定其他單元專屬密碼。'):'完成前一階段後，可確認下一階段。尚未解鎖 M'+(count+1)+'–M5；可先閱讀教材。'});
 $$('[data-stage-status]').forEach(e=>{const m=/^u(\d+)-p(\d+)$/.exec(e.dataset.stageStatus);if(!m)return;let count=prefixCount(Number(m[1])),i=Number(m[2]);e.classList.toggle('done',count>=i);e.textContent='Progress: '+count+'/5 · '+(count>=i?'M'+i+' 已解鎖':i===count+1?'完成本關選擇與反思後解鎖':'請先完成前一關')});
 $$('[data-key][data-type="stage"]').forEach(el=>{let b=$('[data-submit]',el);if(b){b.disabled=!canComplete(el.dataset.key);b.title=b.disabled?'請先完成前一階段':''}});
}

function refresh(){
  $$('[data-progress-unit]').forEach(e=>{
    const n=Number(e.dataset.progressUnit);let count=prefixCount(n)
    e.textContent=count+' / 5 階段完成';const bar=e.parentElement.querySelector('.progress span');if(bar)bar.style.width=count/5*100+'%';
  });
  let all=0;for(let n=1;n<=6;n++)all+=prefixCount(n);
  $$('[data-total-progress]').forEach(e=>{e.textContent=all+' / 30 階段完成';let p=e.parentElement.querySelector('.progress span');if(p)p.style.width=all/30*100+'%'});
  $$('[data-phase-link]').forEach(e=>{const m=/^u(\d+)-p(\d+)$/.exec(e.dataset.phaseLink);e.classList.toggle('done',!!m&&prefixCount(Number(m[1]))>=Number(m[2]))});refreshUnlock();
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
   if(!canComplete(key)){status.textContent='請先完成前一階段。';return;}
   if(selection===null){status.textContent='請先選擇觀點。';return;}
   if(!textarea.value.trim()){status.textContent='請填寫你的反思。';textarea.focus();return;}
   state[key]={choice:selection,note:textarea.value.trim(),complete:true};save();status.textContent=storageOK?'✓ 已完成並儲存於此瀏覽器。':'✓ 已完成，僅保留於目前頁面。請匯出。';refresh();
 });
}
function exportState(){const records={};Object.entries(state).forEach(([k,v])=>{if(k.startsWith('u'))records[k]=v});const blob=new Blob([JSON.stringify({schema:'ethics-galaxy-showcase-v5',exportedAt:new Date().toISOString(),unitProgress:Array.from({length:6},(_,i)=>({unit:i+1,completed:prefixCount(i+1),...(i===0&&prefixCount(1)===5?{code:'DUTY-1785'}:{})})),records},null,2)],{type:'application/json'});const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='ethics-galaxy-learning-log.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1000)}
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
