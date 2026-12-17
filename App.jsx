import { useEffect, useState } from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { supabase } from './lib/supabase';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import { LoaderCircle } from 'lucide-react';

export default function App(){
  const [session,setSession]=useState(null),[profile,setProfile]=useState(null),[loading,setLoading]=useState(true),[error,setError]=useState('');
  useEffect(()=>{
    if(!supabase){setError('Supabase is not configured. Copy .env.example to .env and add your project URL and anon key.');setLoading(false);return;}
    let alive=true;
    supabase.auth.getSession().then(async({data})=>{if(alive){setSession(data.session); if(data.session) await loadProfile(data.session.user.id); else setLoading(false);}});
    const {data:{subscription}}=supabase.auth.onAuthStateChange(async(_event,s)=>{setSession(s); if(s) await loadProfile(s.user.id); else {setProfile(null);setLoading(false);}});
    async function loadProfile(id){
      const {data,error}=await supabase.from('profiles').select('*').eq('id',id).single();
      if(!alive)return;
      if(error){setError('Your account has no SchoolHub profile yet. Ask the school administrator to create your profile.');setProfile(null);}
      else {setProfile(data);setError('');}
      setLoading(false);
    }
    return()=>{alive=false;subscription.unsubscribe();};
  },[]);
  if(loading)return <div className="loader"><LoaderCircle className="spin"/> Loading SchoolHub…</div>;
  if(!supabase)return <div className="setup"><h1>SchoolHub setup required</h1><p>{error}</p><p>Read README.md for setup instructions.</p></div>;
  return <Routes><Route path="/login" element={session?<Navigate to="/" replace/>:<Login/>}/><Route path="/*" element={session&&profile?<Dashboard profile={profile}/>:session?<div className="setup"><h2>Profile setup required</h2><p>{error}</p><button onClick={()=>supabase.auth.signOut()}>Sign out</button></div>:<Navigate to="/login" replace/>}/></Routes>;
}