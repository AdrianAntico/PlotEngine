async page=>{
 const results=[];
 for(const provider of ['r','python'])for(const width of [1200,390])for(const family of ['composition_grid','composition_asymmetric','composition_tabs','composition_sections','composition_nested']){
  await page.setViewportSize({width,height:800});const errors=[];const onerr=e=>errors.push(String(e));page.on('pageerror',onerr);
  await page.goto(`http://127.0.0.1:8876/views/${provider}/${family}.html`);await page.waitForTimeout(1800);
  const tabs=page.getByRole('tab');if(await tabs.count()>1){await tabs.nth(1).click();await page.waitForTimeout(300);}
  const summary=page.locator('summary');if(await summary.count()>1){await summary.nth(1).click();await page.waitForTimeout(300);}
  await page.screenshot({path:`output/playwright/visual-acceptance/${provider}-${family}-${width}.png`,fullPage:true});
  results.push({provider,width,family,errors,...await page.evaluate(()=>({overflow:document.documentElement.scrollWidth>innerWidth,mounted:[...document.querySelectorAll('.visualizationintelligence')].map(el=>({width:el.clientWidth,height:el.clientHeight,instance:!!echarts.getInstanceByDom(el)}))}))});page.off('pageerror',onerr);
 }
 for(const width of [1200,390])for(const family of ['lines','bars','areas','points','pie','areas_chatgpt','areas_royal']){
  await page.setViewportSize({width,height:800});await page.goto(`http://127.0.0.1:8876/views/autoplots/${family}.html`);await page.waitForTimeout(1800);
  await page.locator('.echarts4r').first().screenshot({path:`output/playwright/visual-acceptance/autoplots-${family}-${width}.png`});
 }
 for(const provider of ['r','python'])for(const family of ['areas_journal','areas_aurora']){
  await page.setViewportSize({width:1200,height:800});await page.goto(`http://127.0.0.1:8876/views/${provider}/${family}.html`);await page.waitForTimeout(1800);
  await page.locator('.visualizationintelligence').first().screenshot({path:`output/playwright/visual-acceptance/${provider}-${family}-1200.png`});
 }
 return results;
}
