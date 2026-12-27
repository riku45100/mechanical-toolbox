ALTER PUBLICATION supabase_realtime DROP TABLE public.mer_switchgear;
CREATE FUNCTION public.notify_mer_change() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$ BEGIN IF exists(SELECT 1 FROM changed_rows) THEN PERFORM realtime.send('{}'::jsonb,'changed','mer:ce1',true); END IF; RETURN NULL; END; $$;
REVOKE EXECUTE ON FUNCTION public.notify_mer_change() FROM public,anon,authenticated;
CREATE TRIGGER mer_changed AFTER UPDATE ON public.mer_switchgear REFERENCING NEW TABLE AS changed_rows FOR EACH STATEMENT EXECUTE FUNCTION public.notify_mer_change();
CREATE POLICY mer_private_notifications ON realtime.messages FOR SELECT TO authenticated USING (realtime.topic()='mer:ce1' AND (select public.mer_has_access()));