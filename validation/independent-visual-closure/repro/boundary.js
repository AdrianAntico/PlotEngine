async page=>{
 const results=[];
 for(const host of ['r','python']){
  await page.goto(`http://127.0.0.1:8876/.qualification/closure/browser/boundary/${host}/heat-precision/index.html`);await page.waitForSelector('[_echarts_instance_]');
  results.push(await page.evaluate(host=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),f=c.getOption().series[0].label.formatter;const v=[Number.MAX_VALUE,-Number.MAX_VALUE,Number.MIN_VALUE,-0,1/3];const labels=v.map(x=>f({value:[0,0,x]}));if(labels.some(x=>/Infinity|NaN/.test(x)))throw Error('Invalid finite reading');if(labels[0]!=='\u22481.798e308'||labels[1]!=='\u2248-1.798e308'||labels[2]!=='5e-324'||labels[3]!=='-0'||labels[4]!=='\u22480.3333')throw Error('Reading mismatch');return {host,labels};},host));
 }
 return results;
}
