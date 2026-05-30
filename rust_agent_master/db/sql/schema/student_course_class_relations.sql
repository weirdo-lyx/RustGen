--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:36:27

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
-- TOC entry 241 (class 1259 OID 114791)
-- Name: student_course_class_relations; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.student_course_class_relations (
    id bigint NOT NULL,
    student_no character varying(20) NOT NULL,
    class_id bigint NOT NULL,
    join_time timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE rust_memory_agent.student_course_class_relations OWNER TO postgres;

--
-- TOC entry 4956 (class 0 OID 0)
-- Dependencies: 241
-- Name: TABLE student_course_class_relations; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON TABLE rust_memory_agent.student_course_class_relations IS '学生-教学班关联表：实现学生与班级的一对一关联（学生仅属一个班级）';


--
-- TOC entry 4957 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN student_course_class_relations.id; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_course_class_relations.id IS '关联记录唯一标识';


--
-- TOC entry 4958 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN student_course_class_relations.student_no; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_course_class_relations.student_no IS '关联学生编号（对应users.phone，若users表字段改名需同步）';


--
-- TOC entry 4959 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN student_course_class_relations.class_id; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_course_class_relations.class_id IS '关联教学班ID（对应course_classes.class_id，自增主键）';


--
-- TOC entry 4960 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN student_course_class_relations.join_time; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.student_course_class_relations.join_time IS '学生加入班级的时间（存在关联记录即表示在班）';


--
-- TOC entry 240 (class 1259 OID 114790)
-- Name: student_course_class_relations_id_seq; Type: SEQUENCE; Schema: rust_memory_agent; Owner: postgres
--

CREATE SEQUENCE rust_memory_agent.student_course_class_relations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE rust_memory_agent.student_course_class_relations_id_seq OWNER TO postgres;

--
-- TOC entry 4961 (class 0 OID 0)
-- Dependencies: 240
-- Name: student_course_class_relations_id_seq; Type: SEQUENCE OWNED BY; Schema: rust_memory_agent; Owner: postgres
--

ALTER SEQUENCE rust_memory_agent.student_course_class_relations_id_seq OWNED BY rust_memory_agent.student_course_class_relations.id;


--
-- TOC entry 4795 (class 2604 OID 114794)
-- Name: student_course_class_relations id; Type: DEFAULT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_course_class_relations ALTER COLUMN id SET DEFAULT nextval('rust_memory_agent.student_course_class_relations_id_seq'::regclass);


--
-- TOC entry 4801 (class 2606 OID 114797)
-- Name: student_course_class_relations student_course_class_relations_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_course_class_relations
    ADD CONSTRAINT student_course_class_relations_pkey PRIMARY KEY (id);


--
-- TOC entry 4797 (class 1259 OID 114811)
-- Name: idx_student_relation_class; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_student_relation_class ON rust_memory_agent.student_course_class_relations USING btree (class_id);


--
-- TOC entry 4798 (class 1259 OID 114812)
-- Name: idx_student_relation_join_time; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_student_relation_join_time ON rust_memory_agent.student_course_class_relations USING btree (join_time);


--
-- TOC entry 4799 (class 1259 OID 114810)
-- Name: idx_student_relation_no; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_student_relation_no ON rust_memory_agent.student_course_class_relations USING btree (student_no);


--
-- TOC entry 4802 (class 1259 OID 114808)
-- Name: uk_student_class; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE UNIQUE INDEX uk_student_class ON rust_memory_agent.student_course_class_relations USING btree (student_no);


--
-- TOC entry 4803 (class 1259 OID 114809)
-- Name: uk_student_class_dup; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE UNIQUE INDEX uk_student_class_dup ON rust_memory_agent.student_course_class_relations USING btree (student_no, class_id);


--
-- TOC entry 4804 (class 2606 OID 114803)
-- Name: student_course_class_relations fk_student_relation_class; Type: FK CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_course_class_relations
    ADD CONSTRAINT fk_student_relation_class FOREIGN KEY (class_id) REFERENCES rust_memory_agent.course_classes(class_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4805 (class 2606 OID 114798)
-- Name: student_course_class_relations fk_student_relation_user; Type: FK CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.student_course_class_relations
    ADD CONSTRAINT fk_student_relation_user FOREIGN KEY (student_no) REFERENCES rust_memory_agent.users(phone) ON UPDATE CASCADE ON DELETE RESTRICT;


-- Completed on 2025-12-14 16:36:28

--
-- PostgreSQL database dump complete
--
