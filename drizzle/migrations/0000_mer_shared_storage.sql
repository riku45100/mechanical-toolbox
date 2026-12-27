CREATE TABLE public.profiles (id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE, display_name text NOT NULL DEFAULT '');
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY profiles_read_own ON public.profiles FOR SELECT TO authenticated USING (id = (select auth.uid()));
CREATE POLICY profiles_update_own ON public.profiles FOR UPDATE TO authenticated USING (id = (select auth.uid())) WITH CHECK (id = (select auth.uid()));
CREATE FUNCTION public.create_mer_profile() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$ BEGIN INSERT INTO public.profiles(id,display_name) VALUES (NEW.id,coalesce(NEW.raw_user_meta_data->>'display_name',NEW.raw_user_meta_data->>'full_name','')); RETURN NEW; END; $$;
REVOKE EXECUTE ON FUNCTION public.create_mer_profile() FROM public,anon,authenticated;
CREATE TRIGGER mer_profile_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.create_mer_profile();
INSERT INTO public.profiles(id,display_name) SELECT id,coalesce(raw_user_meta_data->>'display_name',raw_user_meta_data->>'full_name','') FROM auth.users ON CONFLICT DO NOTHING;
CREATE TABLE public.mer_members (email text PRIMARY KEY CHECK(email = lower(trim(email))));
GRANT SELECT ON public.mer_members TO authenticated;
GRANT ALL ON public.mer_members TO service_role;
ALTER TABLE public.mer_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY mer_members_read_own ON public.mer_members FOR SELECT TO authenticated USING(email = lower((select auth.jwt()->>'email')));
CREATE FUNCTION public.mer_has_access() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$ SELECT (select auth.uid()) IS NOT NULL AND exists(SELECT 1 FROM public.mer_members WHERE email = lower((select auth.jwt()->>'email'))); $$;
REVOKE EXECUTE ON FUNCTION public.mer_has_access() FROM public,anon;
GRANT EXECUTE ON FUNCTION public.mer_has_access() TO authenticated,service_role;
CREATE TABLE public.mer_switchgear (id text PRIMARY KEY CHECK(id='ce1'), breakers jsonb NOT NULL CHECK(jsonb_typeof(breakers)='array'), version integer NOT NULL DEFAULT 0, updated_at timestamptz NOT NULL DEFAULT now());
GRANT SELECT ON public.mer_switchgear TO authenticated;
GRANT ALL ON public.mer_switchgear TO service_role;
ALTER TABLE public.mer_switchgear ENABLE ROW LEVEL SECURITY;
CREATE POLICY mer_switchgear_read ON public.mer_switchgear FOR SELECT TO authenticated USING((select public.mer_has_access()));
CREATE TABLE public.mer_events (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), site_id text NOT NULL REFERENCES public.mer_switchgear(id), ts timestamptz NOT NULL DEFAULT now(), actor_id uuid, payload jsonb NOT NULL);
GRANT SELECT ON public.mer_events TO authenticated;
GRANT ALL ON public.mer_events TO service_role;
ALTER TABLE public.mer_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY mer_events_read ON public.mer_events FOR SELECT TO authenticated USING((select public.mer_has_access()));
CREATE INDEX mer_events_site_ts_idx ON public.mer_events(site_id,ts DESC,id DESC);
ALTER PUBLICATION supabase_realtime ADD TABLE public.mer_switchgear;
INSERT INTO public.mer_switchgear(id,breakers) SELECT 'ce1',jsonb_agg(jsonb_strip_nulls(jsonb_build_object('id',id,'state',state,'lockNo',lock_no))) FROM (VALUES
('MER1_MCB01','Closed',null),('MER1_MCB02','LOTO','LOTO-MER1-002'),('MER1_MBB01','LOTO','LOTO-MER1-003'),('MER1_MIB01','LOTO','LOTO-MER1-004'),('MER1_UOB01','LOTO','LOTO-MER1-005'),('MER1_CAMLOCK','LOTO','LOTO-MER1-006'),('MER1_FCB11','Open',null),('MER1_FCB14','Open',null),('MER1_FCB18','Closed',null),('MER1_FCB01','Closed',null),('MER1_FCB02','LOTO','LOTO-MER1-012'),('MER1_FCB03','LOTO','LOTO-MER1-013'),('MER1_FCB04','LOTO','LOTO-MER1-014'),('MER1_FCB05','LOTO','LOTO-MER1-015'),('MER1_FCB06','Closed',null),('MER1_FCB07','LOTO','LOTO-MER1-017'),('MER1_FCB08','Closed',null),('MER1_FCB09','LOTO','LOTO-MER1-019'),('MER1_FCB10','LOTO','LOTO-MER1-020'),('MER1_FCB12','LOTO','LOTO-MER1-021'),('MER1_FCB13','Closed',null),('MER1_FCB15','LOTO','LOTO-MER1-023'),('MER1_FCB16','LOTO','LOTO-MER1-024'),('MER1_FCB17','LOTO','LOTO-MER1-025'),
('MER2_MCB01','LOTO','LOTO-MER2-001'),('MER2_MCB02','LOTO','LOTO-MER2-002'),('MER2_MBB01','LOTO','LOTO-MER2-003'),('MER2_MIB01','LOTO','LOTO-MER2-004'),('MER2_UOB01','LOTO','LOTO-MER2-005'),('MER2_CAMLOCK','LOTO','LOTO-MER2-006'),('MER2_FCB11','LOTO','LOTO-MER2-007'),('MER2_FCB14','LOTO','LOTO-MER2-008'),('MER2_FCB18','LOTO','LOTO-MER2-009'),('MER2_FCB01','LOTO','LOTO-MER2-011'),('MER2_FCB02','LOTO','LOTO-MER2-012'),('MER2_FCB03','LOTO','LOTO-MER2-013'),('MER2_FCB04','LOTO','LOTO-MER2-014'),('MER2_FCB05','LOTO','LOTO-MER2-015'),('MER2_FCB06','LOTO','LOTO-MER2-016'),('MER2_FCB07','LOTO','LOTO-MER2-017'),('MER2_FCB08','LOTO','LOTO-MER2-018'),('MER2_FCB09','LOTO','LOTO-MER2-019'),('MER2_FCB10','LOTO','LOTO-MER2-020'),('MER2_FCB12','LOTO','LOTO-MER2-021'),('MER2_FCB13','LOTO','LOTO-MER2-022'),('MER2_FCB15','LOTO','LOTO-MER2-023'),('MER2_FCB16','LOTO','LOTO-MER2-024'),('MER2_FCB17','LOTO','LOTO-MER2-025'),
('GEN_BR11','Closed',null),('GEN_BW11','LOTO','LOTO-GEN-002'),('ADP1_MCB01','LOTO','LOTO-ADP1-001'),('ADP1_FCB01','LOTO','LOTO-ADP1-002'),('ADP1_FCB02','LOTO','LOTO-ADP1-003'),('ADP1_FCB03','LOTO','LOTO-ADP1-004'),('ADP1_FCB04','LOTO','LOTO-ADP1-005'),('ADP1_FCB05','LOTO','LOTO-ADP1-006'),('ADP1_FCB06','LOTO','LOTO-ADP1-007'),('ADP2_MCB01','LOTO','LOTO-ADP2-001'),('ADP2_FCB01','LOTO','LOTO-ADP2-002'),('ADP2_FCB02','LOTO','LOTO-ADP2-003'),('ADP2_FCB03','LOTO','LOTO-ADP2-004'),('ADP2_FCB04','LOTO','LOTO-ADP2-005'),('ADP2_FCB05','LOTO','LOTO-ADP2-006'),('ADP2_FCB06','LOTO','LOTO-ADP2-007')) AS baseline(id,state,lock_no);
CREATE FUNCTION public.mer_commit(p_version integer,p_breakers jsonb,p_source text,p_operator text,p_clear boolean DEFAULT false,p_import jsonb DEFAULT null) RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE current_row public.mer_switchgear; b jsonb; prev jsonb; ev jsonb; timestamp_now timestamptz := clock_timestamp(); verified_operator text;
BEGIN
 IF NOT public.mer_has_access() THEN RAISE EXCEPTION 'Access not authorized' USING ERRCODE='42501'; END IF;
 SELECT * INTO current_row FROM public.mer_switchgear WHERE id='ce1' FOR UPDATE;
 IF current_row.version <> p_version THEN RAISE EXCEPTION 'Shared records changed. Refresh and try again.' USING ERRCODE='40001'; END IF;
 IF jsonb_typeof(p_breakers) IS DISTINCT FROM 'array' OR jsonb_array_length(p_breakers) <> jsonb_array_length(current_row.breakers) OR length(p_breakers::text)>200000 THEN RAISE EXCEPTION 'Invalid breaker snapshot'; END IF;
 IF (SELECT count(DISTINCT x->>'id') FROM jsonb_array_elements(p_breakers) x) <> jsonb_array_length(p_breakers) THEN RAISE EXCEPTION 'Duplicate breaker'; END IF;
 IF p_import IS NOT NULL AND (p_version<>0 OR jsonb_typeof(p_import) IS DISTINCT FROM 'array' OR jsonb_array_length(p_import)>10000) THEN RAISE EXCEPTION 'Device import is available only before the first shared change'; END IF;
 verified_operator := coalesce(nullif(trim(p_operator),''),nullif((SELECT display_name FROM public.profiles WHERE id=auth.uid()),''),auth.jwt()->>'email');
 FOR b IN SELECT value FROM jsonb_array_elements(p_breakers) LOOP
  SELECT value INTO prev FROM jsonb_array_elements(current_row.breakers) WHERE value->>'id'=b->>'id';
  IF prev IS NULL OR b->>'state' IS NULL OR b->>'state' NOT IN ('Closed','Open','LOTO') THEN RAISE EXCEPTION 'Invalid breaker'; END IF;
  IF b->>'state'='LOTO' AND coalesce(trim(b->>'lockNo'),'')='' THEN RAISE EXCEPTION 'LOTO tag is required'; END IF;
  IF prev->>'state' IS DISTINCT FROM b->>'state' THEN
   INSERT INTO public.mer_events(site_id,ts,actor_id,payload) VALUES('ce1',timestamp_now,auth.uid(),jsonb_build_object('breakerId',b->>'id','from',prev->>'state','to',b->>'state','source',left(p_source,120),'operator',left(verified_operator,200),'lockNo',CASE WHEN b->>'state'='LOTO' THEN b->>'lockNo' ELSE '' END,'permitRef',coalesce(b->>'permitRef','')));
  END IF;
 END LOOP;
 IF p_clear THEN DELETE FROM public.mer_events WHERE site_id='ce1'; END IF;
 IF p_import IS NOT NULL THEN
  FOR ev IN SELECT value FROM jsonb_array_elements(p_import) LOOP
   IF NOT exists(SELECT 1 FROM jsonb_array_elements(p_breakers) x WHERE x->>'id'=ev->>'breakerId') OR ev->>'from' NOT IN ('Closed','Open','LOTO') OR ev->>'to' NOT IN ('Closed','Open','LOTO') THEN RAISE EXCEPTION 'Invalid imported event'; END IF;
   INSERT INTO public.mer_events(site_id,ts,actor_id,payload) VALUES('ce1',(ev->>'ts')::timestamptz,auth.uid(),ev || jsonb_build_object('source','Device import: ' || coalesce(ev->>'source','Switch')));
  END LOOP;
 END IF;
 UPDATE public.mer_switchgear SET breakers=p_breakers,version=version+1,updated_at=timestamp_now WHERE id='ce1';
 RETURN p_version+1;
END; $$;
REVOKE EXECUTE ON FUNCTION public.mer_commit(integer,jsonb,text,text,boolean,jsonb) FROM public,anon;
GRANT EXECUTE ON FUNCTION public.mer_commit(integer,jsonb,text,text,boolean,jsonb) TO authenticated;