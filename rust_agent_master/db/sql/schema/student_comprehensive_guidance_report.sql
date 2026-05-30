--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:35:55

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
-- TOC entry 227 (class 1259 OID 65586)
-- Name: student_comprehensive_guidance_report; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.student_comprehensive_guidance_report (
    student_no character varying(50) NOT NULL,
    guidance_report character varying(800) NOT NULL,
    update_time timestamp with time zone NOT NULL,
    is_enabled boolean NOT NULL
);


ALTER TABLE rust_memory_agent.student_comprehensive_guidance_report OWNER TO postgres;

--
-- TOC entry 4796 (class 2606 OID 65592)
-- Name: student_comprehensive_guidance_report student_comprehensive_guidance_report_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_comprehensive_guidance_report
    ADD CONSTRAINT student_comprehensive_guidance_report_pkey PRIMARY KEY (student_no, update_time);


-- Completed on 2025-12-14 16:35:55

--
-- PostgreSQL database dump complete
--



