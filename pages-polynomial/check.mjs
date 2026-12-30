import assert from "node:assert/strict";
import fs from "node:fs";
import {chromium} from "playwright";
const base=process.argv[2]||"http://127.0.0.1:8036/";
const data=JSON.parse(fs.readFileSync("build-polynomial/cases.json"));
const val=(p,x,m)=>p.reduce((s,v,i)=>(s+v*x**i)%m,0);
assert.equal(data.length,12);
let n=0;
for(const e of data){const c=Array(e.a.length+e.b.length-1).fill(0);for(let i=0;i<e.a.length;i++)for(let j=0;j<e.b.length;j++)c[i+j]=(c[i+j]+e.a[i]*e.b[j])%e.prime;
while(c.length>1&&c.at(-1)===0)c.pop();assert.deepEqual(e.product,c);
for(const [x,a,b,p] of e.rows){assert.deepEqual([a,b,p],[val(e.a,x,e.prime),val(e.b,x,e.prime),(val(e.a,x,e.prime)*val(e.b,x,e.prime))%e.prime]);n+=3;}}
const browser=await chromium.launch({headless:true});
for(const viewport of [{width:1280,height:800},{width:360,height:780}]){
 const page=await browser.newPage({viewport});const errors=[];page.on("pageerror",e=>errors.push(e.message));await page.goto(base);
 await page.getByText("quadratic-linear · field 5 · native receipt",{exact:true}).waitFor();
 assert.deepEqual(await (await page.request.get(new URL("cases.json",base).href)).json(),data);
 for(const e of data){
   await page.locator("#prime").selectOption({value:String(e.prime)});await page.locator("#case").selectOption({value:e.id});
   await page.getByText(`${e.id} · field ${e.prime} · native receipt`,{exact:true}).waitFor();
   assert.equal(await page.locator("#rows tr").count(),e.prime);
   for(let i=0;i<e.rows.length;i++)assert.deepEqual(await page.locator("#rows tr").nth(i).locator("td").allTextContents(),e.rows[i].map(String));
   assert.equal(await page.locator("#plot circle").count(),e.prime);assert.equal(await page.locator("#plot rect").count(),e.prime);assert.equal(await page.locator("#plot polygon").count(),e.prime);
 }
 await page.getByRole("button",{name:"Reset"}).click();await page.getByText("quadratic-linear · field 5 · native receipt",{exact:true}).waitFor();
 assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));assert.deepEqual(errors,[]);await page.close();
}
await browser.close();console.log(`${n} independently checked native modular evaluation values; 12 coefficient products, complete tables, SVG marks, desktop/mobile reset verified.`);
