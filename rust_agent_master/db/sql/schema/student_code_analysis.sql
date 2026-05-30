--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:35:11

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 226 (class 1259 OID 65579)
-- Name: student_code_analysis; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.student_code_analysis (
    student_no character varying(50) NOT NULL,
    grade integer NOT NULL,
    knowledge_mastery character varying(800) NOT NULL,
    code_error character varying(800) NOT NULL,
    evaluate_report character varying(800) NOT NULL,
    advice character varying(800) NOT NULL,
    update_time timestamp with time zone NOT NULL
);


ALTER TABLE rust_memory_agent.student_code_analysis OWNER TO postgres;

--
-- TOC entry 4796 (class 2606 OID 65585)
-- Name: student_code_analysis student_code_analysis_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_code_analysis
    ADD CONSTRAINT student_code_analysis_pkey PRIMARY KEY (student_no, update_time);


-- Completed on 2025-12-14 16:35:11

--
-- PostgreSQL database dump complete
--



