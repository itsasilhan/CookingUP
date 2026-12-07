import{mkdir,cp,rm}from'node:fs/promises';
await rm('dist',{recursive:true,force:true});await mkdir('dist');
for(const p of ['index.html','styles.css','config.js','assets','js'])await cp(p,`dist/${p}`,{recursive:true});
console.log('Built static site in dist/');
