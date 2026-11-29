#!/usr/bin/env node
// Read-only reconciliation of known R16 art ledger cohorts. Node 18+.
import {execFileSync} from "node:child_process";
const csvs=["BATCH_R16_V4_IDENTITY_LOCK_LEDGER.csv","BATCH_R16_CANON_SPOTLIGHT_2026-11-29.csv","BATCH_R16_SHIPPUDEN_SPOTLIGHT_2026-11-29.csv"];
const individual=["NIN-003","NIN-041","NIN-042","NIN-043","NIN-044","NIN-045","NIN-046"];
function parseCSV(s){
 let rows=[],row=[],v="",q=false;
 for(let i=0;i<s.length;i++){let c=s[i];if(c==='"'){if(q&&s[i+1]==='"'){v+='"';i++;}else q=!q;}else if(c===","&&!q){row.push(v);v="";}else if(c==="\n"&&!q){row.push(v.replace(/\r$/,""));rows.push(row);row=[];v="";}else v+=c;}
 if(q)throw Error("unterminated CSV quote");
 if(v||row.length){row.push(v);rows.push(row);}
 if(!rows.length)throw Error("empty CSV");
 return rows.slice(1).filter(x=>x[0]).map(x=>{if(x.length!==rows[0].length)throw Error("CSV row length mismatch: "+x[0]);return Object.fromEntries(rows[0].map((k,i)=>[k,x[i]]));});
}

function summarize(records){
 const byId=new Map(),duplicates=[];
 for(const row of records){if(!/^NIN-\d{3}$/.test(row.id))throw Error("invalid ID");if(byId.has(row.id)){duplicates.push(row.id);continue;}byId.set(row.id,row);}
 const rows=[...byId.values()].sort((a,b)=>a.id.localeCompare(b.id));
 const counts={tracked:rows.length,pack_pass:0,runtime_recorded_pass:0,owner_accepted:0,pack_pending:0,runtime_pending:0,owner_pending:0};
 for(const row of rows){const pack=["PASS","PACK_PASS"].includes(row.pack),runtime=/^(PASS(?:_|$)|RUNTIME_PASS$)/.test(row.runtime),owner=["OWNER_ACCEPTED","ACCEPTED"].includes(row.owner);if(pack)counts.pack_pass++;else counts.pack_pending++;if(runtime)counts.runtime_recorded_pass++;else counts.runtime_pending++;if(owner)counts.owner_accepted++;else counts.owner_pending++;}
 return {counts,duplicates,rows,note:"Only selected ledger records, not full roster audit; recorded PASS is not freshly executed test, native video inspection, rights clearance or product-branch integration."};
}

function csvRecord(x,name){return {id:x.id,pack:x.pack,runtime:x.runtime,owner:x.owner,receipt:x.runtime_workflow_run||null,source:name};}

function ledgerRecord(x,id){if(x.character_id!==id)throw Error("ledger ID mismatch");return {id,pack:x.statuses?.pack||"UNKNOWN",runtime:x.statuses?.runtime||"UNKNOWN",owner:x.statuses?.owner||"UNKNOWN",receipt:x.runtime_capture?.workflow_run_id||null,source:id+"/ledger.json"};}

function selftest(){let x=parseCSV('id,pack,runtime,owner,note\nNIN-001,PASS,PASS_XVFB,PENDING,"a,b"\nNIN-002,NOT_PACKED,NOT_TESTED,PENDING,"a ""quote"""\n');if(x[1].note!=='a "quote"')throw Error("quoted CSV");let a=summarize(x.map(y=>csvRecord(y,"fixture")));if(a.counts.pack_pass!==1||a.counts.runtime_recorded_pass!==1||a.counts.owner_accepted!==0)throw Error("counts");if(summarize([...a.rows,a.rows[0]]).duplicates.length!==1)throw Error("dedupe");return "PASS synthetic CSV/aggregation checks";}
const input=process.argv[2];
if(input==="--selftest"){console.log(selftest());process.exit(0);}
if(!input||!(/^[A-Za-z0-9][A-Za-z0-9/_.-]{0,150}$/.test(input))){throw Error("Usage: node tools/luna/final/naru_art_readiness.mjs <local-art-ref-or-sha> | --selftest");}
const git=(...args)=>execFileSync("git",args,{encoding:"utf8",maxBuffer:16*1024*1024});
const sha=git("rev-parse","--verify",input+"^{commit}").trim();
const records=[],missing=[];
for(const name of csvs){try{const s=git("show",sha+":art/factory/production/"+name);records.push(...parseCSV(s).map(x=>csvRecord(x,name)));}catch(e){missing.push(name+": "+String(e).slice(0,150));}}
for(const id of individual){try{records.push(ledgerRecord(JSON.parse(git("show",sha+":art/factory/production/"+id+"/ledger.json")),id));}catch(e){missing.push(id+": "+String(e).slice(0,150));}}
console.log(JSON.stringify({art_sha:sha,...summarize(records),missing,scope:"fixed historical cohorts; check new ledger files separately"},null,2));
if(missing.length)process.exitCode=2;
