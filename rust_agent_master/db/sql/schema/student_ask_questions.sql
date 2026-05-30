--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:34:46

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
-- TOC entry 233 (class 1259 OID 98363)
-- Name: student_ask_questions; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.student_ask_questions (
    student_no character varying(50) NOT NULL,
    question character varying(800) NOT NULL,
    code character varying(800) NOT NULL,
    answer character varying(800) NOT NULL,
    explanation character varying(800) NOT NULL,
    update_time timestamp with time zone NOT NULL
);


ALTER TABLE rust_memory_agent.student_ask_questions OWNER TO postgres;

--
-- TOC entry 4796 (class 2606 OID 98369)
-- Name: student_ask_questions student_ask_questions_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_ask_questions
    ADD CONSTRAINT student_ask_questions_pkey PRIMARY KEY (student_no, update_time);


-- Completed on 2025-12-14 16:34:46

--
-- PostgreSQL database dump complete
--


