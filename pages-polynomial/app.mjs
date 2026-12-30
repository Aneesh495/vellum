const by=id=>document.getElementById(id);
const ns="http://www.w3.org/2000/svg";
let entries=[];
function svg(tag,attrs){const e=document.createElementNS(ns,tag);for(const [k,v] of Object.entries(attrs))e.setAttribute(k,String(v));return e}
function formula(c){return c.map((n,i)=>n?i?i===1?`${n}x`:`${n}x^${i}`:String(n):"").filter(Boolean).join(" + ")||"0"}
function show(){
 const q=entries.find(e=>e.id===by("case").value&&String(e.prime)===by("prime").value);if(!q)return;
 by("status").textContent=`${q.id} · field ${q.prime} · native receipt`;
 for(const k of ["a","b","product"])by(k).textContent=formula(q[k]);
 by("rows").replaceChildren(...q.rows.map(row=>{const tr=document.createElement("tr");for(const v of row){const td=document.createElement("td");td.textContent=v;tr.append(td)}return tr}));
 const root=by("plot");root.replaceChildren();
 for(let i=0;i<q.prime;i++){const y=225-i*190/(q.prime-1),x=40+i*440/(q.prime-1);
   root.append(svg("line",{x1:40,y1:y,x2:480,y2:y,stroke:"#514459"}));
   const tx=svg("text",{x,y:248,fill:"#d4c5df","text-anchor":"middle","font-size":10});tx.textContent=i;root.append(tx);
   const ty=svg("text",{x:29,y:y+4,fill:"#d4c5df","text-anchor":"end","font-size":10});ty.textContent=i;root.append(ty);
 }
 for(const [x,a,b,p] of q.rows){let cx=40+x*440/(q.prime-1);const y=v=>225-v*190/(q.prime-1);
   root.append(svg("circle",{cx:cx-5,cy:y(a),r:4.5,fill:"#e3b4ff"}));
   root.append(svg("rect",{x:cx-4,y:y(b)-4,width:8,height:8,fill:"#9adbea"}));
   root.append(svg("polygon",{points:`${cx+5},${y(p)-5} ${cx},${y(p)+4} ${cx+10},${y(p)+4}`,fill:"#f1d098"}));
 }
}
try{const r=await fetch("./cases.json");if(!r.ok)throw Error("Missing receipts");entries=await r.json();if(!entries.length)throw Error("No cases");
for(const id of ["prime","case"])by(id).addEventListener("change",show);
by("reset").addEventListener("click",()=>{by("prime").value="5";by("case").value="quadratic-linear";show()});show();
}catch(e){by("status").textContent="Native receipts unavailable. Reload to retry.";for(const id of ["prime","case","reset"])by(id).disabled=true;throw e}
