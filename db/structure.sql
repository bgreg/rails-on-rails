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

--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_chunks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_chunks (
    id bigint NOT NULL,
    document_id bigint NOT NULL,
    source_id bigint NOT NULL,
    content_type character varying NOT NULL,
    chunk_kind character varying NOT NULL,
    body text NOT NULL,
    start_line integer,
    end_line integer,
    heading_path character varying,
    symbol_metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    annotation text,
    library_version character varying,
    token_count integer,
    tsv tsvector GENERATED ALWAYS AS (to_tsvector('english'::regconfig, body)) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    prose_annotation text,
    prose_source character varying,
    ecosystem character varying
);


--
-- Name: rag_chunks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_chunks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_chunks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_chunks_id_seq OWNED BY public.rag_chunks.id;


--
-- Name: rag_code_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_code_embeddings (
    id bigint NOT NULL,
    chunk_id bigint NOT NULL,
    embedding public.halfvec(3584) NOT NULL,
    embed_model character varying NOT NULL,
    embed_model_version character varying NOT NULL,
    embed_dims integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_code_embeddings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_code_embeddings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_code_embeddings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_code_embeddings_id_seq OWNED BY public.rag_code_embeddings.id;


--
-- Name: rag_conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_conversations (
    id bigint NOT NULL,
    title character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_conversations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_conversations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_conversations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_conversations_id_seq OWNED BY public.rag_conversations.id;


--
-- Name: rag_doc_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_doc_embeddings (
    id bigint NOT NULL,
    chunk_id bigint NOT NULL,
    embedding public.halfvec(1024) NOT NULL,
    embed_model character varying NOT NULL,
    embed_model_version character varying NOT NULL,
    embed_dims integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_doc_embeddings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_doc_embeddings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_doc_embeddings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_doc_embeddings_id_seq OWNED BY public.rag_doc_embeddings.id;


--
-- Name: rag_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_documents (
    id bigint NOT NULL,
    source_id bigint NOT NULL,
    path character varying NOT NULL,
    doc_type character varying NOT NULL,
    content_hash character varying,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_documents_id_seq OWNED BY public.rag_documents.id;


--
-- Name: rag_import_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_import_runs (
    id bigint NOT NULL,
    source_id bigint,
    status character varying DEFAULT 'pending'::character varying NOT NULL,
    stats jsonb DEFAULT '{}'::jsonb NOT NULL,
    error text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_import_runs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_import_runs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_import_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_import_runs_id_seq OWNED BY public.rag_import_runs.id;


--
-- Name: rag_message_citations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_message_citations (
    id bigint NOT NULL,
    message_id bigint NOT NULL,
    chunk_id bigint NOT NULL,
    score double precision,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_message_citations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_message_citations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_message_citations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_message_citations_id_seq OWNED BY public.rag_message_citations.id;


--
-- Name: rag_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_messages (
    id bigint NOT NULL,
    conversation_id bigint NOT NULL,
    role character varying NOT NULL,
    content text DEFAULT ''::text NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_messages_id_seq OWNED BY public.rag_messages.id;


--
-- Name: rag_sources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_sources (
    id bigint NOT NULL,
    source_type character varying NOT NULL,
    locator character varying NOT NULL,
    ref character varying,
    library_version character varying,
    content_hash character varying,
    title character varying,
    author character varying,
    license character varying,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    imported_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    ecosystem character varying
);


--
-- Name: rag_sources_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_sources_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_sources_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_sources_id_seq OWNED BY public.rag_sources.id;


--
-- Name: rag_voyage_code_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_voyage_code_embeddings (
    id bigint NOT NULL,
    chunk_id bigint NOT NULL,
    embedding public.halfvec(1024) NOT NULL,
    embed_model character varying NOT NULL,
    embed_model_version character varying NOT NULL,
    embed_dims integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: rag_voyage_code_embeddings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rag_voyage_code_embeddings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rag_voyage_code_embeddings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rag_voyage_code_embeddings_id_seq OWNED BY public.rag_voyage_code_embeddings.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: rag_chunks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_chunks ALTER COLUMN id SET DEFAULT nextval('public.rag_chunks_id_seq'::regclass);


--
-- Name: rag_code_embeddings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_code_embeddings ALTER COLUMN id SET DEFAULT nextval('public.rag_code_embeddings_id_seq'::regclass);


--
-- Name: rag_conversations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_conversations ALTER COLUMN id SET DEFAULT nextval('public.rag_conversations_id_seq'::regclass);


--
-- Name: rag_doc_embeddings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_doc_embeddings ALTER COLUMN id SET DEFAULT nextval('public.rag_doc_embeddings_id_seq'::regclass);


--
-- Name: rag_documents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_documents ALTER COLUMN id SET DEFAULT nextval('public.rag_documents_id_seq'::regclass);


--
-- Name: rag_import_runs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_import_runs ALTER COLUMN id SET DEFAULT nextval('public.rag_import_runs_id_seq'::regclass);


--
-- Name: rag_message_citations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_message_citations ALTER COLUMN id SET DEFAULT nextval('public.rag_message_citations_id_seq'::regclass);


--
-- Name: rag_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_messages ALTER COLUMN id SET DEFAULT nextval('public.rag_messages_id_seq'::regclass);


--
-- Name: rag_sources id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_sources ALTER COLUMN id SET DEFAULT nextval('public.rag_sources_id_seq'::regclass);


--
-- Name: rag_voyage_code_embeddings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_voyage_code_embeddings ALTER COLUMN id SET DEFAULT nextval('public.rag_voyage_code_embeddings_id_seq'::regclass);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: rag_chunks rag_chunks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_chunks
    ADD CONSTRAINT rag_chunks_pkey PRIMARY KEY (id);


--
-- Name: rag_code_embeddings rag_code_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_code_embeddings
    ADD CONSTRAINT rag_code_embeddings_pkey PRIMARY KEY (id);


--
-- Name: rag_conversations rag_conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_conversations
    ADD CONSTRAINT rag_conversations_pkey PRIMARY KEY (id);


--
-- Name: rag_doc_embeddings rag_doc_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_doc_embeddings
    ADD CONSTRAINT rag_doc_embeddings_pkey PRIMARY KEY (id);


--
-- Name: rag_documents rag_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_documents
    ADD CONSTRAINT rag_documents_pkey PRIMARY KEY (id);


--
-- Name: rag_import_runs rag_import_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_import_runs
    ADD CONSTRAINT rag_import_runs_pkey PRIMARY KEY (id);


--
-- Name: rag_message_citations rag_message_citations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_message_citations
    ADD CONSTRAINT rag_message_citations_pkey PRIMARY KEY (id);


--
-- Name: rag_messages rag_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_messages
    ADD CONSTRAINT rag_messages_pkey PRIMARY KEY (id);


--
-- Name: rag_sources rag_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_sources
    ADD CONSTRAINT rag_sources_pkey PRIMARY KEY (id);


--
-- Name: rag_voyage_code_embeddings rag_voyage_code_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_voyage_code_embeddings
    ADD CONSTRAINT rag_voyage_code_embeddings_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: idx_code_embeddings_variant; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_code_embeddings_variant ON public.rag_code_embeddings USING btree (chunk_id, embed_model, embed_model_version);


--
-- Name: idx_doc_embeddings_variant; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_doc_embeddings_variant ON public.rag_doc_embeddings USING btree (chunk_id, embed_model, embed_model_version);


--
-- Name: idx_voyage_code_embeddings_variant; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_voyage_code_embeddings_variant ON public.rag_voyage_code_embeddings USING btree (chunk_id, embed_model, embed_model_version);


--
-- Name: index_rag_chunks_on_document_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_chunks_on_document_id ON public.rag_chunks USING btree (document_id);


--
-- Name: index_rag_chunks_on_ecosystem; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_chunks_on_ecosystem ON public.rag_chunks USING btree (ecosystem);


--
-- Name: index_rag_chunks_on_ecosystem_and_library_version; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_chunks_on_ecosystem_and_library_version ON public.rag_chunks USING btree (ecosystem, library_version);


--
-- Name: index_rag_chunks_on_source_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_chunks_on_source_id ON public.rag_chunks USING btree (source_id);


--
-- Name: index_rag_chunks_on_tsv; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_chunks_on_tsv ON public.rag_chunks USING gin (tsv);


--
-- Name: index_rag_code_embeddings_on_chunk_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_code_embeddings_on_chunk_id ON public.rag_code_embeddings USING btree (chunk_id);


--
-- Name: index_rag_code_embeddings_on_embedding; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_code_embeddings_on_embedding ON public.rag_code_embeddings USING hnsw (embedding public.halfvec_cosine_ops);


--
-- Name: index_rag_doc_embeddings_on_chunk_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_doc_embeddings_on_chunk_id ON public.rag_doc_embeddings USING btree (chunk_id);


--
-- Name: index_rag_doc_embeddings_on_embedding; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_doc_embeddings_on_embedding ON public.rag_doc_embeddings USING hnsw (embedding public.halfvec_cosine_ops);


--
-- Name: index_rag_documents_on_source_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_documents_on_source_id ON public.rag_documents USING btree (source_id);


--
-- Name: index_rag_import_runs_on_source_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_import_runs_on_source_id ON public.rag_import_runs USING btree (source_id);


--
-- Name: index_rag_message_citations_on_chunk_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_message_citations_on_chunk_id ON public.rag_message_citations USING btree (chunk_id);


--
-- Name: index_rag_message_citations_on_message_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_message_citations_on_message_id ON public.rag_message_citations USING btree (message_id);


--
-- Name: index_rag_messages_on_conversation_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_messages_on_conversation_id ON public.rag_messages USING btree (conversation_id);


--
-- Name: index_rag_voyage_code_embeddings_on_chunk_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_voyage_code_embeddings_on_chunk_id ON public.rag_voyage_code_embeddings USING btree (chunk_id);


--
-- Name: index_rag_voyage_code_embeddings_on_embedding; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_rag_voyage_code_embeddings_on_embedding ON public.rag_voyage_code_embeddings USING hnsw (embedding public.halfvec_cosine_ops);


--
-- Name: rag_import_runs fk_rails_18201bc6ab; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_import_runs
    ADD CONSTRAINT fk_rails_18201bc6ab FOREIGN KEY (source_id) REFERENCES public.rag_sources(id);


--
-- Name: rag_chunks fk_rails_20245cef7d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_chunks
    ADD CONSTRAINT fk_rails_20245cef7d FOREIGN KEY (document_id) REFERENCES public.rag_documents(id);


--
-- Name: rag_message_citations fk_rails_37e264464a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_message_citations
    ADD CONSTRAINT fk_rails_37e264464a FOREIGN KEY (chunk_id) REFERENCES public.rag_chunks(id);


--
-- Name: rag_voyage_code_embeddings fk_rails_47e653ccf2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_voyage_code_embeddings
    ADD CONSTRAINT fk_rails_47e653ccf2 FOREIGN KEY (chunk_id) REFERENCES public.rag_chunks(id);


--
-- Name: rag_chunks fk_rails_61ddf71b01; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_chunks
    ADD CONSTRAINT fk_rails_61ddf71b01 FOREIGN KEY (source_id) REFERENCES public.rag_sources(id);


--
-- Name: rag_code_embeddings fk_rails_7a2697aca3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_code_embeddings
    ADD CONSTRAINT fk_rails_7a2697aca3 FOREIGN KEY (chunk_id) REFERENCES public.rag_chunks(id);


--
-- Name: rag_documents fk_rails_96e9a4a1f6; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_documents
    ADD CONSTRAINT fk_rails_96e9a4a1f6 FOREIGN KEY (source_id) REFERENCES public.rag_sources(id);


--
-- Name: rag_doc_embeddings fk_rails_a269294191; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_doc_embeddings
    ADD CONSTRAINT fk_rails_a269294191 FOREIGN KEY (chunk_id) REFERENCES public.rag_chunks(id);


--
-- Name: rag_message_citations fk_rails_ae703ad6f3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_message_citations
    ADD CONSTRAINT fk_rails_ae703ad6f3 FOREIGN KEY (message_id) REFERENCES public.rag_messages(id);


--
-- Name: rag_messages fk_rails_b37f36f34a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_messages
    ADD CONSTRAINT fk_rails_b37f36f34a FOREIGN KEY (conversation_id) REFERENCES public.rag_conversations(id);


--
-- PostgreSQL database dump complete
--

SET search_path TO "$user", public;

INSERT INTO "schema_migrations" (version) VALUES
('20260604211641'),
('20260602014939'),
('20260601160716');

