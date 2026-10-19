--
-- PostgreSQL database dump
--

\restrict mFqcfK9XhPdfFISqWAJmC7GfpuUISFqm5MLHCEsKwXph5dEMxUkQ5ec9Twuiwac

-- Dumped from database version 18.6 (Debian 18.6-1.pgdg13+2)
-- Dumped by pg_dump version 18.6 (Debian 18.6-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE ONLY public.ref DROP CONSTRAINT ref_nid_fkey;
DROP INDEX public.node_title;
ALTER TABLE ONLY public.ref DROP CONSTRAINT ref_pkey;
ALTER TABLE ONLY public.node DROP CONSTRAINT node_pkey;
ALTER TABLE public.ref ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.node ALTER COLUMN nid DROP DEFAULT;
DROP SEQUENCE public.ref_id_seq;
DROP TABLE public.ref;
DROP SEQUENCE public.node_nid_seq;
DROP TABLE public.node;
DROP FUNCTION public.f();
--
-- Name: f(); Type: FUNCTION; Schema: public; Owner: srvrole
--

CREATE FUNCTION public.f() RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
DROP TABLE IF EXISTS tmp_x;
END $$;


ALTER FUNCTION public.f() OWNER TO srvrole;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: node; Type: TABLE; Schema: public; Owner: srvrole
--

CREATE TABLE public.node (
    nid integer NOT NULL,
    title text
);


ALTER TABLE public.node OWNER TO srvrole;

--
-- Name: node_nid_seq; Type: SEQUENCE; Schema: public; Owner: srvrole
--

CREATE SEQUENCE public.node_nid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.node_nid_seq OWNER TO srvrole;

--
-- Name: node_nid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: srvrole
--

ALTER SEQUENCE public.node_nid_seq OWNED BY public.node.nid;


--
-- Name: ref; Type: TABLE; Schema: public; Owner: srvrole
--

CREATE TABLE public.ref (
    id integer NOT NULL,
    nid integer
);


ALTER TABLE public.ref OWNER TO srvrole;

--
-- Name: ref_id_seq; Type: SEQUENCE; Schema: public; Owner: srvrole
--

CREATE SEQUENCE public.ref_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ref_id_seq OWNER TO srvrole;

--
-- Name: ref_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: srvrole
--

ALTER SEQUENCE public.ref_id_seq OWNED BY public.ref.id;


--
-- Name: node nid; Type: DEFAULT; Schema: public; Owner: srvrole
--

ALTER TABLE ONLY public.node ALTER COLUMN nid SET DEFAULT nextval('public.node_nid_seq'::regclass);


--
-- Name: ref id; Type: DEFAULT; Schema: public; Owner: srvrole
--

ALTER TABLE ONLY public.ref ALTER COLUMN id SET DEFAULT nextval('public.ref_id_seq'::regclass);


--
-- Data for Name: node; Type: TABLE DATA; Schema: public; Owner: srvrole
--

COPY public.node (nid, title) FROM stdin;
1	DROP TABLE node;
2	ALTER TABLE x OWNER TO y;
\.


--
-- Data for Name: ref; Type: TABLE DATA; Schema: public; Owner: srvrole
--

COPY public.ref (id, nid) FROM stdin;
\.


--
-- Name: node_nid_seq; Type: SEQUENCE SET; Schema: public; Owner: srvrole
--

SELECT pg_catalog.setval('public.node_nid_seq', 2, true);


--
-- Name: ref_id_seq; Type: SEQUENCE SET; Schema: public; Owner: srvrole
--

SELECT pg_catalog.setval('public.ref_id_seq', 1, false);


--
-- Name: node node_pkey; Type: CONSTRAINT; Schema: public; Owner: srvrole
--

ALTER TABLE ONLY public.node
    ADD CONSTRAINT node_pkey PRIMARY KEY (nid);


--
-- Name: ref ref_pkey; Type: CONSTRAINT; Schema: public; Owner: srvrole
--

ALTER TABLE ONLY public.ref
    ADD CONSTRAINT ref_pkey PRIMARY KEY (id);


--
-- Name: node_title; Type: INDEX; Schema: public; Owner: srvrole
--

CREATE INDEX node_title ON public.node USING btree (title);


--
-- Name: ref ref_nid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: srvrole
--

ALTER TABLE ONLY public.ref
    ADD CONSTRAINT ref_nid_fkey FOREIGN KEY (nid) REFERENCES public.node(nid);


--
-- Name: TABLE node; Type: ACL; Schema: public; Owner: srvrole
--

GRANT SELECT ON TABLE public.node TO reader;


--
-- PostgreSQL database dump complete
--

\unrestrict mFqcfK9XhPdfFISqWAJmC7GfpuUISFqm5MLHCEsKwXph5dEMxUkQ5ec9Twuiwac

