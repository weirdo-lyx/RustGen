--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:38:09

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
-- TOC entry 235 (class 1259 OID 114745)
-- Name: teachers; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.teachers (
    phone character varying(20) NOT NULL,
    password_hash character varying(255) NOT NULL,
    teacher_name character varying(50) NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    last_login timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE rust_memory_agent.teachers OWNER TO postgres;

--
-- TOC entry 4952 (class 0 OID 0)
-- Dependencies: 235
-- Name: TABLE teachers; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON TABLE rust_memory_agent.teachers IS '教师表：存储教师基本信息和认证数据（与用户表结构对齐）';


--
-- TOC entry 4953 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN teachers.phone; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teachers.phone IS '手机号（教师唯一标识，作为主键）';


--
-- TOC entry 4954 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN teachers.password_hash; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teachers.password_hash IS '密码哈希值（使用SHA-256+Base64加密，与用户表加密规则一致）';


--
-- TOC entry 4955 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN teachers.teacher_name; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teachers.teacher_name IS '教师姓名（必填）';


--
-- TOC entry 4956 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN teachers.created_at; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teachers.created_at IS '创建时间（自动记录教师账号创建时间）';


--
-- TOC entry 4957 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN teachers.last_login; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teachers.last_login IS '最后登录时间（记录教师最近一次登录时间）';


--
-- TOC entry 4958 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN teachers.is_active; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.teachers.is_active IS '账户状态（True：启用，False：禁用）';


--
-- TOC entry 4801 (class 2606 OID 114751)
-- Name: teachers teachers_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.teachers
    ADD CONSTRAINT teachers_pkey PRIMARY KEY (phone);


--
-- TOC entry 4797 (class 1259 OID 114753)
-- Name: idx_teachers_created_at; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_teachers_created_at ON rust_memory_agent.teachers USING btree (created_at);


--
-- TOC entry 4798 (class 1259 OID 114754)
-- Name: idx_teachers_is_active; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_teachers_is_active ON rust_memory_agent.teachers USING btree (is_active);


--
-- TOC entry 4799 (class 1259 OID 114752)
-- Name: idx_teachers_phone; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_teachers_phone ON rust_memory_agent.teachers USING btree (phone);


-- Completed on 2025-12-14 16:38:10

--
-- PostgreSQL database dump complete
--



