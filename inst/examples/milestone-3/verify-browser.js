// playwright-cli run-code (Get-Content -Raw verify-browser.js)
// Load one exported ordinary bento layout first; this verifies placement, not all families.
async page => {
  const read = () => [...document.querySelectorAll('.visualizationintelligence')].map(el => {
    const chart = VisualizationIntelligence.getChart(el.id);
    return {id:el.id,engine:chart.id,stage:VisualizationIntelligence.state(el.id).stage,
            rect:el.getBoundingClientRect().toJSON()};
  });
  await page.waitForFunction(() => document.querySelector('.visualizationintelligence') &&
    [...document.querySelectorAll('.visualizationintelligence')].every(el => VisualizationIntelligence.state(el.id).stage === 'render_finished'));
  const original = await page.evaluate(read);
  const records = [];
  for (const width of [1420,820,390]) {
    await page.mouse.move(0,0);
    await page.setViewportSize({width,height:1000});
    await page.waitForFunction(() => [...document.querySelectorAll('.visualizationintelligence')].every(el => VisualizationIntelligence.state(el.id).stage === 'render_finished'));
    const current = await page.evaluate(read);
    if (current.some((x,i) => x.engine !== original[i].engine || x.rect.width < 100 || x.rect.height < 100)) throw Error('engine/size differs');
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth > innerWidth + 2);
    if (overflow) throw Error('horizontal overflow');
    records.push({width,charts:current});
  }
  return records;
}
