const fs=require('node:fs'),assert=require('node:assert/strict');
const html=fs.readFileSync('build/EverLynx-Builder.html','utf8');
const code=html.split('<script>')[1].split('const input=document')[0];
const {identify,build}=Function(code+';return {identify,build}')();
(async()=>{
 const bios=fs.readFileSync(process.argv[2]);
 assert.equal(await identify(bios),'e4ed47fae31693e016b081c6bda48da5b70d7ccb');
 await assert.rejects(identify(bios.slice(1)),/512/);
 await assert.rejects(identify(Buffer.alloc(512)),/Unknown/);
 const template=Buffer.from(html.match(/atob\('([^']+)/)[1],'base64');
 assert(!template.includes(bios));
 fs.writeFileSync('build/private/builder-test.zip',build(bios));
 console.log('PASS BIOS validation, invalid size and unknown image rejected, no BIOS in template');
})();
