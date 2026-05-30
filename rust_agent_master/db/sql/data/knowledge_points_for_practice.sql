--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:33:47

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
-- TOC entry 229 (class 1259 OID 65594)
-- Name: knowledge_points_for_practice; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.knowledge_points_for_practice (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


ALTER TABLE rust_memory_agent.knowledge_points_for_practice OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 65593)
-- Name: knowledge_points_for_practice_id_seq; Type: SEQUENCE; Schema: rust_memory_agent; Owner: postgres
--

CREATE SEQUENCE rust_memory_agent.knowledge_points_for_practice_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE rust_memory_agent.knowledge_points_for_practice_id_seq OWNER TO postgres;

--
-- TOC entry 4952 (class 0 OID 0)
-- Dependencies: 228
-- Name: knowledge_points_for_practice_id_seq; Type: SEQUENCE OWNED BY; Schema: rust_memory_agent; Owner: postgres
--

ALTER SEQUENCE rust_memory_agent.knowledge_points_for_practice_id_seq OWNED BY rust_memory_agent.knowledge_points_for_practice.id;


--
-- TOC entry 4795 (class 2604 OID 65597)
-- Name: knowledge_points_for_practice id; Type: DEFAULT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.knowledge_points_for_practice ALTER COLUMN id SET DEFAULT nextval('rust_memory_agent.knowledge_points_for_practice_id_seq'::regclass);


--
-- TOC entry 4946 (class 0 OID 65594)
-- Dependencies: 229
-- Data for Name: knowledge_points_for_practice; Type: TABLE DATA; Schema: rust_memory_agent; Owner: postgres
--

INSERT INTO rust_memory_agent.knowledge_points_for_practice (id, name) VALUES
	(1, '变量与常量'),
	(2, '复合类型'),
	(3, '基本数据类型'),
	(4, '集合类型'),
	(5, '类型转换与类型别名'),
	(6, '指针类型'),
	(7, '字符串类型'),
	(8, '生命周期'),
	(9, '所有权机制'),
	(10, '移动'),
	(11, '引用与借用'),
	(12, '基础表达式'),
	(13, '块表达式和return表达式及表达式副作用'),
	(14, '条件表达式和循环表达式'),
	(15, '语句'),
	(16, '闭包'),
	(17, '函数声明定义及参数传递'),
	(18, '函数指针'),
	(19, '模块'),
	(20, '结构体'),
	(21, '枚举'),
	(22, '模式匹配'),
	(23, '固定宽度数值类型'),
	(24, 'Box<T>类型'),
	(25, 'String与&str的区别'),
	(26, '元组与数组的区别'),
	(27, '内存管理（Box、引用、裸指针）'),
	(28, '显/隐式数值类型转换'),
	(29, 'Vec<T>的容量与长度'),
	(30, '字符存储'),
	(31, '字符串切片'),
	(32, '布尔类型'),
	(33, '数组、向量（Vec）、切片的区别'),
	(34, 'Option与Result类型'),
	(35, '引用类型'),
	(36, 'Copy trait'),
	(37, '浮点数精度'),
	(38, '整型溢出处理'),
	(39, '类型推断'),
	(40, '结构体-补充'),
	(41, '基础运算与位运算'),
	(42, '算法逻辑（排序、质数查找、组合问题）'),
	(43, '字符串替换与格式化'),
	(44, '所有权基础（定义、规则、重要性）'),
	(45, '所有权转移与移动语义'),
	(46, 'Copy trait 与 Clone trait'),
	(47, '共享所有权（Rc 与 Arc）'),
	(48, '借用规则（不可变/可变引用）'),
	(49, '深浅拷贝与移动的区别'),
	(50, '循环引用处理'),
	(51, '多线程中的所有权与线程安全（Arc）'),
	(52, '函数参数与返回值的所有权处理'),
	(53, '引用的定义、分类与核心规则'),
	(54, '引用的安全性（避免悬垂指针、非空特性）'),
	(55, '生命周期（定义、作用与显式标注）'),
	(56, 'Rc 与 Arc 的异同'),
	(57, 'Copy 与 Clone 的区别'),
	(58, '引用与所有权的关系'),
	(59, '多线程安全的智能指针（Arc）'),
	(60, '引用传递与函数参数/返回值（不转移所有权）');


--
-- TOC entry 4953 (class 0 OID 0)
-- Dependencies: 228
-- Name: knowledge_points_for_practice_id_seq; Type: SEQUENCE SET; Schema: rust_memory_agent; Owner: postgres
--

SELECT pg_catalog.setval('rust_memory_agent.knowledge_points_for_practice_id_seq', 22, true);


--
-- TOC entry 4797 (class 2606 OID 65601)
-- Name: knowledge_points_for_practice knowledge_points_for_practice_name_key; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.knowledge_points_for_practice
    ADD CONSTRAINT knowledge_points_for_practice_name_key UNIQUE (name);


--
-- TOC entry 4799 (class 2606 OID 65599)
-- Name: knowledge_points_for_practice knowledge_points_for_practice_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.knowledge_points_for_practice
    ADD CONSTRAINT knowledge_points_for_practice_pkey PRIMARY KEY (id);


-- Completed on 2025-12-14 16:33:47

--
-- PostgreSQL database dump complete
--



