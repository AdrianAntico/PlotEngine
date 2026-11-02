async page=>{
 const names=['studio','nocturne','editorial','aurora','copper','ink','laboratory','fieldnotes','blueprint','observatory','clinical','journal','gazette','folio','atlas','letterpress','contrast-light','contrast-dark','signal','vellum','swiss','graphite','silence','porcelain','linen','arctic','slate','velvet','ember','circuit','bauhaus','orchid'];
 const records=[];await page.setViewportSize({width:1200,height:1200});
 for(const name of names){await page.goto(`http://127.0.0.1:8876/views/python/theme_${name}.html`);await page.waitForTimeout(700);await page.screenshot({path:`output/playwright/visual-excellence/theme-${name}.png`,fullPage:true});records.push({name,charts:await page.locator('.visualizationintelligence').count()});}
 return records;
}
