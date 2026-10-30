// Run against a mounted default Cartesian header after genuine native finish.
// The browser harness supplies its own fixture and opens the public export.
async function headerFitContract(page) {
  const result=await page.evaluate(()=>{
    const el=document.querySelector('.visualizationintelligence');
    const chart=VisualizationIntelligence.getChart(el.id);
    if(!chart.getZr().animation.isFinished())throw Error('Native geometry animation still pending');
    function rect(node){
      if(node.getComputedTransform)node.getComputedTransform();
      const r=node.getBoundingRect(),p=node.transformCoordToGlobal(r.x,r.y);
      return {x:p[0],y:p[1],w:r.width,h:r.height};
    }
    const title=chart.getViewOfComponentModel(chart.getModel().getComponent('title'));
    const toolbox=chart.getViewOfComponentModel(chart.getModel().getComponent('toolbox'));
    const texts=[];title.group.traverse(node=>{if(node.type==='text' && node.style.text)texts.push({text:node.style.text,rect:rect(node)});});
    const tools=toolbox?toolbox.group.children().filter(node=>node.__title).map(rect):[];
    const axisLabels=[];chart.getViewOfComponentModel(chart.getModel().getComponent('yAxis')).group.traverse(node=>{if(node.type==='text')axisLabels.push(rect(node));});
    return {width:chart.getWidth(),engine:chart.id,stage:VisualizationIntelligence.state(el.id).stage,texts,tools,axisLabels,grid:chart.getModel().getComponent('grid').coordinateSystem.getRect()};
  });
  if(result.stage!=='render_finished')throw Error('Header has no genuine native finish');
  function intersects(a,b){return a.x<b.x+b.w-.5&&a.x+a.w>b.x+.5&&a.y<b.y+b.h-.5&&a.y+a.h>b.y+.5;}
  for(const item of result.texts){
    const r=item.rect;
    if(r.x<-.5||r.x+r.w>result.width+.5)throw Error('Default header clips horizontally');
    if(r.y+r.h>result.grid.y+.5)throw Error('Default header crosses scientific plot');
    if(result.tools.some(tool=>intersects(r,tool)))throw Error('Default header intersects native tool');
    if(result.axisLabels.some(label=>intersects(r,label)))throw Error('Header intersects scientific axis label');
  }
  return result;
}
if(typeof module!=='undefined')module.exports=headerFitContract;
