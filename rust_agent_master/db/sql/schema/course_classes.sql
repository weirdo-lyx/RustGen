--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:29:40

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
-- TOC entry 237 (class 1259 OID 114756)
-- Name: course_classes; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.course_classes (
    class_id bigint NOT NULL,
    class_name character varying(50) NOT NULL,
    invite_code character varying(50) NOT NULL,
    expired_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE rust_memory_agent.course_classes OWNER TO postgres;

--
-- TOC entry 4955 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE course_classes; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON TABLE rust_memory_agent.course_classes IS '教学班表：存储单一专业课的教学班核心信息（含邀请码）';


--
-- TOC entry 4956 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN course_classes.class_id; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.course_classes.class_id IS '教学班唯一标识（自增主键，数据库自动生成，对用户透明）';


--
-- TOC entry 4957 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN course_classes.class_name; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.course_classes.class_name IS '教学班名称（如：操作系统2025秋01班，唯一不重复）';


--
-- TOC entry 4958 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN course_classes.invite_code; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.course_classes.invite_code IS '班级邀请码（英文字母+数字混合，长度≤50，全局唯一，学生加入班级的唯一凭证）';


--
-- TOC entry 4959 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN course_classes.expired_at; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.course_classes.expired_at IS '邀请码有效期（NULL表示长期有效，过期后无法用于加入班级）';


--
-- TOC entry 4960 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN course_classes.is_active; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.course_classes.is_active IS '班级状态（True：启用，False：禁用，关联邀请码有效性）';


--
-- TOC entry 4961 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN course_classes.created_at; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.course_classes.created_at IS '班级创建时间（自动记录）';


--
-- TOC entry 236 (class 1259 OID 114755)
-- Name: course_classes_class_id_seq; Type: SEQUENCE; Schema: rust_memory_agent; Owner: postgres
--

CREATE SEQUENCE rust_memory_agent.course_classes_class_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE rust_memory_agent.course_classes_class_id_seq OWNER TO postgres;

--
-- TOC entry 4962 (class 0 OID 0)
-- Dependencies: 236
-- Name: course_classes_class_id_seq; Type: SEQUENCE OWNED BY; Schema: rust_memory_agent; Owner: postgres
--

ALTER SEQUENCE rust_memory_agent.course_classes_class_id_seq OWNED BY rust_memory_agent.course_classes.class_id;


--
-- TOC entry 4795 (class 2604 OID 114759)
-- Name: course_classes class_id; Type: DEFAULT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.course_classes ALTER COLUMN class_id SET DEFAULT nextval('rust_memory_agent.course_classes_class_id_seq'::regclass);


--
-- TOC entry 4799 (class 2606 OID 114763)
-- Name: course_classes course_classes_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.course_classes
    ADD CONSTRAINT course_classes_pkey PRIMARY KEY (class_id);


--
-- TOC entry 4800 (class 1259 OID 114768)
-- Name: idx_course_classes_created_at; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_course_classes_created_at ON rust_memory_agent.course_classes USING btree (created_at);


--
-- TOC entry 4801 (class 1259 OID 114767)
-- Name: idx_course_classes_expired_at; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_course_classes_expired_at ON rust_memory_agent.course_classes USING btree (expired_at);


--
-- TOC entry 4802 (class 1259 OID 114766)
-- Name: idx_course_classes_is_active; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_course_classes_is_active ON rust_memory_agent.course_classes USING btree (is_active);


--
-- TOC entry 4803 (class 1259 OID 114765)
-- Name: uk_course_classes_invite_code; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE UNIQUE INDEX uk_course_classes_invite_code ON rust_memory_agent.course_classes USING btree (invite_code);


--
-- TOC entry 4804 (class 1259 OID 114764)
-- Name: uk_course_classes_name; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE UNIQUE INDEX uk_course_classes_name ON rust_memory_agent.course_classes USING btree (class_name);


-- Completed on 2025-12-14 16:29:40

--
-- PostgreSQL database dump complete
--



