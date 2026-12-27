REVOKE ALL ON public.mer_switchgear,public.mer_events,public.mer_members,public.profiles FROM anon,authenticated;
GRANT SELECT ON public.mer_switchgear,public.mer_events,public.mer_members TO authenticated;
GRANT SELECT,UPDATE ON public.profiles TO authenticated;
ALTER POLICY mer_members_read_own ON public.mer_members USING (email=lower((select auth.jwt())->>'email'));
ALTER FUNCTION public.mer_has_access() SECURITY INVOKER;
CREATE FUNCTION public.validate_mer_storage() RETURNS trigger LANGUAGE plpgsql SET search_path='' AS $$
DECLARE b jsonb; pair record;
BEGIN
 IF TG_TABLE_NAME='mer_switchgear' THEN
  FOR b IN SELECT value FROM jsonb_array_elements(NEW.breakers) LOOP
   FOR pair IN SELECT key,value FROM jsonb_each(b) LOOP
    IF pair.key NOT IN ('id','state','lockNo','notes','permitRef','isolatedAt','isolator','engineer','lockSerial') OR jsonb_typeof(pair.value)<>'string' OR length(pair.value#>>'{}')>5000 THEN RAISE EXCEPTION 'Invalid breaker field'; END IF;
   END LOOP;
  END LOOP;
 ELSE
  IF jsonb_typeof(NEW.payload) IS DISTINCT FROM 'object' OR coalesce(NEW.payload->>'from','') NOT IN ('Closed','Open','LOTO') OR coalesce(NEW.payload->>'to','') NOT IN ('Closed','Open','LOTO') THEN RAISE EXCEPTION 'Invalid event state'; END IF;
  FOR pair IN SELECT key,value FROM jsonb_each(NEW.payload) LOOP
   IF jsonb_typeof(pair.value)<>'string' OR length(pair.value#>>'{}')>5000 THEN RAISE EXCEPTION 'Invalid event field'; END IF;
  END LOOP;
 END IF;
 RETURN NEW;
END; $$;
REVOKE EXECUTE ON FUNCTION public.validate_mer_storage() FROM public,anon,authenticated;
CREATE TRIGGER mer_snapshot_validation BEFORE INSERT OR UPDATE ON public.mer_switchgear FOR EACH ROW EXECUTE FUNCTION public.validate_mer_storage();
CREATE TRIGGER mer_event_validation BEFORE INSERT OR UPDATE ON public.mer_events FOR EACH ROW EXECUTE FUNCTION public.validate_mer_storage();
DO $$ BEGIN
 IF public.mer_has_access() THEN RAISE EXCEPTION 'Anonymous access unexpectedly allowed'; END IF;
 IF has_table_privilege('anon','public.mer_switchgear','SELECT') OR has_table_privilege('anon','public.mer_events','SELECT') THEN RAISE EXCEPTION 'Anonymous data privileges unexpectedly allowed'; END IF;
 IF has_table_privilege('authenticated','public.mer_switchgear','UPDATE') OR has_table_privilege('authenticated','public.mer_events','INSERT') THEN RAISE EXCEPTION 'Direct writes must be denied'; END IF;
END; $$;