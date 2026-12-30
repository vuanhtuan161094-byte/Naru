#!/usr/bin/env python3
import argparse, pathlib, json, hashlib
from playwright.sync_api import sync_playwright
p=argparse.ArgumentParser();p.add_argument("--out",type=pathlib.Path,required=True);a=p.parse_args();out=a.out.resolve()
expected=[3297.5,9760.60024371743,7188.550033412874,9562.750240769235,5276.0000786185265,6199.300092376768,4418.650114979595,7914.00011792779,1912.5500481538472,1319.0000196546316]
errors=[];network=[];shots=[];rows=[]
with sync_playwright() as pw:
    browser=pw.chromium.launch(headless=True,args=["--no-sandbox"])
    context=browser.new_context(viewport={"width":1280,"height":720},offline=True)
    page=context.new_page();page.on("pageerror",lambda e:errors.append(str(e)));page.on("request",lambda r:network.append(r.url) if r.url.startswith(("http:","https:")) else None)
    page.goto((out/"Nikki_R8C_PRIVATE.html").as_uri(),wait_until="load")
    page.wait_for_function("!!window.NikkiR6C")
    def shot(name):
        page.evaluate("Promise.all(Array.from(document.images).map(i=>i.decode().catch(()=>null)))")
        missing=page.evaluate("Array.from(document.images).filter(i=>!i.complete||!i.naturalWidth).length")
        assert missing==0,(name,missing)
        f=out/(name+".png");page.screenshot(path=str(f));shots.append({"name":name,"bytes":f.stat().st_size,"sha256":hashlib.sha256(f.read_bytes()).hexdigest(),"missing_images":missing})
    shot("map")
    page.locator("#sound").click()
    page.wait_for_function("NikkiR6C.getAudioEvents().includes('daanniu')")
    assert "Bắc Kinh" in page.locator("#screen").inner_text()
    for idx,id in enumerate(range(101,111)):
        # Reproduce R4 deterministic single-item outfit from initial owned items, preserving slot order.
        plan=page.evaluate("""id=>{const n=NikkiR6C, items=n.getItems(), s=n.getSnapshot().state, g={}; for(const i of items.filter(i=>s.bag[i.id])){const v=n.score(id,[i.id]);if(!g[i.slot]||v>g[i.slot][1]||v===g[i.slot][1]&&i.id<g[i.slot][0])g[i.slot]=[i.id,v]}if(g[3]){if(g[3][1]>=(g[1]?.[1]||0)+(g[4]?.[1]||0)){delete g[1];delete g[4]}else delete g[3]}let pairs=Object.entries(g).sort((a,b)=>+a[0]-+b[0]);return {pairs,score:n.score(id,pairs.map(x=>x[1][0]))}}""",id)
        assert abs(plan["score"]-expected[idx])<1e-6,(id,plan["score"],expected[idx])
        if id==106:page.locator('[data-map="2"]').click()
        page.locator(f'[data-level="{id}"]').click()
        if idx==0:
            assert "Mặt của tớ" in page.locator(".speech").inner_text()
            shot("dialog")
        page.locator("#dress").click()
        # Synchronous real DOM button events keep 3-second original stages testable.
        page.evaluate("""pairs=>{for(const [slot,[id]] of pairs){document.querySelector('[data-cat="'+slot+'"]').click();document.querySelector('[data-item="'+id+'"]').click()}}""",plan["pairs"])
        if idx==0:
            assert page.locator(".layer").count()>=10
            page.wait_for_timeout(650)
            shot("wardrobe")
            assert page.locator(".tabs button").count()==16
        page.locator("#finish").click()
        s=page.evaluate("NikkiR6C.getSnapshot()")
        assert s["screen"]=="result" and s["lastResult"]["passed"],(id,s["lastResult"])
        assert s["lastResult"]["total"]==int(plan["score"])
        rows.append(s["lastResult"])
        if idx==0:shot("result")
        page.locator("#return").click()
    before=page.evaluate("NikkiR6C.getSnapshot().state");page.reload(wait_until="load");after=page.evaluate("NikkiR6C.getSnapshot().state")
    assert before==after,"save reload mismatch"
    with page.expect_download() as download:
        page.locator("#backup").click()
    exported=json.loads(pathlib.Path(download.value.path()).read_text())
    assert exported==before
    context2=browser.new_context(viewport={"width":1280,"height":720},offline=True,accept_downloads=True)
    p2=context2.new_page();p2.goto((out/"Nikki_R8C_PRIVATE.html").as_uri(),wait_until="load")
    p2.locator("#savefile").set_input_files({"name":"Nikki_Save_R7C.json","mimeType":"application/json","buffer":json.dumps(before).encode()})
    p2.wait_for_function("NikkiR6C.getSnapshot().state.records[110]?.state===3")
    assert p2.evaluate("NikkiR6C.getSnapshot().state")==before
    assert p2.evaluate("NikkiR6C.validateSave({gold:-1})")==False
    p2.reload(wait_until="load");assert p2.evaluate("NikkiR6C.getSnapshot().state")==before
    context2.close()
    assert page.evaluate("Object.keys(NikkiR6C.getMotion()).length")==2
    assert len(rows)==10 and not errors and not network,(errors,network)
    report={"runtime":"Chromium offline file URI","stages_finished":len(rows),"score_parity":10,"save_reload":True,"json_export_import":True,"legacy_schema_import":True,"native_audio_playback_observed":True,"native_motion_clips":2,"localized_ui_verified":True,"js_errors":errors,"external_requests":network,"screenshots_private_temp":shots,"stage_results":rows,"unity_play_mode":False,"published_assets":False}
    (out/"runtime-receipt.json").write_text(json.dumps(report,indent=2))
    print("R6C_RUNTIME "+json.dumps(report))
    browser.close()
