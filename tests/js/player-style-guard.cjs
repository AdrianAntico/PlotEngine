const fs=require('fs'),vm=require('vm'),assert=require('assert');
const path=require('path').resolve(__dirname,'../../inst/htmlwidgets/lib/vi-live/vi-player.js');
const text=fs.readFileSync(path,'utf8');const body=text.slice(text.indexOf(' function checkStyles('),text.indexOf(' function restyle('));
const check=vm.runInNewContext('('+body.trim()+')');const passed=[];
for(const path of [['xAxis','splitLine','lineStyle','type'],['yAxis','0','axisLine','lineStyle','type'],['xAxis3D','minorSplitLine','lineStyle','type'],['media','0','option','yAxis','0','axisTick','lineStyle','type']]){
 for(const value of ['solid','dashed','dotted']){check([{path,value}]);passed.push({path,value,result:'accepted'});}
 check([{path,remove:true}]);passed.push({path,result:'removal accepted'});
 for(const value of ['log','value',3,['dashed'],{data:[1]},null])assert.throws(()=>check([{path,value}]),/VI_FRAME_STYLE/);
}
for(const path of [['xAxis','type'],['xAxis','0','type'],['yAxis3D','type'],['series','0','data'],['dataset','0','source'],['series','0','encode'],['xAxis','data'],['media','0','option','xAxis','type'],['xAxis','__proto__','lineStyle','type'],['xAxis','nameTextStyle','lineStyle','type']])assert.throws(()=>check([{path,value:'solid'}]),/VI_FRAME_STYLE/);
assert.throws(()=>check([{path:['xAxis'],value:{splitLine:{lineStyle:{type:'solid'}}}}]),/VI_FRAME_STYLE/);
check([{path:['series','0','lineStyle','color'],value:'#112233'}]);
console.log(JSON.stringify({accepted:passed,negative_cases:35,scientific_guards:'preserved',scope:'Exact existing checkStyles function, isolated Node execution; actual browser evidence separate'},null,2));
