// Fineract adapter: use existing active INR savings accounts, configured by operator.
const base=process.env.FINERACT_URL;const ids=(process.env.BANK_ACCOUNTS||'').split(',').map(Number);
async function api(p,body){if(!base)throw Error('Fineract not configured');const r=await fetch(base.replace(/\/$/,'')+p,{method:body?'POST':'GET',headers:{Authorization:'Basic '+Buffer.from((process.env.BANK_USER||'mifos')+':'+(process.env.BANK_PASSWORD||'password')).toString('base64'),'Fineract-Platform-TenantId':process.env.BANK_TENANT||'default','Content-Type':'application/json'},body:body?JSON.stringify(body):undefined});if(!r.ok)throw Error('Fineract '+r.status+' '+await r.text());return r.json();}
async function account(i){if(!ids[i])throw Error('Missing BANK_ACCOUNTS mapping');return api('/savingsaccounts/'+ids[i]);}
async function transfer(from,to,amount,ref){const a=await account(from),b=await account(to);return api('/accounttransfers',{fromOfficeId:(a.officeId ?? 1),fromClientId:a.clientId,fromAccountType:2,fromAccountId:ids[from],toOfficeId:(b.officeId ?? 1),toClientId:b.clientId,toAccountType:2,toAccountId:ids[to],transferDate:new Date().toISOString().slice(0,10),transferAmount:amount,transferDescription:ref,dateFormat:'yyyy-MM-dd',locale:'en'});}
module.exports={account,transfer};

