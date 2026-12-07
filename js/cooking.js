import{escapeHtml as e}from'./domain.js';

export function cookingSteps(recipe){
 if(Array.isArray(recipe.cooking_steps)&&recipe.cooking_steps.length)return recipe.cooking_steps;
 return recipe.steps.map((text,index)=>({title:`Step ${index+1}`,text,image:recipe.image+'.jpg',image_alt:`Illustrative serving suggestion for ${recipe.title}`,ingredients:[]}));
}
export function cookingGuide(recipe){
 const steps=cookingSteps(recipe);
 return `<div class="cooking-guide"><aside class="panel step-sidebar"><h3>${e(recipe.title)}</h3><nav class="step-nav" aria-label="Recipe steps">${steps.map((s,i)=>`<button type="button" class="step-tab ${i===0?'current':''}" data-step-target="${i}" ${i===0?'aria-current="step"':''} aria-controls="cooking-step-${i}"><span>${i+1}.</span> ${e(s.title)}</button>`).join('')}</nav></aside><div class="step-content">${steps.map((s,i)=>`<article class="cooking-step" id="cooking-step-${i}" aria-labelledby="step-title-${i}" ${i===0?'':'hidden'}><p class="eyebrow">Step ${i+1} of ${steps.length}</p><h3 id="step-title-${i}" tabindex="-1">${e(s.title)}</h3><img class="step-photo" src="assets/${e(s.image||recipe.image+'.jpg')}" alt="${e(s.image_alt||'Illustrative cooking photograph')}" width="1100" height="700" loading="lazy"><p class="step-description">${e(s.text)}</p>${s.ingredients?.length?`<div class="step-ingredients"><h4>For this step</h4><ul>${s.ingredients.map(item=>`<li>${e(item.name)} <span>${e(item.amount)}</span></li>`).join('')}</ul></div>`:'<p class="muted">Keep the recipe ingredient list nearby.</p>'}<div class="step-actions">${i?`<button type="button" class="secondary" data-step-target="${i-1}">Previous step</button>`:''}${i<steps.length-1?`<button type="button" data-step-target="${i+1}">Next: ${e(steps[i+1].title.toLowerCase())}</button>`:'<a class="button" href="#recipe-overview">Back to recipe</a>'}</div></article>`).join('')}<p class="step-photo-credit">Preparation photos are illustrative. Pasta-stage images are AI-generated; follow the written instructions and ingredient list.</p><p id="step-status" class="sr-only" aria-live="polite"></p></div></div>`;
}
export function bindCookingGuide(root){
 root.querySelectorAll('[data-step-target]').forEach(button=>button.addEventListener('click',()=>{
 const step=Number(button.dataset.stepTarget);
 root.querySelectorAll('.cooking-step').forEach((article,i)=>article.hidden=i!==step);
 root.querySelectorAll('.step-tab').forEach((tab,i)=>{tab.classList.toggle('current',i===step);if(i===step)tab.setAttribute('aria-current','step');else tab.removeAttribute('aria-current');});
 const title=root.querySelector(`#step-title-${step}`);title?.focus({preventScroll:true});
 root.querySelector('#step-status').textContent=`Step ${step+1}: ${title?.textContent}`;
 root.querySelector('.step-content').scrollIntoView({behavior:matchMedia('(prefers-reduced-motion: reduce)').matches?'instant':'smooth',block:'start'});
 }));
 root.querySelector('a[href="#recipe-overview"]')?.addEventListener('click',ev=>{ev.preventDefault();document.querySelector('.detail')?.scrollIntoView({behavior:matchMedia('(prefers-reduced-motion: reduce)').matches?'instant':'smooth',block:'start'});});
}
