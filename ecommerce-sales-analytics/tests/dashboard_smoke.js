const fs=require('fs'),vm=require('vm'),assert=require('assert');
const elements={};const element=s=>elements[s]??(elements[s]={innerHTML:'',handlers:{},addEventListener(t,h){this.handlers[t]=h}});
let buttons=[];
global.window={};
global.document={querySelector:element,querySelectorAll(s){if(s==='[data-tab]'){buttons=[...element('#nav').innerHTML.matchAll(/data-tab="([^"]+)"/g)].map(m=>({dataset:{tab:m[1]},addEventListener(t,h){this.handler=h}}));return buttons;}return[];}};
vm.runInThisContext(fs.readFileSync('docs/data/dashboard-data.js','utf8'));
vm.runInThisContext(fs.readFileSync('docs/app.js','utf8'));
assert(element('#main').innerHTML.includes('₹198.49 Cr'));
element('#year').handlers.change({target:{value:'2025'}});
assert(element('#main').innerHTML.includes('₹90.18 Cr'));
for(const tab of ['Customers','Products','Operations','Marketing','Data quality','Overview']){
 buttons.find(b=>b.dataset.tab===tab).handler();
 assert(element('#main').innerHTML.includes('<h2>'));
 if(tab==='Products')element('#metric').handlers.change({target:{value:'gross_profit'}});
}
console.log('Dashboard logic: all six tabs, year filter, metric filter passed. Visual browser rendering not tested.');
