--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:38:33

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
-- TOC entry 232 (class 1259 OID 81977)
-- Name: users; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.users (
    phone character varying(20) NOT NULL,
    password_hash character varying(255) NOT NULL,
    nickname character varying(50),
    created_at timestamp with time zone DEFAULT now(),
    last_login timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE rust_memory_agent.users OWNER TO postgres;

--
-- TOC entry 4952 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE users; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON TABLE rust_memory_agent.users IS '用户表：存储用户基本信息和认证数据';


--
-- TOC entry 4953 (class 0 OID 0)
-- Dependencies: 232
-- Name: COLUMN users.phone; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.users.phone IS '手机号（用户唯一标识，作为主键）';


--
-- TOC entry 4954 (class 0 OID 0)
-- Dependencies: 232
-- Name: COLUMN users.password_hash; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.users.password_hash IS '密码哈希值（使用SHA-256+Base64加密）';


--
-- TOC entry 4955 (class 0 OID 0)
-- Dependencies: 232
-- Name: COLUMN users.nickname; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.users.nickname IS '用户昵称（可选）';


--
-- TOC entry 4956 (class 0 OID 0)
-- Dependencies: 232
-- Name: COLUMN users.created_at; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.users.created_at IS '注册时间（自动记录用户创建时间）';


--
-- TOC entry 4957 (class 0 OID 0)
-- Dependencies: 232
-- Name: COLUMN users.last_login; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.users.last_login IS '最后登录时间（记录用户最近一次登录时间）';


--
-- TOC entry 4958 (class 0 OID 0)
-- Dependencies: 232
-- Name: COLUMN users.is_active; Type: COMMENT; Schema: rust_memory_agent; Owner: postgres
--

COMMENT ON COLUMN rust_memory_agent.users.is_active IS '账户状态（True：启用，False：禁用）';


--
-- TOC entry 4801 (class 2606 OID 81983)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (phone);


--
-- TOC entry 4797 (class 1259 OID 81985)
-- Name: idx_users_created_at; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_users_created_at ON rust_memory_agent.users USING btree (created_at);


--
-- TOC entry 4798 (class 1259 OID 81986)
-- Name: idx_users_is_active; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_users_is_active ON rust_memory_agent.users USING btree (is_active);


--
-- TOC entry 4799 (class 1259 OID 81984)
-- Name: idx_users_phone; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_users_phone ON rust_memory_agent.users USING btree (phone);


-- Completed on 2025-12-14 16:38:33

--
-- PostgreSQL database dump complete
--



