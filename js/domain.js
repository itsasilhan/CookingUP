export const ALLERGENS=['Milk','Eggs','Peanuts','Tree nuts','Wheat','Soy','Fish','Shellfish','Sesame'];
export const splitIngredients=s=>[...new Set(String(s).split(/[,\n]/).map(x=>x.trim().toLowerCase()).filter(Boolean))];
export function eligible(recipe,profile,context){
 if(!recipe.verified||!recipe.allergens_complete)return false;
 if(recipe.total_minutes>Number(context.minutes))return false;
 if(recipe.allergens.some(a=>profile.allergies.includes(a)))return false;
 if(recipe.ingredients.some(i=>profile.dislikes.includes(i.name.toLowerCase())))return false;
 if(context.diet&& !recipe.diets.includes(context.diet))return false;
 if(context.cuisine&&recipe.cuisine!==context.cuisine)return false;
 return true;
}
export function missing(recipe,onHand){return onHand===null?null:recipe.ingredients.filter(i=>!onHand.includes(i.name.toLowerCase()));}
export function rank(recipes,profile,onHand){return [...recipes].sort((a,b)=>score(b)-score(a));function score(r){return r.ingredients.reduce((n,i)=>n+(onHand?.includes(i.name.toLowerCase())?3:0)+(profile.favourites.includes(i.name.toLowerCase())?1:0),0);}}
export const escapeHtml=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
