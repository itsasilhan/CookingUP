const config=window.COOKINGUP_CONFIG||{};
export const configured=Boolean(config.supabaseUrl&&config.supabasePublishableKey);
let client;
export function db(){if(!configured)throw Error('Account services are not connected yet. You can explore sample recipes below.');if(!window.supabase)throw Error('Account services could not load. Please check your connection and reload.');return client??=window.supabase.createClient(config.supabaseUrl,config.supabasePublishableKey,{auth:{detectSessionInUrl:true,persistSession:true,autoRefreshToken:true}});}
export async function user(){if(!configured)return null;const{data,error}=await db().auth.getUser();if(error){if(error.status===400||error.status===401||error.name==='AuthSessionMissingError')return null;throw error;}return data.user;}
export async function rpc(name,args={}){const{data,error}=await db().rpc(name,args);if(error)throw error;return data;}
export async function getProfile(){const{data,error}=await db().from('profiles').select('display_name,allergies,dislikes,favourites,no_allergies_confirmed').maybeSingle();if(error)throw error;return data;}
export async function saveProfile(profile){const u=await user();if(!u)throw Error('Please sign in first.');const{error}=await db().from('profiles').upsert({...profile,user_id:u.id});if(error)throw error;}
