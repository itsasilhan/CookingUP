import{test}from'node:test';import assert from'node:assert/strict';import{eligible,missing,splitIngredients,rank,escapeHtml}from'../js/domain.js';
const base={id:'a',verified:true,allergens_complete:true,total_minutes:20,allergens:['Wheat'],ingredients:[{name:'pasta'},{name:'tomato'},{name:'peanuts',optional:true}],diets:['Vegetarian'],cuisine:'Italian'};
const p={allergies:[],dislikes:[],favourites:[]},c={minutes:30,diet:'',cuisine:''};
test('never accepts unverified or incomplete recipes',()=>{assert.equal(eligible({...base,verified:false},p,c),false);assert.equal(eligible({...base,allergens_complete:false},p,c),false);});
test('hard exclusions include optional toppings and cannot be overridden by time',()=>{const r={...base,allergens:['Wheat','Peanuts']};assert.equal(eligible(r,{...p,allergies:['Peanuts']},{...c,minutes:60}),false);});
test('dislikes and time are hard filters',()=>{assert.equal(eligible(base,{...p,dislikes:['tomato']},c),false);assert.equal(eligible(base,p,{...c,minutes:15}),false);});
test('missing inventory differs from explicitly empty inventory',()=>{assert.equal(missing(base,null),null);assert.equal(missing(base,[]).length,3);assert.deepEqual(missing(base,['pasta','tomato']).map(i=>i.name),['peanuts']);});
test('normalizes manual ingredient input and safely escapes content',()=>{assert.deepEqual(splitIngredients(' Tomato, tomato\n basil '),['tomato','basil']);assert.equal(escapeHtml('<script>'), '&lt;script&gt;');});
test('ranks available ingredients without altering records',()=>{const b={...base,id:'b',ingredients:[{name:'rice'}]};const input=[base,b];assert.equal(rank(input,p,['rice'])[0].id,'b');assert.equal(input[0].id,'a');});
