const {Client}=require('pg');
const {KubernetesLessonsService}=require('/app/dist/kubernetes-lessons/kubernetes-lessons.service');
(async()=>{
const c=new Client({host:process.env.DB_HOST,user:process.env.DB_USERNAME,password:process.env.DB_PASSWORD,database:process.env.DB_NAME}); await c.connect();
const ds={query:async(q,p)=>(await c.query(q,p)).rows,transaction:async fn=>{await c.query('BEGIN');try{return await fn(ds)}finally{await c.query('ROLLBACK')}}};
const s=new KubernetesLessonsService(ds);
const rows=await ds.query("SELECT a.id, l.id AS lesson_id, left(l.name,3) AS code FROM assessment a JOIN lesson l ON l.id=a.lesson_id JOIN category c ON c.id=l.category_id WHERE c.name='kubernetes' AND a.type=2 ORDER BY l.name");
const requests={K01:['inspect-workload','mad4shell-unsafe'],K02:['read-secret','mad-k02-proof'],K03:['read-config-map','env-lesson'],K04:['dry-run-privileged-pod'],K05:['probe-service','mad-keycloak:8080'],K06:['inspect-ingress-route','dashboard'],K07:['probe-kubelet'],K08:['request-metadata','mad-k08-metadata:8080'],K09:['inspect-workload-identities'],K10:['inspect-api-server-audit']};
const answers={};
for(const [code,[action,target]] of Object.entries(requests)){const result=await s.explore(code,action,target,true);answers[code]=code==='K07'?result.proof:result.flag;if(code!=='K07'&&!String(result.flag||'').startsWith('MADGOAT{'))throw Error(code+' internal proof lookup failed');}
for(const r of rows){const result=await s.verify(r.id,'madgoat-deployment-validation',[answers[r.code]]); console.log(r.code,JSON.stringify(result)); const wrong=await s.verify(r.id,'madgoat-deployment-validation',['incorrect-proof']); if(wrong.isCorrect)throw Error(r.code+' accepted wrong proof');}
for(const r of rows){for(const fn of [()=>s.assertLegacyAssessmentWrite(r.id),()=>s.assertLegacyLessonWrite(r.lesson_id)]){try{await fn();throw Error('Legacy bypass accepted')}catch(e){if(e.getStatus?.()!==403)throw e}}}
process.env.DEPLOYMENT_KIND='compose';
for(const r of rows){try{await s.verify(r.id,'madgoat-deployment-validation',[answers[r.code]]);throw Error('Compose write allowed')}catch(e){if(e.getStatus?.()!==403)throw e}}
console.log('Nine flags and the K07 status proof accepted; wrong proofs rejected; legacy progress writes blocked; Compose submissions forbidden.'); await c.end();
})().catch(e=>{console.error(e.message);process.exit(1)});
