function check(condition,message){if(!condition)throw Error(message)}
for(const c of cases){
  inputs.forEach((input,i)=>{if(input.checked!==c.features.includes(data.features[i]))input.click()});
  el("budget").value=c.limit==="Inf"?"Infinity":c.limit;
  el("budget").dispatchEvent(new Event("change"));
  const mask=c.features.reduce((m,f)=>m|(1<<data.features.indexOf(f)),0);
  const result=recommend(mask,Number(el("budget").value));
  check(result.n===c.count,"Question count");
  const cards=[...el("cards").querySelectorAll(".card")];
  check(JSON.stringify(cards.map(x=>x.dataset.id))===JSON.stringify(c.ids),"Rendered ranking");
  cards.forEach((box,i)=>check(box.querySelector(".score").textContent===(c.scores[i]*100).toFixed(1)+"%","Rendered score"));
  if(cards.length){
    const math=cards[0].querySelector("details.math");math.open=true;math.dispatchEvent(new Event("toggle"));
    const totals=[...math.querySelectorAll("tr.total")];
    check(totals[totals.length-1].lastChild.textContent===(c.scores[0]*100).toFixed(1)+"%","Finder math total");
  }
  result.models.forEach((m,i)=>check(Math.abs(m.score-c.scores[i])<1e-9,"Fitted score"));
}
el("clear").click();check(inputs.every(i=>!i.checked),"Clear");
el("preset").value="math";el("preset").dispatchEvent(new Event("change"));
check(inputs[data.features.indexOf("math")].checked,"Preset");
el("validate").click();check(!el("dashboard").hidden && el("finder").hidden,"Dashboard");
for(const option of el("period").options){
  el("period").value=option.value;el("period").dispatchEvent(new Event("change"));
  const actual=[...el("votechart").querySelectorAll("strong")].map(e=>e.textContent);
  const row=data.comparison.find(r=>r.fold===option.value);
  check(actual[2]===row.auc_big_01.toFixed(4),"Dashboard vote chart");
  check(el("modelchart").querySelectorAll("strong")[3].textContent===data.ladder[3][option.value==="mean"?"Mean_CV":"Fold_"+option.value].toFixed(4),"Dashboard model chart");
}
el("choose").click();check(!el("finder").hidden,"Back to recommendations");
function setBoxes(root,features){el(root).querySelectorAll("input").forEach(input=>{if(input.checked!==features.includes(input.dataset.feature))input.click()})}
el("calc").click();check(!el("calculator").hidden && el("finder").hidden,"Calculator view");
for(const c of extra.exact){
  setBoxes("calclabels",c.features);el("calcbudget").value=c.limit;el("calcbudget").dispatchEvent(new Event("change"));
  const cards=[...el("calccards").querySelectorAll(".card")];
  check(JSON.stringify(cards.map(x=>x.dataset.id))===JSON.stringify(c.ids),"Calculator ranking");
  cards.forEach((box,i)=>check(box.querySelector(".score").textContent===(c.scores[i]*100).toFixed(1)+"%","Calculator score"));
  check(el("calcsummary").textContent.startsWith(c.count.toLocaleString("en-US")+" "),"Exact profile count");
  if(cards.length)check(cards[0].querySelector(".formula").textContent.endsWith("= "+(c.scores[0]*100).toFixed(1)+"%"),"Calculator math");
}
el("versusbtn").click();check(!el("versus").hidden,"A vs B view");
function pick(id,value){el(id).value=value;el(id).dispatchEvent(new Event("change"))}
for(const c of extra.versus){
  pick("modelA",c.a);pick("modelB",c.b);setBoxes("vslabels",c.features);
  check(Math.abs(headToHead(byId.get(c.a),byId.get(c.b),inputsMask(c.features)).pA-c.p)<1e-9,"A vs B probability");
  const shown=[...el("vsresult").querySelectorAll(".prob")].map(e=>e.textContent);
  check(shown[0]===(c.p*100).toFixed(1)+"%" && shown[1]===((1-c.p)*100).toFixed(1)+"%","A vs B shown");
}
pick("modelB",el("modelA").value);check(el("vsresult").textContent.includes("2 different"),"Same model message");
function inputsMask(features){return features.reduce((m,f)=>m|(1<<data.features.indexOf(f)),0)}
el("aucbtn").click();check(!el("aucview").hidden,"AUC view");
check(el("auctable").tBodies[0].rows.length===48,"48 AUC rows");
check(el("ladder").querySelectorAll("tbody tr").length===4,"4 ladder rows");
const means=[...el("auctable").tBodies[0].rows].map(r=>Number(r.cells[7].textContent));
check(means.every((v,i)=>!i||means[i-1]>=v),"Default sort");
el("auctable").tHead.querySelectorAll("button")[0].click();
const names=[...el("auctable").tBodies[0].rows].map(r=>r.cells[0].firstChild.textContent);
check(names.every((v,i)=>!i||names[i-1].localeCompare(v)<=0),"Sort by name");
pick("aucsearch","gemini");el("aucsearch").dispatchEvent(new Event("input"));
check([...el("auctable").tBodies[0].rows].every(r=>r.dataset.id.includes("gemini")) && el("auctable").tBodies[0].rows.length===7,"Search");
el("methodbtn").click();check(!el("method").hidden && el("flow").children.length===8 && el("variables").children.length===11,"Method view");
check(el("downloads").children.length===data.downloads.length,"Downloads");
document.body.dataset.test="passed";
