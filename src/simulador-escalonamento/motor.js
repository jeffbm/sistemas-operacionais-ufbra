'use strict';
function simular(input,alg='FCFS',q=2){
 if(!['FCFS','SJF','SRTF','RR','PR'].includes(alg)||!Number.isInteger(q)||q<1||!input.length||input.length>30)throw Error('Parâmetros inválidos');
 const p=input.map((x,i)=>{if(!Number.isInteger(x.a)||x.a<0||x.a>1000||!Number.isInteger(x.b)||x.b<1||x.b>1000||!Number.isInteger(x.pr)||x.pr<1)throw Error('Valores inválidos');return {...x,i,r:x.b,f:null,end:null}});let t=0,g=[],queue=[],seen=new Set();
 const add=()=>p.filter(x=>x.a<=t&&!seen.has(x.i)).sort((a,b)=>a.a-b.a||a.i-b.i).forEach(x=>{queue.push(x);seen.add(x.i)});
 function seg(id,n){let last=g.at(-1);if(last&&last.id===id&&alg!=='RR')last.end=t+n;else g.push({id,start:t,end:t+n});t+=n;}
 while(p.some(x=>x.r)){let x;if(alg==='RR'){add();x=queue.shift()}else{x=p.filter(x=>x.r&&x.a<=t).sort((a,b)=>(alg==='SJF'?a.b-b.b:alg==='SRTF'?a.r-b.r:alg==='PR'?a.pr-b.pr:a.a-b.a)||a.a-b.a||a.i-b.i)[0]}
 if(!x){seg('Ocioso',Math.min(...p.filter(x=>x.r&&x.a>t).map(x=>x.a))-t);continue}if(x.f===null)x.f=t;let n=alg==='RR'?Math.min(q,x.r):alg==='SRTF'?1:x.r;seg(x.id,n);x.r-=n;if(!x.r)x.end=t;if(alg==='RR'){add();if(x.r)queue.push(x)}}
 const rows=p.map(x=>({id:x.id,espera:x.end-x.a-x.b,retorno:x.end-x.a,resposta:x.f-x.a}));const medias=Object.fromEntries(['espera','retorno','resposta'].map(k=>[k,rows.reduce((s,x)=>s+x[k],0)/rows.length]));return {g,rows,medias,t};
}
if(typeof module!=='undefined')module.exports=simular;
