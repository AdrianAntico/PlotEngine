"""Exercise the built offline gallery. Requires Playwright and Chromium."""
import csv
import io
from pathlib import Path
from playwright.sync_api import sync_playwright

SITE = Path(__file__).resolve().parent / "site"


def run(browser):
    page = browser.new_page(viewport={"width": 1440, "height": 900}, offline=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto((SITE/"gallery/types.html").as_uri())
    page.set_default_timeout(6000)
    page.wait_for_selector("#explorer.ready")
    catalog = page.evaluate("example")
    assert len(catalog["themes"]) == 32
    assert len(catalog["cards"]) == 60
    live_ids = {c["id"] for c in catalog["cards"] if c.get("showcase")}
    assert len(live_ids) == len(catalog["cards"]) == 60
    assert page.locator("#cards a").count() == 11
    assert page.locator("#cards a.lead").count()==1
    assert page.locator("#cards a.spot").count()==2
    assert page.locator("#cards a.lead").get_attribute("href").startswith("#sankey?")
    page.locator("#catalog").click()
    assert page.locator("#cards a").count() == len(live_ids)
    assert set(page.locator("#cards img").evaluate_all(
        "images=>images.map(i=>i.getAttribute('src'))"
    )) == {c["designImage"] for c in catalog["cards"]}
    assert page.locator("#groups button").first.locator("small").inner_text() == "60"
    assert all(c["designTitle"] and c["designCaption"] for c in catalog["cards"])
    page.locator("#cards img").evaluate_all("imgs=>Promise.all(imgs.map(i=>{i.loading='eager';return i.decode()}))")
    phone=browser.new_page(viewport={"width":390,"height":844},offline=True)
    phone.goto((SITE/"gallery/types.html").as_uri())
    phone.wait_for_selector("#explorer.ready")
    assert phone.evaluate("document.documentElement.scrollWidth<=innerWidth")
    phone.locator("#cards a.lead").click()
    phone.frame_locator("#mount iframe").locator("[_echarts_instance_] canvas").first.wait_for()
    assert phone.locator("#design-caption").is_visible()
    phone.close()
    assert page.get_by_role("button", name="Geography").is_visible()
    for picker in ["#picker", "#second"]:
        labels = page.locator(picker+" option").all_text_contents()
        assert len(set(labels)) == 32 and all(s.startswith(("light-", "dark-")) for s in labels)
    # Inspect painted labels on both axes rather than just the submitted option.
    for name in catalog["themes"]:
        page.goto((SITE/"play/preview.html").as_uri()+"?chart=points&theme="+name)
        print(name, flush=True)
        page.wait_for_function("document.querySelector('[_echarts_instance_]') && echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')).containPixel({gridIndex:0}, [330,250])")
        page.mouse.move(0, 0)
        page.mouse.move(330,250,steps=8)
        page.wait_for_function("""() => {
            const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
            const o=c.getOption();
            const authored=window.example[new URLSearchParams(location.search).get("theme")].charts[0].value.option;
            const label=authored.tooltip.axisPointer.label || {};
            const parts=c.getZr().storage.getDisplayList().filter(p=>p.z===50);
            return parts.filter(p=>p.type==='rect' && p.style.fill===(label.backgroundColor||o.textStyle.color)).length===2 &&
                parts.filter(p=>p.type==='tspan' && p.style.fill===(label.color||o.backgroundColor) &&
                    p.style.font.includes(o.textStyle.fontFamily)).length===2;
        }""")
        assert page.evaluate("document.documentElement.scrollWidth<=innerWidth && document.documentElement.scrollHeight<=innerHeight")
    page.goto((SITE/"gallery/types.html").as_uri())
    page.locator("#catalog").click()
    # The authored thumbnails must open real PlotEngine canvases, not generic
    # chart presets or an enlarged image. The hash must retain the live design.
    references = {
        "lines": "line", "points": "scatter", "heatmap": "heatmap",
        "bars": "bar", "network": "graph", "pie": "pie", "sankey": "sankey",
        "candles": "candlestick", "surface3d": "surface",
        "planets": "scatter", "yields": "line",
    }
    assert {c["id"] for c in catalog["cards"] if c["designProgram"] == "live_showcase.py"} == references.keys()
    for slug, series_type in references.items():
        page.locator(f'#cards a[href^="#{slug}?"][href$="view=design"]').click()
        frame = page.frame_locator("#mount iframe")
        frame.locator("[_echarts_instance_] canvas").first.wait_for()
        instance = page.locator("#mount iframe").element_handle().content_frame()
        series = instance.evaluate("""() => echarts.getInstanceByDom(
            document.querySelector('[_echarts_instance_]')).getOption().series
            .map(s => ({type:s.type, name:s.name, data:s.data}))""")
        assert series[0]["type"] == series_type
        if slug == "bars":
            assert [sum(values) for values in zip(*(s["data"] for s in series[:3]), strict=True)] == series[3]["data"]
        elif slug == "candles":
            closes = [candle[1] for candle in series[0]["data"]]
            assert series[1]["data"] == [None]*6 + [
                round(sum(closes[i-6:i+1])/7, 2) for i in range(6, len(closes))
            ]
        elif slug == "planets":
            assert sum(len(s["data"]) for s in series) == 6063
        elif slug == "yields":
            assert len(series) == 11 and {s["name"] for s in series[-2:]} == {"2 year", "10 year"}
        assert not frame.locator("[data-vi-error]").count()
        assert "live_showcase.py " + slug in page.locator("#explorer code").inner_text()
        assert not page.locator("#picker").is_visible()
        assert page.locator("#preview-mode").inner_text() == "Open chart recipe"
        if slug == "surface3d":
            page.reload()
            frame.locator("[_echarts_instance_] canvas").first.wait_for()
            page.set_viewport_size({"width":390,"height":844})
            assert page.evaluate("document.querySelector('dialog').scrollWidth<=document.querySelector('dialog').clientWidth+1")
            page.set_viewport_size({"width":1440,"height":900})
            page.locator("#preview-mode").click()
            page.wait_for_selector('#files a[download="studio-surface3d.json"]')
            assert "view=recipe" in page.url
            page.locator("#preview-mode").click()
            page.wait_for_url("**/*view=design")
            assert not page.locator("#guide").is_visible()
            page.evaluate("location.hash='surface3d?theme=nocturne'")
            page.wait_for_selector("#picker select")
            assert "view=design" not in page.url
            page.locator("#picker select").select_option("aurora")
            page.locator("#r").click()
            assert 'theme = "aurora"' in page.locator("#explorer code").inner_text()
        page.keyboard.press("Escape")
        page.wait_for_function("!document.querySelector('dialog[open]')")
    if page.locator("#catalog").is_visible():
        page.locator("#catalog").click()
    for card in catalog["cards"]:
        if card["id"] in references:
            continue
        slug = card["id"]
        page.locator(f'#cards a[href^="#{slug}?"][href$="view=design"]').click()
        iframe = page.locator("#mount iframe").element_handle().content_frame()
        iframe.locator("[_echarts_instance_] canvas, [_echarts_instance_] svg").first.wait_for()
        assert iframe.evaluate("""() => [...document.querySelectorAll('[_echarts_instance_]')]
            .every(d => echarts.getInstanceByDom(d).getOption().backgroundColor.toLowerCase()==='#071127')""")
        assert not iframe.locator("[data-vi-error]").count()
        assert "gallery_expansion.py " + slug in page.locator("#explorer code").inner_text()
        page.keyboard.press("Escape")
        page.wait_for_function("!document.querySelector('dialog[open]')")
    page.locator("#actual").click()
    assert page.url.endswith("#recipes")
    page.reload()
    page.wait_for_selector("#cards.recipes img")
    studies = page.locator("#cards a")
    assert studies.count() == 12
    for study in studies.all():
        key = study.get_attribute("href").split("#")[1]
        assert study.get_attribute("href") == "../live/atlas.html#" + key
        assert study.locator("img").get_attribute("src") == "../images/showcase/"+key+".png"
    page.locator("#cards img").evaluate_all("imgs=>Promise.all(imgs.map(i=>{i.loading='eager';return i.decode()}))")
    page.locator("#catalog").click()
    page.locator("#cards img").evaluate_all("imgs=>Promise.all(imgs.map(i=>{i.loading='eager';return i.decode()}))")
    assert page.locator("#cards a").count() == len(catalog["cards"])
    for card in catalog["cards"]:
        recipe = page.locator(f'#cards a[href^="#{card["id"]}?"][href$="view=recipe"]')
        assert recipe.locator("img").get_attribute("src") == card["designImage"]
    assert page.get_by_role("button", name="Geography").is_visible()
    page.locator("input[type=search]").fill("monthly temperature")
    assert page.locator("#cards a").count() == 1
    page.locator("#art").click()
    assert page.locator("#cards a").count() == 1
    assert "view=design" in page.locator("#cards a").get_attribute("href")
    page.locator("input[type=search]").fill("no chart has this phrase")
    page.get_by_role("button", name="No matches. Show all live designs").click()
    assert page.locator("#cards a").count() == len(live_ids)
    page.locator("#actual").click()
    # The queued close for Tree must not consume a new Treemap deep link.
    page.evaluate("location.hash='tree'")
    page.wait_for_selector("dialog[open]")
    page.evaluate("""()=>{const modal=document.querySelector("dialog");
        modal.close(); location.hash="treemap?theme=studio";modal.onclose();}""")
    page.wait_for_function("document.querySelector('dialog[open] h2')?.textContent==='Treemap'")
    page.keyboard.press("Escape")
    failed = []
    for index, card in enumerate(catalog["cards"]):
        try:
            for name in card["samples"]:
                assert (SITE / "play" / name).is_file(), name
            guide, _, anchor = card["guide"].partition("#")
            target = SITE / "gallery" / guide
            assert target.is_file(), guide
            if anchor:
                assert f'id="{anchor}"' in target.read_text(encoding="utf8"), anchor
            theme = catalog["themes"][index % 32]
            page.evaluate("key=>location.hash=key", card["id"]+"?theme="+theme)
            page.wait_for_function("name=>document.querySelector('dialog[open] h2')?.textContent===name",arg=card["name"])
            plot = page.frame_locator("#mount iframe")
            plot.locator("canvas,svg").first.wait_for()
            if card.get("code"):
                assert page.locator('#explorer code.language-python[data-renderer="TextEngine"] .hljs-string').count()
                assert theme in page.locator("#explorer code").inner_text()
                page.locator("#r").click()
                assert page.locator('#explorer code.language-r[data-renderer="TextEngine"] .hljs-string').count()
                assert "Update(chart" in page.locator("#explorer code").inner_text()
            else:
                for lang in ["python", "r"]:
                    page.locator("#"+lang).click()
                    frame = page.locator("#mount iframe").element_handle().content_frame()
                    frame.locator("canvas,svg").first.wait_for()
                    assert frame.evaluate("document.documentElement.scrollHeight <= innerHeight+1"), lang
            assert not plot.locator("[data-vi-error]").count()
            assert not errors, errors
        except Exception as e:
            failed.append(card["name"])
            print(card["name"],str(e)[:300],errors[:2],flush=True)
        finally:
            errors.clear()
            page.keyboard.press("Escape")
            page.wait_for_function("!document.querySelector('dialog[open]')")
    page.locator("#actual").click()
    page.locator("#catalog").click()
    page.locator('#cards a[href^="#bars?"]').click()
    page.wait_for_selector('#mount iframe[src*="chart=designbars"]')
    for tab, export in (("r", "Export(chart,"), ("python", "pe.Export(chart,")):
        page.locator("#"+tab).click()
        rendered = page.locator('#explorer code[data-renderer="TextEngine"]')
        assert export in rendered.inner_text()
        assert rendered.locator(".hljs-string").count()
        with page.expect_download() as pending:
            page.locator("#save").click()
        assert pending.value.path().read_text("utf8") == rendered.text_content()+"\n"
        assert page.locator("#files a").get_attribute("download") == "studio-bars.json"
        assert "view=recipe" in page.url
    page.locator("#preview-mode").click()
    page.wait_for_url("**/*view=design")
    page.evaluate("location.hash='bars?theme=nocturne'")
    page.locator("#picker select").select_option("aurora")
    page.locator("#r").click()
    values = "1,2,3,4,5,6,123,8,9,10,11,12"
    page.locator("#edits input").fill(values)
    page.locator("#apply").click()
    page.wait_for_function("location.hash.includes('123')")
    for lang in ["r","python"]:
        page.locator("#"+lang).click()
        assert "6, 123, 8" in page.locator("#explorer code").inner_text()
    page.reload()
    page.frame_locator("#mount iframe").locator("canvas").first.wait_for()
    frame = page.locator("#mount iframe").element_handle().content_frame()
    assert frame.evaluate("""echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'))
        .getOption().dataset[0].source.amount[6]""") == 123
    with page.expect_download() as pending:
        page.locator("#files a").first.click()
    assert list(csv.DictReader(io.StringIO(pending.value.path().read_text())))[6]["amount"] == "123"
    page.locator("#pair").click()
    page.locator("#second").select_option("nocturne")
    page.frame_locator("#secondmount iframe").locator("canvas").first.wait_for()
    assert 'theme="nocturne"' in page.locator("#explorer code").inner_text()
    page.locator("#close").click()
    page.locator("#appearance").click()
    page.set_viewport_size({"width":390,"height":844})
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    assert not failed and not errors, (failed,errors)
    check_views(page, SITE)
    assert not errors, errors
    print("Verified 60 previews, 32 theme choices, language switching, numeric edits, URL replay and CSV.")


def check_views(page, site):
    page.set_viewport_size({"width":1120,"height":940})
    page.goto((site/"live/atlas.html").as_uri())
    assert "37 of 37" in page.locator("#result").inner_text()
    grid=page.frame_locator("#grid")
    assert grid.locator(".ag-row").first.inner_text().split() == ["MDW","122","1298","9.40","541","1114","48.56","39.16"]
    page.select_option("#origin","JFK")
    assert "JFK" in page.locator("#result").inner_text()
    assert page.evaluate("plot.getOption().series.length") > 36
    assert "of 18 destinations" in page.locator("#result").inner_text()
    assert page.locator('#atlas-app nav button:not([id^="card-"]):not([id^="daily-"])').count()==15
    assert page.locator('#atlas-app nav button[id^="card-"]').count()==12
    everyday = {"daily-sales":12,"daily-work":12,"daily-queue":16,"daily-spend":6}
    assert set(page.locator('#atlas-app nav button[id^="daily-"]').evaluate_all("bs=>bs.map(b=>b.id)")) == set(everyday)
    counts = dict(lines=52,bars=12,points=2031,heatmap=312,pie=6063,sankey=9,network=15,
                  candles=192,surface3d=192,calendar=365,treemap=7,distribution=182)
    for button in page.locator("#atlas-app nav button").all():
        button.click()
        page.wait_for_function("document.querySelector('#atlas-app nav [aria-current=true]').id===location.hash.slice(1)")
        key = button.get_attribute("id")
        if key in everyday:
            page.locator("#daily canvas").first.wait_for()
            page.click("#simple")
        else:
            host = "#map" if key == "corridors" else "#detail" if key.startswith("card-") else "#fieldPlot"
            page.locator(host+" canvas").first.wait_for()
            assert page.evaluate("h=>echarts.getInstanceByDom(document.querySelector(h)).getOption().series.length>0", host)
            assert page.locator("#atlas-app img").count() == 0
        page.locator("#grid").element_handle().content_frame().wait_for_url("**/recipes/"+page.evaluate("recipe")+".html")
        grid.locator('.ag-row').first.wait_for()
        count=int(grid.locator('#te-grid-host').get_attribute('data-full-count'))
        assert count>0
        if key == "climate":
            assert count == 1752
            assert grid.locator(".ag-row").nth(4).inner_text().split() == ["1880","May","5","-0.10"]
        if key in {"spread","carbon","power","terrain","flight"}:
            assert count == {"spread":624,"carbon":804,"power":9,"terrain":924,"flight":806}[key]
        if page.evaluate("!!data[key].live") and key not in {"terrain","power"}:
            field = page.locator("#fieldPlot")
            field.scroll_into_view_if_needed()
            box = field.bounding_box()
            x, y, label = page.evaluate("""()=>{
              const series=data[key].live.series;
              const s=key==="climate" ? series[151] : series.find(v=>v.atlasLabels||v.atlasLabel);
              const d=s.data[0];
              const [x,y]=fieldChart.convertToPixel({seriesIndex:series.indexOf(s)}, d.coords?.[0]||d.value||d);
              return [x/fieldChart.getWidth(), y/fieldChart.getHeight(), s.atlasLabels?.[0]||s.atlasLabel]
            }""")
            page.mouse.move(box["x"]+x*box["width"],box["y"]+y*box["height"])
            tip=page.locator("#reading")
            tip.wait_for()
            assert tip.text_content()==label, key
            if key=="climate":
                assert label.startswith("Jan 1880 · -0.19 °C")
                assert grid.locator(".ag-row").first.inner_text().split()==["1880","Jan","1","-0.19"]
        for lang in ['R','py']:
            page.locator('#'+lang).click()
            name=page.evaluate('recipe')+'.'+lang
            assert page.locator("pre code").text_content()==(site/"live/recipes"/name).read_text("utf8")
            assert page.locator("pre code span").count()>0
            assert page.locator("#script").get_attribute("download")==name
            if name.startswith("card-bars."):
                for control in ("script","inputs"):
                    with page.expect_download() as transfer:
                        page.click("#"+control)
                    item=transfer.value
                    assert item.path().read_text("utf8")==(site/"live/recipes"/item.suggested_filename).read_text("utf8")
        page.click('#records')
        if key in everyday:
            assert count == everyday[key]
            page.click("#native")
            for lang in ("R","py"):
                page.click("#"+lang)
                name=key+"-native."+lang
                assert page.locator("pre code").text_content()==(site/"live/recipes"/name).read_text("utf8")
                assert page.locator("#script").get_attribute("download")==name
                assert "NativeChart(" in page.locator("pre code").text_content()
            page.click("#simple")
            assert "NativeChart(" not in page.locator("pre code").text_content()
            page.click("#records")
        if button.get_attribute("id").startswith("card-"):
            family = button.get_attribute("id")[5:]
            assert count==counts[family]
            assert page.locator("#detail canvas").first.is_visible()
            if family=="bars":
                grid.get_by_text("Delayed",exact=True).first.click()
                grid.locator('.ag-row[row-index="0"]').filter(has_text="350").wait_for()
                grid.locator(".te-search").fill("907")
                grid.get_by_text("Export CSV",exact=True).click()
                with page.expect_download() as transfer:
                    grid.locator(".te-export-filtered").click()
                with transfer.value.path().open(encoding="utf-8-sig",newline="") as data:
                    assert list(csv.reader(data))[1:]==[["NYC","7","19","1732","907"]]
                page.locator("#detail").scroll_into_view_if_needed()
                box=page.locator("#detail").bounding_box()
                page.mouse.move(box["x"]+box["width"]*258/480,box["y"]+box["height"]*160/330)
                page.wait_for_function("document.querySelector('#detail').innerText.includes('Jul') && document.querySelector('#detail').innerText.includes('52')")
            assert page.evaluate("cardChart.getOption().series.length>0")
    page.click("#ocean")
    page.locator("#grid").element_handle().content_frame().wait_for_url("**/recipes/ocean.html")
    grid.locator(".te-search").fill("melissa")
    grid.locator(".te-visible-rows").select_option("100")
    page.click("#R")
    page.click("#records")
    assert grid.locator(".te-search").input_value()=="melissa"
    grid.locator(".ag-row").filter(has_text="165").first.wait_for()
    page.goto((site/"live/treasury/index.html").as_uri())
    page.wait_for_selector("#terms div")
    for button, text, index in zip(page.locator("#curve button").all(), ["Ten years yielded 44","Two years yielded 106","Ten years yielded 71"],[18,53,83]):
        button.click()
        assert text in page.locator("#answer").inner_text()
        assert page.evaluate("""echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'))
            .getOption().series[1].data[0][0]""")==index


if __name__ == "__main__":
    with sync_playwright() as pw:
        chromium = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        run(chromium)
        chromium.close()
