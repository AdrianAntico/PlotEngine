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
    assert page.locator("#cards a").count() == len(catalog["cards"])
    page.locator("#actual").click()
    page.locator("#cards img").evaluate_all("imgs=>Promise.all(imgs.map(i=>{i.loading='eager';return i.decode()}))")
    page.locator("#art").click()
    page.locator("input[type=search]").fill("monthly temperature")
    assert page.locator("#cards a").count() == 1
    page.locator("#groups button").first.click()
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
                assert theme in page.locator("#explorer code").inner_text()
                page.locator("#r").click()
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
    page.locator('#cards a[href^="#bars?"]').click()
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
    print("Verified 60 previews, 32 theme choices, language switching, numeric edits, URL replay and CSV.")


if __name__ == "__main__":
    with sync_playwright() as pw:
        chromium = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        run(chromium)
        chromium.close()
