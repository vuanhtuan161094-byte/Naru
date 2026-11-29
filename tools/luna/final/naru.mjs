#!/usr/bin/env node
// Naru read-only engineering kit, Node 18+. Never executes repo code.
import fs from "node:fs";
import path from "node:path";
import {execFileSync} from "node:child_process";
import {createHash} from "node:crypto";
const TABLES={"ninjas":"data/ninjas.json","base":"data/skills.json","extra":"data/additional_skills.json","forms":"data/ninja_forms.json","combos":"data/combo_skills.json","stats":"data/stats.json","resources":"data/resources.json","buildings":"data/buildings.json","recipes":"data/recipes.json","stages":"data/campaign_stages.json","contracts":"data/d4/skill_contracts.json"};
function audit(t){
 const skills=[...t.base,...t.extra], sets={}, duplicate=[], missing=[], wrongOwner=[];
 const tables={ninjas:t.ninjas,skills,forms:t.forms,combos:t.combos,stats:t.stats,resources:t.resources,buildings:t.buildings,recipes:t.recipes,stages:t.stages,contracts:t.contracts};
 for(const [name,rows] of Object.entries(tables)){const seen=new Set();for(const row of rows){const key=name==="contracts"?row.skill_id:row.id;if(typeof key!=="string"||!key||seen.has(key))duplicate.push({table:name,id:key??null});seen.add(key)}sets[name]=seen;}
 const skillBy=new Map(skills.map(x=>[x.id,x])), formBy=new Map(t.forms.map(x=>[x.id,x]));
 function ref(owner,table,id){if(!sets[table].has(id))missing.push({owner,table,id:id??null});}
 for(const x of t.ninjas){for(const id of [...(x.skills||[]),...(x.additional_skill_ids||[])]){ref(x.id,"skills",id);if(skillBy.has(id)&&skillBy.get(id).ninja_id!==x.id)wrongOwner.push({owner:x.id,id});}for(const id of x.form_ids||[]){ref(x.id,"forms",id);if(formBy.has(id)&&formBy.get(id).ninja_id!==x.id)wrongOwner.push({owner:x.id,id});}}
 for(const x of skills){ref(x.id,"ninjas",x.ninja_id);if(x.unlock_require?.prior_skill_id)ref(x.id,"skills",x.unlock_require.prior_skill_id);}
 for(const x of t.forms){ref(x.id,"ninjas",x.ninja_id);if(x.require_resource)ref(x.id,"resources",x.require_resource);for(const id of x.skill_override_ids||[])ref(x.id,"skills",id);}
 for(const x of t.combos)for(const id of x.member_ids||[])ref(x.id,"ninjas",id);
 for(const x of t.recipes){ref(x.id,"buildings",x.building_id);for(const z of [...(x.inputs||[]),x.output].filter(Boolean))ref(x.id,"resources",z.resource_id);}
 for(const x of t.contracts){ref(x.skill_id,"skills",x.skill_id);ref(x.skill_id,"ninjas",x.ninja_id);if(skillBy.has(x.skill_id)&&skillBy.get(x.skill_id).ninja_id!==x.ninja_id)wrongOwner.push({owner:x.ninja_id,id:x.skill_id});}
 for(const x of skills)ref(x.id,"contracts",x.id);
 const counts=Object.fromEntries(Object.entries(tables).map(([k,v])=>[k,v.length]));
 const perNinja=Object.fromEntries(t.ninjas.map(x=>[x.id,skills.filter(z=>z.ninja_id===x.id).length]));
 const canonStatus={};for(const x of skills){const key=x.canon_status??"UNLABELLED";canonStatus[key]=(canonStatus[key]||0)+1;}
 const nonEight=Object.entries(perNinja).filter(([,n])=>n!==8);
 return {counts,duplicateCount:duplicate.length,missingCount:missing.length,wrongOwnerCount:wrongOwner.length,nonEightCount:nonEight.length,examples:{duplicate:duplicate.slice(0,20),missing:missing.slice(0,20),wrongOwner:wrongOwner.slice(0,20),nonEight:nonEight.slice(0,20)},canonStatus,note:"Selected static ID/ownership checks only; not runtime, numerical, source/era, skill semantic or visual acceptance."};
}

function normalize(s){return String(s).toLowerCase().replace(/đ/g,"d").normalize("NFD").replace(/[\u0300-\u036f]/g,"");}

function symbols(s,q){return s.split(/\r?\n/).flatMap((line,i)=>{const m=line.match(/^\s*(?:static\s+)?(func|class_name|signal)\s+([A-Za-z_]\w*)/);return m&&normalize(line).includes(normalize(q))?[{line:i+1,kind:m[1],name:m[2],signature:line.trim().slice(0,260)}]:[]});}

function lookupRows(value,id,limit=8){const out=[];function visit(v,loc,depth){if(out.length>=limit||depth>30||v===null||typeof v!=="object")return;if(!Array.isArray(v)&&["id","skill_id","ninja_id","form_id","passive_id","resource_id","branch_id","combo_id"].some(k=>v[k]===id)){const slim={};for(const [k,x] of Object.entries(v)){let a=JSON.stringify(x);slim[k]=a.length>650?a.slice(0,650)+"…":x;}out.push({location:loc,record:slim});}for(const [k,x] of Object.entries(v)){if(out.length>=limit)break;if(k===id&&x&&typeof x==="object"){const raw=JSON.stringify(x);out.push({location:loc+"."+k,record:raw.length>1800?raw.slice(0,1800)+"…":x});}else visit(x,loc+"."+k,depth+1);}}visit(value,"$",0);return out;}

function refs(s){return [...new Set([...s.matchAll(/res:\/\/([^"'()\s]+)/g)].map(m=>m[1]))].sort();}

function selftest(){
 const t={ninjas:[{id:"N",skills:["S"],additional_skill_ids:[],form_ids:["F"]}],base:[{id:"S",ninja_id:"N",canon_status:"DEV"}],extra:[],forms:[{id:"F",ninja_id:"N",require_resource:"R",skill_override_ids:["S"]}],combos:[{id:"C",member_ids:["N"]}],stats:[],resources:[{id:"R"}],buildings:[{id:"B"}],recipes:[{id:"P",building_id:"B",inputs:[{resource_id:"R"}],output:{resource_id:"R"}}],stages:[],contracts:[{skill_id:"S",ninja_id:"N"}]};
 const a=audit(t);if(a.missingCount||a.duplicateCount||a.wrongOwnerCount||a.nonEightCount!==1)throw Error("audit fixture");t.combos[0].member_ids.push("missing");if(audit(t).missingCount!==1)throw Error("negative reference fixture");if(normalize("Đột phá")!=="dot pha")throw Error("VN search");if(symbols("static func cast(a):\n# func fake()", "cast").length!==1)throw Error("symbol");if(lookupRows({rows:[{id:"S",name:"x"}]},"S").length!==1)throw Error("lookup");if(refs('preload("res://game/a.gd")').join()!=="game/a.gd")throw Error("graph");return "PASS pure synthetic helper checks";
}

const args=process.argv.slice(2),cmd=args.shift()||"help";
const query=args[0]||"",lim=Number(args[1]||30);
function emit(x){console.log(JSON.stringify(x,null,2));}
if(cmd==="selftest"){emit({result:selftest()});process.exit(0);}
if(cmd==="help"){console.log("naru.mjs audit | lookup ID [limit] | symbols TERM [limit] | knowledge TERM [limit] | graph game/file.gd | assets TERM [limit] | ci TERM [limit] | web DIRECTORY [limit] | evidence DIRECTORY [limit] | benchmark A.json B.json | selftest");process.exit(0);}
function readJSON(p){if(fs.statSync(p).size>16000000)throw Error("JSON exceeds 16MB: "+p);return JSON.parse(fs.readFileSync(p,"utf8"));}
function benchmark(a,b){const x=readJSON(a),y=readJSON(b);const comparable=["task","model","effort","baseline_sha","environment"].every(k=>x[k]!=null&&x[k]===y[k]);const delta={};for(const k of ["elapsed_seconds","usage_delta","rework_rounds"])if(comparable&&Number.isFinite(x[k])&&Number.isFinite(y[k])&&(k!=="usage_delta"||x.usage_unit&&x.usage_unit===y.usage_unit))delta[k]=y[k]-x[k];return {comparable,delta,acceptance:[x.acceptance??null,y.acceptance??null],note:"Metadata match is necessary, not proof of controlled experiment."};}
if(cmd==="benchmark"){emit(benchmark(args[0],args[1]));process.exit(0);}
if(!Number.isInteger(lim)||lim<1||lim>300)throw Error("limit 1..300");
function directory(dir,evidence){const rows=[];function walk(p){for(const ent of fs.readdirSync(p,{withFileTypes:true})){const f=path.join(p,ent.name);if(ent.isSymbolicLink())continue;if(ent.isDirectory())walk(f);else if(ent.isFile()){if(evidence&&!/\.(png|jpe?g|webp|mp4|gif)$/i.test(f))continue;const row={path:path.relative(dir,f),bytes:fs.statSync(f).size};if(evidence){if(row.bytes<=100000000)row.sha256=createHash("sha256").update(fs.readFileSync(f)).digest("hex");else row.sha256=null;}rows.push(row);}}}walk(dir);return {count:rows.length,total_bytes:rows.reduce((n,x)=>n+x.bytes,0),rows:rows.sort((a,b)=>b.bytes-a.bytes).slice(0,lim),note:"inventory only; no visual or browser acceptance"};}
if(cmd==="web"||cmd==="evidence"){if(!query)throw Error("directory required");emit(directory(path.resolve(query),cmd==="evidence"));process.exit(0);}
const git=(...a)=>execFileSync("git",a,{encoding:"utf8",maxBuffer:64*1024*1024});
const root=git("rev-parse","--show-toplevel").trim();process.chdir(root);
const head=git("rev-parse","HEAD").trim(),paths=git("ls-files","-z").split("\0").filter(Boolean);
function regular(p){return fs.existsSync(p)&&fs.lstatSync(p).isFile()&&!fs.lstatSync(p).isSymbolicLink();}
function read(p){return regular(p)&&fs.statSync(p).size<=2000000?fs.readFileSync(p,"utf8"):null;}
const meta={head,note:"Tracked working tree; local edits possible. Static discovery only."};
if(cmd==="audit"){emit({...meta,...audit(Object.fromEntries(Object.entries(TABLES).map(([k,p])=>[k,readJSON(p)])))});}
else if(cmd==="lookup"){if(!/^[\w.-]{1,100}$/.test(query))throw Error("exact ID required");let rows=[],skipped=[];for(const p of paths.filter(p=>p.startsWith("data/")&&p.endsWith(".json")||p==="CHARACTER_POWER_COMPLETION_LEDGER.json")){if(!regular(p))continue;if(fs.statSync(p).size>16000000){skipped.push(p);continue;}try{const found=lookupRows(readJSON(p),query,Math.min(3,lim-rows.length));rows.push(...found.map(x=>({path:p,...x})));}catch(e){skipped.push(p+": "+String(e).slice(0,150));}if(rows.length>=lim)break;}emit({...meta,query,rows,skipped});}
else if(cmd==="symbols"){let rows=[];for(const p of paths.filter(x=>x.startsWith("game/")&&x.endsWith(".gd"))){const s=read(p);if(s!==null)rows.push(...symbols(s,normalize(p).includes(normalize(query))?"":query).map(x=>({path:p,...x})));}emit({...meta,matched:rows.length,rows:rows.slice(0,lim)});}
else if(cmd==="knowledge"){if(!query)throw Error("term required");const terms=normalize(query).split(/\s+/).filter(Boolean),rows=[];for(const p of paths.filter(x=>/^(design\/|docs\/|game\/|art\/|\.agents\/)|^[^/]+\.md$/.test(x)&&/\.(md|gd)$/.test(x)&&!x.includes("/archive/"))){const s=read(p);if(s===null)continue;const found=s.split(/\r?\n/).map((line,i)=>({path:p,line:i+1,excerpt:line.slice(0,450),score:terms.filter(t=>normalize(line).includes(t)).length})).filter(x=>x.score>0).sort((a,b)=>b.score-a.score);rows.push(...found.slice(0,2));}emit({...meta,rows:rows.sort((a,b)=>b.score-a.score||a.path.localeCompare(b.path)).slice(0,lim)});}
else if(cmd==="graph"){if(!paths.includes(query)||!query.startsWith("game/"))throw Error("exact tracked game path required");const s=read(query);if(s===null)throw Error("unreadable source");const out=refs(s);emit({...meta,source:query,outgoing:out,incoming:paths.filter(p=>p!==query&&p.startsWith("game/")&&/\.(gd|tscn|tres)$/.test(p)&&refs(read(p)||"").includes(query)),untracked:out.filter(x=>!paths.includes(x)),limitation:"literal res:// references only"});}
else if(cmd==="assets"){const rows=paths.filter(p=>/^(assets\/|art\/|integration\/art-source\/)/.test(p)&&/\.(png|webp|jpe?g|svg|ogg|wav|tres|json|gif|sff|air)$/i.test(p)&&normalize(p).includes(normalize(query))&&regular(p)).map(p=>({path:p,bytes:fs.statSync(p).size,approval:"VERIFY_REGISTRY_RIGHTS_AND_RUNTIME"}));emit({...meta,matched:rows.length,rows:rows.slice(0,lim)});}
else if(cmd==="ci"){const rows=paths.filter(p=>p.startsWith(".github/workflows/")&&/\.ya?ml$/.test(p)&&normalize(p).includes(normalize(query))).map(p=>({path:p,steps:(read(p)||"").split(/\r?\n/).filter(x=>/name:|--script|workflow_dispatch|upload-artifact|Godot_v/.test(x)).slice(0,25)}));emit({...meta,matched:rows.length,rows:rows.slice(0,lim)});}
else throw Error("unknown command: "+cmd);
