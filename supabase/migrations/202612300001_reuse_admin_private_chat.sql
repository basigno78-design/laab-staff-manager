-- Reuse an existing one-to-one admin/instructor thread instead of creating duplicates.
-- Existing messages and duplicate historical threads are intentionally left untouched.
CREATE OR REPLACE FUNCTION public.admin_create_message_thread(p_thread_type text, p_profile_id uuid DEFAULT NULL::uuid, p_subject text DEFAULT NULL::text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path TO ''
AS $function$
declare v_admin public.profiles%rowtype; v_thread_id uuid; v_target public.profiles%rowtype;
begin
 select * into v_admin from public.profiles where auth_user_id=auth.uid() and is_active=true and role='admin' limit 1;
 if v_admin.id is null then raise exception 'Solo l’amministratrice può creare conversazioni.'; end if;
 if p_thread_type not in ('staff_group','private','social_private','social_staff_group') then raise exception 'Tipo conversazione non valido.'; end if;
 if p_thread_type in ('private','social_private','social_staff_group') then
  if p_profile_id is null then raise exception 'Seleziona il profilo destinatario.'; end if;
  select * into v_target from public.profiles where id=p_profile_id and studio_id=v_admin.studio_id and is_active=true
    and ((p_thread_type='private' and role='instructor') or (p_thread_type in ('social_private','social_staff_group') and role='social_manager')) limit 1;
  if v_target.id is null then raise exception 'Profilo destinatario non valido o non attivo.'; end if;
 end if;
 if p_thread_type in ('staff_group','social_staff_group') then
  select id into v_thread_id from public.message_threads where studio_id=v_admin.studio_id and thread_type=p_thread_type order by created_at asc limit 1;
  if v_thread_id is not null then return v_thread_id; end if;
 elsif p_thread_type='private' then
  select t.id into v_thread_id from public.message_threads t
   where t.studio_id=v_admin.studio_id and t.thread_type='private'
    and exists(select 1 from public.message_thread_members m where m.thread_id=t.id and m.profile_id=v_admin.id)
    and exists(select 1 from public.message_thread_members m where m.thread_id=t.id and m.profile_id=v_target.id)
    and (select count(*) from public.message_thread_members m where m.thread_id=t.id)=2
   order by (select count(*) from public.messages x where x.thread_id=t.id) desc, t.created_at asc limit 1;
  if v_thread_id is not null then return v_thread_id; end if;
 end if;
 insert into public.message_threads(studio_id,thread_type,subject,created_by)
 values(v_admin.studio_id,p_thread_type,case when p_thread_type='staff_group' then 'Chat istruttrici' when p_thread_type='social_staff_group' then 'Istruttrici + Social Media Manager' else coalesce(nullif(trim(p_subject),''),v_target.full_name) end,v_admin.id)
 returning id into v_thread_id;
 insert into public.message_thread_members(thread_id,profile_id) values(v_thread_id,v_admin.id);
 if p_thread_type='staff_group' then
  insert into public.message_thread_members(thread_id,profile_id) select v_thread_id,id from public.profiles where studio_id=v_admin.studio_id and is_active=true and role='instructor' and id<>v_admin.id on conflict do nothing;
 elsif p_thread_type='social_staff_group' then
  insert into public.message_thread_members(thread_id,profile_id) select v_thread_id,id from public.profiles where studio_id=v_admin.studio_id and is_active=true and role='instructor' on conflict do nothing;
  insert into public.message_thread_members(thread_id,profile_id) values(v_thread_id,v_target.id) on conflict do nothing;
 else
  insert into public.message_thread_members(thread_id,profile_id) values(v_thread_id,v_target.id) on conflict do nothing;
 end if;
 return v_thread_id;
end; $function$;
