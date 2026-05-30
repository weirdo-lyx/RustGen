--
-- PostgreSQL database dump
--


-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:36:53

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
-- TOC entry 224 (class 1259 OID 57398)
-- Name: student_knowledge_count; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.student_knowledge_count (
    student_no character varying(50) NOT NULL,
    knowledge_id integer NOT NULL,
    question_count integer,
    last_question_ts timestamp with time zone
);


ALTER TABLE rust_memory_agent.student_knowledge_count OWNER TO postgres;

--
-- TOC entry 4948 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN student_knowledge_count.student_no; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_knowledge_count.student_no IS '学生编号';


--
-- TOC entry 4949 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN student_knowledge_count.knowledge_id; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_knowledge_count.knowledge_id IS '知识点ID（关联dict_knowledge表）';


--
-- TOC entry 4950 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN student_knowledge_count.question_count; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_knowledge_count.question_count IS '提问次数';


--
-- TOC entry 4951 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN student_knowledge_count.last_question_ts; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_knowledge_count.last_question_ts IS '最后提问时间（UTC）';


--
-- TOC entry 4796 (class 2606 OID 57402)
-- Name: student_knowledge_count pk_student_knowledge_count; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_knowledge_count
    ADD CONSTRAINT pk_student_knowledge_count PRIMARY KEY (student_no, knowledge_id);


--
-- TOC entry 4797 (class 2606 OID 57403)
-- Name: student_knowledge_count fk_student_knowledge_count_knowledge_id_dict_knowledge; Type: FK CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_knowledge_count
    ADD CONSTRAINT fk_student_knowledge_count_knowledge_id_dict_knowledge FOREIGN KEY (knowledge_id) REFERENCES rust_memory_agent.dict_knowledge(knowledge_id) ON DELETE CASCADE;


-- Completed on 2025-12-14 16:36:53

--
-- PostgreSQL database dump complete
--

