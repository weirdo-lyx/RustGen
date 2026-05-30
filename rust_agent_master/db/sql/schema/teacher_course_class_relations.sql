--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:37:48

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
-- TOC entry 239 (class 1259 OID 114770)
-- Name: teacher_course_class_relations; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.teacher_course_class_relations (
    id bigint NOT NULL,
    teacher_no character varying(20) NOT NULL,
    class_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE rust_memory_agent.teacher_course_class_relations OWNER TO postgres;

--
-- TOC entry 4954 (class 0 OID 0)
-- Dependencies: 239
-- Name: TABLE teacher_course_class_relations; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON TABLE rust_memory_agent.teacher_course_class_relations IS '教师-教学班关联表：实现多教师与多班级的多对多映射';


--
-- TOC entry 4955 (class 0 OID 0)
-- Dependencies: 239
-- Name: COLUMN teacher_course_class_relations.id; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teacher_course_class_relations.id IS '关联记录唯一标识';


--
-- TOC entry 4956 (class 0 OID 0)
-- Dependencies: 239
-- Name: COLUMN teacher_course_class_relations.teacher_no; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teacher_course_class_relations.teacher_no IS '关联教师编号（对应teachers.phone，字段名统一为no风格）';


--
-- TOC entry 4957 (class 0 OID 0)
-- Dependencies: 239
-- Name: COLUMN teacher_course_class_relations.class_id; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teacher_course_class_relations.class_id IS '关联教学班ID（对应course_classes.class_id，自增主键）';


--
-- TOC entry 4958 (class 0 OID 0)
-- Dependencies: 239
-- Name: COLUMN teacher_course_class_relations.created_at; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teacher_course_class_relations.created_at IS '关联创建时间（教师开始负责该班级的时间）';


--
-- TOC entry 238 (class 1259 OID 114769)
-- Name: teacher_course_class_relations_id_seq; Type: SEQUENCE; Schema: rust_memory_agent; Owner: postgres
--

CREATE SEQUENCE rust_memory_agent.teacher_course_class_relations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE rust_memory_agent.teacher_course_class_relations_id_seq OWNER TO postgres;

--
-- TOC entry 4959 (class 0 OID 0)
-- Dependencies: 238
-- Name: teacher_course_class_relations_id_seq; Type: SEQUENCE OWNED BY; Schema: rust_memory_agent; Owner: postgres
--

ALTER SEQUENCE rust_memory_agent.teacher_course_class_relations_id_seq OWNED BY rust_memory_agent.teacher_course_class_relations.id;


--
-- TOC entry 4795 (class 2604 OID 114773)
-- Name: teacher_course_class_relations id; Type: DEFAULT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.teacher_course_class_relations ALTER COLUMN id SET DEFAULT nextval('rust_memory_agent.teacher_course_class_relations_id_seq'::regclass);


--
-- TOC entry 4800 (class 2606 OID 114776)
-- Name: teacher_course_class_relations teacher_course_class_relations_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.teacher_course_class_relations
    ADD CONSTRAINT teacher_course_class_relations_pkey PRIMARY KEY (id);


--
-- TOC entry 4797 (class 1259 OID 114789)
-- Name: idx_relation_class; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_relation_class ON rust_memory_agent.teacher_course_class_relations USING btree (class_id);


--
-- TOC entry 4798 (class 1259 OID 114788)
-- Name: idx_relation_teacher; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_relation_teacher ON rust_memory_agent.teacher_course_class_relations USING btree (teacher_no);


--
-- TOC entry 4801 (class 1259 OID 114787)
-- Name: uk_teacher_class; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE UNIQUE INDEX uk_teacher_class ON rust_memory_agent.teacher_course_class_relations USING btree (teacher_no, class_id);


--
-- TOC entry 4802 (class 2606 OID 114782)
-- Name: teacher_course_class_relations fk_relation_class; Type: FK CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.teacher_course_class_relations
    ADD CONSTRAINT fk_relation_class FOREIGN KEY (class_id) REFERENCES rust_memory_agent.course_classes(class_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4803 (class 2606 OID 114777)
-- Name: teacher_course_class_relations fk_relation_teacher; Type: FK CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.teacher_course_class_relations
    ADD CONSTRAINT fk_relation_teacher FOREIGN KEY (teacher_no) REFERENCES rust_memory_agent.teachers(phone) ON UPDATE CASCADE ON DELETE RESTRICT;


-- Completed on 2025-12-14 16:37:48

--
-- PostgreSQL database dump complete
