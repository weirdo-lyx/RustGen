--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:34:18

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
-- TOC entry 231 (class 1259 OID 65618)
-- Name: questions; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.questions (
    id integer NOT NULL,
    knowledge_id integer NOT NULL,
    question_type character varying(50) NOT NULL,
    question_content character varying(8000) NOT NULL,
    answer character varying(4000) NOT NULL,
    explanation character varying(4000) NOT NULL
);


ALTER TABLE rust_memory_agent.questions OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 65617)
-- Name: questions_id_seq; Type: SEQUENCE; Schema: rust_memory_agent; Owner: postgres
--

CREATE SEQUENCE rust_memory_agent.questions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE rust_memory_agent.questions_id_seq OWNER TO postgres;

--
-- TOC entry 4953 (class 0 OID 0)
-- Dependencies: 230
-- Name: questions_id_seq; Type: SEQUENCE OWNED BY; Schema: rust_memory_agent; Owner: postgres
--

ALTER SEQUENCE rust_memory_agent.questions_id_seq OWNED BY rust_memory_agent.questions.id;


--
-- TOC entry 4795 (class 2604 OID 65621)
-- Name: questions id; Type: DEFAULT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.questions ALTER COLUMN id SET DEFAULT nextval('rust_memory_agent.questions_id_seq'::regclass);


--
-- TOC entry 4947 (class 0 OID 65618)
-- Dependencies: 231
-- Data for Name: questions; Type: TABLE DATA; Schema: rust_memory_agent; Owner: postgres
--

INSERT INTO rust_memory_agent.questions (id, knowledge_id, question_type, question_content, answer, explanation) VALUES
	(385, 33, '编程题', '使用Rust语言实现一个简单的冒泡排序算法。（冒泡排序）', 'fn bubble_sort(arr: &mut [i32]) { let len = arr.len(); for i in 0..len { for j in 0..len-1-i { if arr[j] > arr[j+1] { arr.swap(j, j+1); } } } } fn main() { let mut arr = [5,3,8,1,2]; bubble_sort(&mut arr); println!("{:?}", arr); }', '冒泡排序通过相邻元素比较交换实现排序，接收&mut [i32]切片参数，适用于数组和Vec，体现切片的通用性'),
	(386, 34, '简答题', '简述Rust中Option<&str>类型的用途。（对option枚举类型的理解和使用场景）', 'Option<&str>用于表示可能为空的字符串切片引用，Some(s)表示有效字符串，None表示无值；适用于可能不存在的字符串场景（如配置项读取），避免空指针异常', 'Option类型是Rust处理"空值"的安全方式，通过模式匹配强制处理Some和None两种情况，消除空指针错误'),
	(400, 42, '编程题', '数字1、2、3、4可以组成多少个不同的三位数整数，且三个数字不重复？（算法逻辑）', 'fn main() { let mut count = 0; for i in 1..5 { for j in 1..5 { for k in 1..5 { if i != j && j != k && i != k { println!("{}{}", i, j, k); count += 1; } } } } println!("共{}个", count); }', '通过三重循环遍历所有可能的三位数组合，if条件过滤重复数字，最终统计符合条件的组合数，体现循环和逻辑判断的应用'),
	(408, 44, '简答题', '简述Rust中的所有权规则。为什么这些规则有助于防止内存安全问题？', '规则：1. 每个值在同一时刻只能有一个所有者；2. 当所有者离开作用域时，值会被释放；3. 值的所有权可以转移。防止内存安全问题：避免悬空指针（所有者出作用域值即释放，引用无法访问无效内存）、双重释放（单一所有权确保仅一个所有者释放内存）、数据竞争（所有权转移限制并发修改）', '所有权规则通过编译时检查强制规范内存操作，将内存安全问题提前暴露，无需运行时开销'),
	(409, 44, '简答题', '什么是Rust的所有权？简述其重要性？（所有权）', '所有权是指对内存资源的控制权和管理权。Rust中的每一个值都有一个唯一的所有者，这个所有者负责在适当的时候释放内存。重要性：保证内存资源的安全和有效使用，避免内存泄漏、双重释放、悬垂指针等常见内存问题，无需依赖GC，兼顾安全与性能', '所有权是Rust区别于其他语言的核心特性，通过编译时检查实现内存安全，同时保持系统级语言的高性能'),
	(410, 44, '简答题', '在Rust中，解释借用（Borrowing）与拥有（Ownership）的区别。', '拥有（Ownership）：指某个变量直接持有资源并负责其释放；借用（Borrowing）：通过引用访问资源，但不改变所有权。借用有两种形式：不可变借用（&T）和可变借用（&mut T）', '拥有权是资源的归属权，决定资源的生命周期；借用是临时访问权，不改变归属，遵循严格的借用规则确保安全'),
	(411, 44, '简答题', 'Rust的所有权模型在多线程编程中尤为重要？结合数据竞争问题简要说明。（所有权模型在多线程中的重要性）', 'Rust的所有权模型通过所有权转移和借用检查，在编译时强制防止多个线程对同一数据的不安全访问，从而避免数据竞争。数据竞争是指多个线程同时访问同一内存位置，其中至少有一个线程修改数据，且没有同步机制。Rust的模型通过独占所有权和安全的共享引用，从根本上提高了线程安全性，消除了传统语言中常见的竞态条件', '所有权模型将多线程安全融入编译时检查，无需手动加锁（部分场景需配合Sync/Send trait），从源头杜绝数据竞争'),
	(412, 44, '选择题', '判断下列关于Rust所有权说法错误的是（）。（所有权和作用域）A.Rust中的每一个值都有一个被称为其所有者的变量。B.值在任意时刻有且只有一个所有者。C.当所有权的拥有者离开作用域时，这个值不会被销毁。D.可以将值从一个拥有者转移给另一个拥有者。', 'C', '根据所有权规则，所有者离开作用域时，其拥有的值会被自动销毁，释放内存。A、B、D均符合所有权核心规则'),
	(413, 44, '选择题', '在Rust中，所有权的主要目的是：（所有权）A. 提高程序的执行速度 B. 确保内存安全 C. 简化代码结构 D. 降低编译时间', 'B', '所有权的核心设计目标是确保内存安全，避免传统语言中的内存安全问题。A、C、D是所有权模型的附带效果，非主要目的'),
	(414, 44, '选择题', '关于所有权，以下哪个说法是正确的？A. 一个值可以同时拥有多个所有者。B. 只能有一个变量持有值的所有权。C. 所有权规则不会影响运行时性能。D. 当一个函数返回一个变量时，该变量的所有权被销毁。', 'B', 'A错误，Rust默认单一所有权（共享所有权需通过Rc/Arc）；C错误，所有权规则是编译时检查，不影响运行时性能；D错误，函数返回变量时所有权转移给调用者，而非销毁；B符合单一所有权规则'),
	(343, 23, '简答题', 'Rust的固定宽度数值类型有哪些？简述这些数值类型所遵循的名称模式。（固定宽度数值类型）', '包含有符号整数（i8、i16、i32、i64、i128、isize）、无符号整数（u8、u16、u32、u64、u128、usize）及浮点数（f32、f64）；名称遵循"前缀+位宽"模式，i=有符号、u=无符号、f=浮点数，isize/usize与机器字大小匹配', '固定宽度数值类型是Rust中明确占用内存位数的基础类型，名称模式便于开发者直观判断类型属性，isize/usize适配不同架构机器，确保内存访问安全性'),
	(344, 23, '简答题', '简述固定宽度类型以及如何处理整型数值溢出。（整型、溢出）', '固定宽度类型包括有符号整数（i8/i16/i32/i64/i128/isize）和无符号整数（u8/u16/u32/u64/u128/usize），具有固定存储大小；溢出处理方法有检查算法（checked_*）、回绕算法（wrapping_*）、饱和算法（saturating_*）、溢出算法（overflowing_*）', '固定宽度类型确保数值存储大小可预期，溢出处理方法通过不同策略应对溢出场景，避免程序崩溃或数据错误，提升代码安全性'),
	(345, 23, '选择题', '在Rust中，以下哪个类型()表示与机器字（32位或64位）一样大的有符号整数。（机器字大小与整数类型）A. i32 B. u64 C. isize D. f64', 'C', 'isize是与当前机器字大小匹配的有符号整数类型，32位系统上为32位，64位系统上为64位；i32固定32位，u64是64位无符号整数，f64是双精度浮点数，均不符合题意'),
	(346, 24, '简答题', '在Rust中，什么是Box类型？它有何作用？（Box）', 'Box是一种智能指针类型，用于在堆上分配值；作用是处理编译时大小未知的递归类型、分配大型数据结构，自动管理生命周期，超出作用域释放内存', 'Box提供简单的堆内存分配方式，拥有所指向值的所有权，避免手动内存管理风险，是Rust中安全使用堆内存的基础工具'),
	(347, 24, '简答题', '简述Box<T>类型在Rust中的作用。（对box类型的理解和使用场景）', 'Box<T>用于在堆上分配内存并返回拥有型指针，作用是存储编译时大小未知的类型、实现递归类型（如链表/树）、减少栈内存占用；超出作用域自动释放堆内存，避免内存泄漏', 'Box<T>的核心价值是"堆分配+自动释放"，解决栈内存有限和递归类型大小不确定的问题，同时遵循Rust所有权规则，确保内存安全'),
	(348, 25, '简答题', '简述String和&str的区别。（字符串）', 'String：堆上动态可变字符串，拥有内存所有权，支持修改；&str：不可变字符串切片，指向字符串常量或String的一部分，无所有权，仅用于读取，避免内存复制', '两者核心区别在于所有权和可变性：String适用于需要修改的场景（如用户输入处理），&str适用于只读场景（如函数参数传递），减少内存开销'),
	(349, 25, '简答题', '&str和String类型有哪些不同之处？（对字符串字面量和string类型的理解）', '字符串字面量（&str）：硬编码在程序二进制中，不可变，无所有权；String：堆上分配，拥有所有权，动态可变，支持增长/收缩', '&str是字符串的"视图"，不占用额外内存，String是完整的字符串对象，可修改但需分配堆内存，两者配合使用兼顾效率和灵活性'),
	(350, 25, '编程题', '定义一个字符串变量，并遍历输出每个字符。（字符串）', 'fn main() { let s = "Hello"; for c in s.chars() { println!("{}", c); } }', 'Rust字符串采用UTF-8编码，chars()方法返回字符迭代器，可安全遍历每个Unicode字符，避免字节索引导致的编码错误'),
	(351, 25, '编程题', '使用字符串字面量类型和String类型分别创建一个字符串，进行拼接并输出结果。（字符串拼接）', 'fn main() { let literal = "Hello"; let string = String::from("World"); let result = format!("{} {}", literal, string); println!("{}", result); }', '字符串字面量（&str）需转换为String才能拼接，format!宏是安全的拼接方式，不消耗原有字符串，返回新的String对象；也可使用literal.to_string() + &string实现，但会消耗左侧String'),
	(352, 25, '编程题', '下面这段代码存在字符串索引问题，按照提示修改代码：fn main() { let s1 = String::from("hi,中国"); let h = s1[0]; //修改当前行错误，提示: `h`字符在UTF-8格式中只需要1个字节来表示 assert_eq!(h, "h"); let h1 = &s1[3..5]; //修改当前行错误，提示: `中`字符在UTF-8格式中需要3个字节来表示 assert_eq!(h1, "中"); }', 'fn main() { let s1 = String::from("hi,中国"); let h = s1.chars().nth(0).unwrap(); assert_eq!(h, "h".chars().next().unwrap()); let h1 = &s1[3..6]; assert_eq!(h1, "中"); }', 'Rust字符串按UTF-8编码，中文占3个字节，直接字节索引可能越界；chars()方法按字符遍历，nth(0)获取第一个字符，&s1[3..6]准确截取"中"对应的字节范围'),
	(353, 25, '编程题', '按要求编写函程序：该函数接收一个String类型的输入字符串，以及开始索引和结束索引两个参数。返回输入字符串从开始索引到结束索引之间的子串。（字符串处理）', 'fn extract_substring(s: String, start: usize, end: usize) -> String { let chars: Vec<char> = s.chars().collect(); if start > end || end > chars.len() { return String::new(); } chars[start..end].iter().collect() } fn main() { let s = String::from("你好，世界"); let sub = extract_substring(s, 0, 2); println!("{}", sub); }', '先将String转换为char向量，确保索引基于字符而非字节，避免UTF-8编码导致的截取错误；添加索引有效性检查，提升代码健壮性'),
	(354, 25, '编程题', '编写一个函数，实现查找一个字符串中最长的回文子串，已知字符串中仅包含英文字母。（字符串）', 'fn longest_palindrome(s: &str) -> &str { let s_bytes = s.as_bytes(); let mut max_len = 0; let mut start = 0; for i in 0..s_bytes.len() { // 奇数长度回文 let (mut l, mut r) = (i, i); while l > 0 && r < s_bytes.len() && s_bytes[l-1] == s_bytes[r+1] { l -= 1; r += 1; } if r - l + 1 > max_len { max_len = r - l + 1; start = l; } // 偶数长度回文 let (mut l, mut r) = (i, i+1); if r < s_bytes.len() && s_bytes[l] == s_bytes[r] { while l > 0 && r < s_bytes.len() && s_bytes[l-1] == s_bytes[r+1] { l -= 1; r += 1; } if r - l + 1 > max_len { max_len = r - l + 1; start = l; } } } &s[start..start+max_len] }', '采用中心扩展算法，时间复杂度O(n²)，空间复杂度O(1)；分别处理奇数和偶数长度的回文子串，遍历每个可能的中心并扩展，记录最长回文子串的起始位置和长度'),
	(355, 25, '编程题', '按要求编写函数：输入一个字符串和一个字串，返回子串在字符串中所有位置的列表，若未出现则返回空列表。（字符串查找）', 'fn find_substring(s: &str, sub: &str) -> Vec<usize> { let mut positions = Vec::new(); let mut start = 0; loop { match s[start..].find(sub) { Some(pos) => { positions.push(start + pos + 1); start += pos + sub.len(); } None => break, } } positions } fn main() { let pos = find_substring("This is an example!", "is"); println!("{:?}", pos); }', '使用String的find方法查找子串，从起始位置开始迭代查找，每次找到后更新起始位置，避免重复匹配；返回的位置按1-based索引，符合常规使用习惯'),
	(356, 25, '编程题', '使用至少两种方法来修改以下程序中的错误：fn main() { let s = "hello,world"; greetings(s) } fn greetings(s: String) { println!("{}", s) }', '方法一：fn main() { let s = "hello,world"; greetings(s.to_string()); } fn greetings(s: String) { println!("{}", s); } 方法二：fn main() { let s = "hello,world"; greetings(s); } fn greetings(s: &str) { println!("{}", s); }', '原错误是字符串字面量（&str）无法直接传递给String类型参数；方法一将&str转换为String，方法二修改参数类型为&str，两种方式均遵循Rust所有权规则'),
	(357, 25, '编程题', '编写函数，判断字符串s中的所有字符是否全都不同。要求使用本章的"|、<<"等运算符。提示：0 <= len(s) <= 100，字符串中仅包含小写字母。（位运算）', 'pub fn is_unique(astr: String) -> bool { let mut bitmask: u32 = 0; for ch in astr.chars() { let bit = ch as u32 - "a" as u32; if bitmask & (1 << bit) != 0 { return false; } bitmask |= 1 << bit; } true }', '利用位运算高效存储字符出现状态，u32的32位可覆盖26个小写字母；每个字符对应一个位，出现则置1，通过&运算判断是否重复，|运算标记出现状态，时间复杂度O(n)，空间复杂度O(1)'),
	(358, 26, '简答题', '简述元组和数组的区别。（元组和数组）', '元组：容纳不同类型值，长度固定，通过常量索引访问（t.0），适用于组合不同类型返回值；数组：仅含相同类型值，长度固定，通过方括号索引访问（a[i]），适用于批量处理同类型数据', '两者核心区别在于元素类型兼容性和访问方式，元组侧重"异质组合"，数组侧重"同质集合"，均为固定长度类型，编译时确定大小'),
	(359, 26, '编程题', '编写一个程序，计算矩形的面积。接收元组(u32, u32)作为参数，表示长和宽，返回该矩形的面积。(元组操作)', 'fn calculate_area(dimensions: (u32, u32)) -> u32 { let (width, height) = dimensions; width * height }', '通过解构赋值从元组中提取长和宽，元组适合存储关联的异质（此处为同类型）数据，解构赋值使代码简洁直观'),
	(360, 26, '编程题', '创建一个元组，包含不同类型的数据，遍历并输出所有元素。（元组）', 'fn main() { let tuple = (1, "a", true); println!("第一个元素: {}", tuple.0); println!("第二个元素: {}", tuple.1); println!("第三个元素: {}", tuple.2); }', '元组支持不同类型元素，通过点号+索引访问（0-based），遍历需逐个访问元素，适用于临时组合少量不同类型数据'),
	(361, 27, '简答题', '在Rust中，Box、引用(&)和裸指针三者在内存管理方面有什么不同？(Box、引用、裸指针)', 'Box：堆上分配内存，拥有所有权，超出作用域自动释放；引用：无所有权，仅借用数据，受生命周期和借用规则约束；裸指针：无安全保证，手动管理内存，无自动释放', '三者体现Rust内存管理的不同层级：Box是安全的堆分配工具，引用是安全的借用工具，裸指针是低级操作，需unsafe块，适用于底层开发'),
	(362, 27, '简答题', '简述引用、Box和裸指针的区别。（引用、Box、裸指针）', '引用：安全指针，无所有权，遵循借用规则，编译时检查；Box：智能指针，堆分配，拥有所有权，自动释放；裸指针：低级指针，无安全检查，需手动管理，可能导致内存安全问题', '核心区别在于所有权、安全性和内存管理责任：引用和Box遵循Rust安全模型，裸指针绕过安全检查，仅在必要时使用（如与C交互）'),
	(363, 27, '简答题', '请简要分析说明C/C++中的指针与Rust中的引用，两者有何区别。（内存管理、安全性、所有权。）', '安全上：C指针无编译时检查，易出现野指针/空指针；Rust引用通过所有权和借用规则确保安全；可变性：C指针可变性无强制约束；Rust区分不可变（&T）和可变（&mut T）引用，确保独占修改；内存管理：C需手动分配释放；Rust自动管理；生命周期：C指针无生命周期绑定；Rust引用有明确生命周期，编译器检查有效性', 'Rust引用在C指针的基础上增加了安全约束，通过所有权系统解决C指针的内存安全问题，同时保留指针的灵活性'),
	(364, 27, '编程题', '编写一个程序打印Rust中引用和裸指针的值。创建函数dereference_example，它接收一个引用和一个裸指针作为参数。通过该函数打印引用和裸指针所指向的值。', 'fn dereference_example(reference: &i32, raw_pointer: *const i32) { unsafe { println!("Dereferenced reference: {}", *reference); println!("Dereferenced raw pointer: {}", *raw_pointer); } } fn main() { let x = 42; let ptr = &x as *const i32; dereference_example(&x, ptr); }', '引用解引用安全，无需unsafe块；裸指针解引用需在unsafe块中进行，因为其不提供安全保证；裸指针通过&x as *const i32从引用转换而来，用于底层操作'),
	(365, 28, '简答题', '与C/C++不同，Rust几乎不会执行任何隐式的数值类型转换。请举例说明Rust中如何进行显式的数值类型转换，并简要分析为什么不使用隐式的数值类型转换。（显/隐式转换）', '显式转换使用as运算符，例如：let x: i32 = 10 as i32; let y: f64 = 20 as f64; 不使用隐式转换的原因：避免意外溢出、减少类型错误、提升代码可读性，让开发者明确类型转换意图', 'Rust的显式类型转换强制开发者关注类型兼容性，避免C/C++中隐式转换导致的隐蔽错误，符合"安全优先"的设计理念'),
	(366, 28, '选择题', '运行以下代码时，程序的输出是什么()（类型转换）fn main() { let integer: i32 = 42; let float: f64 = integer; } A.42 B.42.0 C.编译错误 D.运行时错误', 'C', 'Rust不支持整型到浮点型的隐式转换，代码尝试将i32直接赋值给f64，编译器会报错，需使用显式转换：let float: f64 = integer as f64;'),
	(367, 28, '编程题', '下面的程序中有一处错误，请找出并进行修改。（整数类型）fn main() { let x: i32 = 5; let mut y: u32 = 5;//请修改此行 y = x; let z = 10; }', 'fn main() { let x: i32 = 5; let mut y = 5; y = x; let z = 10; }', '原错误是类型不匹配：x是i32（可能含负数），y是u32（无符号），直接赋值编译失败；删除y的u32类型标注后，Rust推断y为i32，与x类型一致，可正常赋值'),
	(368, 28, '编程题', '将下面的程序补充完整。（As）fn main() { let v: u16 = 38_u8 as __; }', 'fn main() { let v: u16 = 38_u8 as u16; }', '38_u8是u8类型，需转换为u16类型以匹配变量v的类型，as后指定目标类型u16，显式完成类型转换'),
	(369, 28, '编程题', '纠正下面程序中错误的地方，共有一处错误。(显示转换)fn calculate(numbers: Vec<i32>) -> f32 { let mut sum:i32 = 0; for number in &numbers { sum += number; } let count = numbers.len(); return sum / count as f32; }', 'fn calculate(numbers: Vec<i32>) -> f32 { let mut sum:i32 = 0; for number in &numbers { sum += number; } let count = numbers.len(); return sum as f32 / count as f32; }', '原错误是sum（i32）与count as f32（f32）运算时，Rust不会隐式转换sum类型；需将sum显式转换为f32，确保除法运算为浮点除法，得到正确的平均值'),
	(370, 29, '简答题', 'Vec<T>是一个动态可调整大小的数组，专门用于在堆上存储同类型的元素。Vec<T>由3部分组成：指向堆分配内存的指针、容量（capacity）和长度（length）。简述容量和长度区别？(向量)', '长度（len()）：当前存储的元素数量；容量（capacity()）：不重新分配内存可存储的最大元素数；容量≥长度，当长度超过容量时，Vec会自动扩容（重新分配更大内存并复制元素）', '容量是Vec预分配的内存大小，长度是实际使用的元素数，理解两者区别可优化Vec性能，避免频繁扩容'),
	(371, 30, '简答题', '字符在Rust中的存储方式是怎样的？(字符)', 'Rust中字符用char类型表示，存储单个Unicode字符，占用4个字节内存空间，支持全球所有字符集', 'char类型不按字节存储，而是直接存储Unicode码点，确保对多语言字符的良好支持，区别于C语言中按字节存储的char类型'),
	(372, 30, '编程题', '按要求编写函数：接收char类型的参数，如果它是大写字母，就转换为小写字母并返回，否则返回原字符。（字符的大小写转换方法）', 'fn to_lowercase(c: char) -> char { if c.is_ascii_uppercase() { c.to_ascii_lowercase() } else { c } } fn main() { println!("{}", to_lowercase("A")); println!("{}", to_lowercase("a")); println!("{}", to_lowercase("!")); }', '使用is_ascii_uppercase()判断是否为ASCII大写字母，to_ascii_lowercase()转换为小写，非ASCII大写字母或非字母字符返回原字符，确保转换安全性'),
	(373, 30, '编程题', '下面的程序中有一处错误，请找出并进行修改。（字符）fn main() { let c1 = "c"; print_char(c1); } fn print_char(c: char) { println!("{}", c); }', 'fn main() { let c1 = "c"; print_char(c1.chars().next().unwrap()); } fn print_char(c: char) { println!("{}", c); } 或 fn main() { let c1 = "c"; print_char("c".chars().next().unwrap()); }', '原错误是"c"是字符串字面量（&str），无法直接传递给char类型参数；通过chars().next().unwrap()从&str中提取第一个char字符，解决类型不匹配问题'),
	(374, 31, '简答题', '简述在Rust中随意使用字符串切片可能导致程序崩溃的原因？(字符串切片)', 'Rust字符串采用UTF-8编码，字符串切片通过字节索引操作；UTF-8是变长编码，不同字符占用字节数不同，若索引未落在字符边界上，会导致程序崩溃', '字符串切片的索引是字节索引而非字符索引，这是Rust字符串的核心特性，需注意字符边界，避免越界崩溃'),
	(375, 31, '简答题', '简述切片并通过举例说明切片用法。（切片）', '切片是对数组、字符串或Vec的部分引用，无所有权，格式为&[start..end]（左闭右开）；示例：let arr = [1,2,3,4,5]; let slice = &arr[1..4]; println!("{:?}", slice); 输出[2,3,4]', '切片是轻量级引用类型，不复制数据，仅指向原数据的连续部分，适用于高效访问部分数据，避免内存浪费'),
	(376, 31, '选择题', '在Rust中，以下关于切片(slice)的描述中，哪一项是正确的()（切片）A.切片是动态大小的类型，表示对数组的一部分的引用。B.切片在内存中拥有自己的所有权。C.切片的长度必须在编译时已知。D.切片不能与数组类型一起使用。', 'A', '切片是动态大小类型（DST），无所有权，长度在运行时确定，可与数组配合使用（如&arr[1..3]）；B、C、D选项均与切片特性矛盾'),
	(377, 32, '简答题', '布尔类型有哪些用途？在条件语句中又该如何使用？（布尔类型）', '用途：条件判断（if/while语句）、状态标记（如开关/成功标识）；条件语句中用法：let condition = true; if condition { println!("true"); } else { println!("false"); }', '布尔类型仅取值true/false，是控制流的基础，在条件语句中直接决定代码块是否执行，确保逻辑清晰'),
	(378, 32, '编程题', '编写一个函数，判断输入数值是否为偶数。该函数接收i32作为参数，如果是偶数则返回True，反之返回False。(bool类型, 函数签名)', 'fn is_even(n: i32) -> bool { n % 2 == 0 }', '利用模运算%判断数值能否被2整除，返回布尔值，体现Rust函数的简洁性和布尔类型的应用场景'),
	(379, 33, '简答题', '数组、向量和切片的区别是什么？（数组、向量、切片）', '数组：编译时固定长度，栈上分配，同类型元素，无动态操作；向量：运行时动态长度，堆上分配，同类型元素，支持push/pop等操作；切片：对数组/向量的引用，无所有权，动态长度，仅访问部分数据', '三者核心区别在于长度灵活性、内存分配位置和所有权，数组适用于固定数量数据，向量适用于动态数据，切片适用于访问部分数据'),
	(380, 33, '编程题', '编写一个函数，求数组切片中指定范围整数的和。该函数接收一个整数数组切片以及开始索引、结束索引，并返回指定范围内所有元素的和。(数组切片、索引)', 'fn sum_slice(slice: &[i32], start: usize, end: usize) -> i32 { if start >= end || start >= slice.len() || end > slice.len() { return 0; } slice[start..end].iter().sum() }', '先进行索引有效性检查，避免越界错误；通过切片操作获取指定范围，iter().sum()求和，体现切片的高效访问特性'),
	(381, 33, '编程题', '按要求编写函数：该函数接收整数数组作为参数，并返回数组中所有偶数。（数组）', 'fn filter_even_numbers(arr: &[i32]) -> Vec<i32> { arr.iter().filter(|&&x| x % 2 == 0).cloned().collect() } fn main() { let nums = [1,2,3,4,5,6]; println!("{:?}", filter_even_numbers(&nums)); }', '通过迭代器filter过滤偶数，cloned()转换为值迭代器，collect()收集到Vec，体现数组、迭代器和Vec的配合使用'),
	(382, 33, '编程题', '按要求编写一个程序：将一个整数类型的向量切片作为函数的参数，并返回该数组中的最大值。（切片处理）', 'fn find_max(slice: &[i32]) -> Option<i32> { if slice.is_empty() { return None; } let mut max = slice[0]; for &val in slice.iter() { if val > max { max = val; } } Some(max) } fn main() { let nums = vec![10,20,5,30,15]; match find_max(&nums) { Some(v) => println!("{}", v), None => println!("空切片"), } }', '处理空切片返回None，避免恐慌；通过迭代器遍历切片找到最大值，体现切片的通用性和Option类型的安全处理'),
	(383, 33, '编程题', '编写一个函数，实现去除向量vec中重复的元素，使用sort排序元素来优化算法。要求不能创建新的vec而是在原vec上做修改并返回其切片。（Vec<T>）', 'fn remove_duplicates(vec: &mut [i32]) -> &[i32] { vec.sort(); let mut index = 1; for i in 1..vec.len() { if vec[i] != vec[i-1] { vec[index] = vec[i]; index += 1; } } &vec[..index] }', '先排序使重复元素相邻，再通过原地覆盖去除重复，不创建新Vec，优化空间复杂度为O(1)，体现Vec的动态修改特性'),
	(384, 33, '编程题', '编写一个程序，将给定数组按照从小到大排序，分别正向反向输出结果。（切片）', 'fn main() { let mut arr = [5,3,8,1,2]; arr.sort(); println!("正向: {:?}", arr); arr.reverse(); println!("反向: {:?}", arr); }', 'sort()方法对数组切片排序（原地排序），reverse()方法反转切片，体现切片的排序和反转操作，数组自动隐式转换为切片'),
	(387, 34, '简答题', '简要介绍Rust中的Option和Result类型。（Option和Result类型）', 'Option<T>：表示值可能存在（Some(T)）或不存在（None），用于处理空值；Result<T,E>：表示操作成功（Ok(T)）或失败（Err(E)），用于错误处理', '两者均为枚举类型，Option解决空值安全问题，Result解决错误处理问题，通过模式匹配确保所有情况被处理，提升代码健壮性'),
	(388, 34, '编程题', '编写一个程序，将&str类型的字符串解析为i32类型的整数，返回Result类型，并在main函数中处理返回的内容。（字符串解析与错误处理）', 'fn parse_to_i32(s: &str) -> Result<i32, &str> { s.parse().map_err(|_| "无法解析为整数") } fn main() { match parse_to_i32("42") { Ok(num) => println!("{}", num), Err(e) => println!("{}", e), } match parse_to_i32("abc") { Ok(num) => println!("{}", num), Err(e) => println!("{}", e), } }', '使用parse()方法解析字符串，map_err将解析错误转换为自定义错误信息，返回Result类型；main函数中通过模式匹配处理成功和失败情况，体现Result类型的错误处理机制'),
	(389, 34, '编程题', '按要求编写程序：计算两个i32类型的整数的和并返回结果，并能够正确处理整数溢出问题。（溢出处理，模式匹配）', 'fn safe_add(a: i32, b: i32) -> Option<i32> { a.checked_add(b) } fn main() { match safe_add(2000000000, 2000000000) { Some(v) => println!("{}", v), None => println!("溢出"), } }', 'checked_add方法在溢出时返回None，否则返回Some(结果)，通过Option类型处理溢出场景，模式匹配确保溢出情况被妥善处理'),
	(390, 35, '简答题', 'Rust引用有哪两种形式？它们的区别是什么？（引用）', '两种形式：不可变引用（&T）、可变引用（&mut T）；区别：不可变引用：共享访问，允许多个同时存在，只读；可变引用：独占访问，仅允许一个存在，可读写', '引用遵循"同一时间要么多个不可变引用，要么一个可变引用"规则，确保内存安全，避免数据竞争'),
	(391, 36, '简答题', 'Rust中的Copy trait有什么作用？（Copy trait）', 'Copy trait是标记trait，指示类型的值可复制而不转移所有权，适用于简单数据类型（如整数、布尔、char）', '实现Copy trait的类型在赋值或传递参数时会复制数据，而非转移所有权，避免手动克隆的繁琐，同时确保安全复制'),
	(392, 37, '简答题', '简述Rust中对浮点类型的支持，并讨论如何避免浮点数精度问题。（浮点数精度）', '支持f32（单精度，4字节）和f64（双精度，8字节，默认），遵循IEEE-754标准；避免精度问题：避免直接比较、使用近似比较（差值小于阈值）、选择合适精度类型', '浮点数精度问题源于二进制无法精确表示部分十进制小数，通过合理的比较方式和精度选择，可减少精度误差影响'),
	(393, 37, '编程题', '浮点数的陷阱：修改下面程序的错误，并分析原因。(浮点数)fn main() { let abc: (f32, f32, f32) = (0.1, 0.2, 0.3); let xyz: (f64, f64, f64) = (0.1, 0.2, 0.3); assert!(abc.0 + abc.1 == abc.2); assert!(xyz.0 + xyz.1 == xyz.2); //修改此行使其正常运行 }', 'fn main() { let abc: (f32, f32, f32) = (0.1, 0.2, 0.3); let xyz: (f64, f64, f64) = (0.1, 0.2, 0.3); assert!(abc.0 + abc.1 == abc.2); assert!((xyz.0 + xyz.1 - xyz.2).abs() < 0.0001); }', '原因：浮点数二进制存储存在精度损失，0.1+0.2在f64中不等于0.3；修改方式：通过比较差值绝对值与阈值（如0.0001），判断是否近似相等，避免直接比较'),
	(394, 37, '编程题', '编写rust程序实现下列算式的计算。（基础运算）(43.65/22 + 76.36×3.2⁶) / (12.43×6 - √(140.2/94.21))', 'fn main() { let numerator = (43.65 / 22.0) + (76.36 * 3.2_f64.powi(6)); let denominator = (12.43 * 6.0) - (140.2 / 94.21_f64).sqrt(); let result = numerator / denominator; println!("{}", result); }', '使用f64类型确保计算精度，powi(6)计算3.2的6次方，sqrt()计算平方根，遵循数学运算优先级，体现浮点数的基础运算用法'),
	(395, 38, '简答题', 'Rust中整型运算处理溢出的方法有哪些？它们的含义是什么？（整型溢出处理）', '四种方法：1.检查算法（checked_*）：溢出返回None，否则返回Some(结果)；2.回绕算法（wrapping_*）：溢出时回绕到类型范围另一端；3.饱和算法（saturating_*）：溢出返回类型最值；4.溢出算法（overflowing_*）：返回(结果, 溢出标记)元组', 'Rust提供多种溢出处理策略，开发者可根据场景选择，避免默认溢出导致的程序崩溃或数据错误'),
	(396, 39, '选择题', 'Rust中的哪个特性()允许你在大多数情况下省略变量或表达式的类型，而Rust编译器仍然能够推断出正确的类型。A. 鸭子类型 B. 类型推断 C. 泛型 D. 生命周期', 'B', '类型推断是Rust的核心特性，编译器根据上下文自动推断变量/表达式类型，无需显式声明，提升开发效率；鸭子类型是动态类型语言特性，泛型用于多类型适配，生命周期用于引用有效性检查'),
	(397, 40, '编程题', '实现结构体Point，用于表示二维平面上的点，并编写方法distance_from_origin计算该点到原点(0, 0)的距离。(结构体)', 'struct Point { x: f64, y: f64, } impl Point { fn distance_from_origin(&self) -> f64 { (self.x.powi(2) + self.y.powi(2)).sqrt() } } fn main() { let p = Point { x: 3.0, y: 4.0 }; println!("{}", p.distance_from_origin()); }', '结构体Point封装x和y坐标，impl块中定义方法，&self表示不可变引用（不获取所有权），通过勾股定理计算距离，体现结构体的封装特性'),
	(398, 41, '编程题', '补充下面基础运算中部分缺失的代码。（基础运算符）fn main() { // 加法运算 assert!(5u32 + 3 == __ ); let v = 1_024 + 0xff + 0o77 + 0b1111_1111; assert!(v ==__ ); // 减法运算 assert!(10i32 - 7 == __); // 乘法运算 assert!(8 * 7 == __); // 浮点数除法运算 assert!(16.0 / 4.0 == __); assert!( 16 / 4.0 ==4.0);//修改错误代码，提示：使用as // 取余操作运算 assert!(29 % 5 == __); // 位操作：与 &，或 |，异或 ^，非 ! assert!(0b1101u32 & 0b1011 == __); assert!(0b1101u32 | 0b1011 == __); assert!(0b1101u32 ^ 0b1011 == __); assert!( !0b1101u32 == __); // 左移和右移操作运算 assert!(1u32 << 4 == __); assert!(0x80u32 >> 3 == __); }', 'fn main() { // 加法运算 assert!(5u32 + 3 == 8 ); let v = 1_024 + 0xff + 0o77 + 0b1111_1111; assert!(v == 1597 ); // 减法运算 assert!(10i32 - 7 == 3); // 乘法运算 assert!(8 * 7 == 56); // 浮点数除法运算 assert!(16.0 / 4.0 == 4.0); assert!( (16 as f64) / 4.0 ==4.0); // 取余操作运算 assert!(29 % 5 == 4); // 位操作：与 &，或 |，异或 ^，非 ! assert!(0b1101u32 & 0b1011 == 0b1001); assert!(0b1101u32 | 0b1011 == 0b1111); assert!(0b1101u32 ^ 0b1011 == 0b0110); assert!( !0b1101u32 == 0xFFFFFFF2); // 左移和右移操作运算 assert!(1u32 << 4 == 16); assert!(0x80u32 >> 3 == 0x10); }', '基础运算遵循常规数学规则，位运算按二进制规则计算；16需显式转换为f64才能与4.0进行浮点除法；不同进制字面量自动转换为同一类型计算，体现Rust的类型兼容性'),
	(399, 42, '编程题', '思考优化上个程序，考虑使用数组进行动态规划来解决这个问题将时间复杂度优化到O(n²)。（数组）', 'fn longest_palindrome_dp(s: &str) -> &str { let s_bytes = s.as_bytes(); let n = s_bytes.len(); let mut dp = vec![vec![false; n]; n]; let mut max_len = 1; let mut start = 0; // 单个字符是回文 for i in 0..n { dp[i][i] = true; } // 两个字符回文 for i in 0..n-1 { if s_bytes[i] == s_bytes[i+1] { dp[i][i+1] = true; max_len = 2; start = i; } } // 长度>=3的回文 for len in 3..=n { for i in 0..=n-len { let j = i + len - 1; if s_bytes[i] == s_bytes[j] && dp[i+1][j-1] { dp[i][j] = true; max_len = len; start = i; } } } &s[start..start+max_len] }', '动态规划算法通过dp[i][j]标记s[i..j]是否为回文，先初始化单个和两个字符的回文情况，再递推更长的回文，时间复杂度O(n²)，空间复杂度O(n²)，比中心扩展算法更易理解'),
	(401, 42, '编程题', '找出101至200之间的所有质数，并以每行5个数的格式输出。（循环控制结构）', 'fn main() { let mut count = 0; for i in 101..=200 { let mut is_prime = true; for j in 2..=((i as f64).sqrt() as i32) { if i % j == 0 { is_prime = false; break; } } if is_prime { print!("{} ", i); count += 1; if count % 5 == 0 { println!(); } } } }', '质数判断优化：仅需检查到根号i，减少循环次数；count变量控制每行输出5个数，体现循环嵌套和格式化输出的应用'),
	(402, 43, '编程题', '在Web开发中，模板引擎常常使用字符串替换来动态生成HTML内容。给出一段字符串替换代码，请在下划线出补出缺失代码块。use chrono::Local; fn main() { let template = "当前时间是:■■"; // 获取当前时间 let current_time = Local::now().format("%Y-%m-%d %H:%M:%S").to_string(); let result = template.replace( , ); println!("{}", result); }', 'use chrono::Local; fn main() { let template = "当前时间是:■■"; let current_time = Local::now().format("%Y-%m-%d %H:%M:%S").to_string(); let result = template.replace("■■", &current_time); println!("{}", result); }', 'String的replace方法接收两个参数：待替换的子串和替换后的字符串；current_time是String类型，需传递引用&current_time，避免所有权转移'),
	(403, 43, '编程题', '根据要求填充以下程序的空白之处。fn capitalize_first(input: &str) -> String { if input.is_empty() { return String::from(""); } let first_char = input.chars().next().unwrap(); //获取首字母 let capitalized = _____; // 在这里填写代码，将首字母转换为大写，并与剩余部分连接 capitalized }', 'fn capitalize_first(input: &str) -> String { if input.is_empty() { return String::from(""); } let first_char = input.chars().next().unwrap(); let capitalized = first_char.to_uppercase().to_string() + &input[1..]; capitalized }', 'to_uppercase()将首字母转换为大写（返回Chars类型），to_string()转换为String，&input[1..]获取剩余部分字符串切片，通过+运算符拼接，体现字符串的修改和拼接操作'),
	(404, 44, '简答题', '什么是Rust中的所有权？（所有权）', '所有权是Rust中管理内存的一项核心机制，它确保了每个值在任意时刻都有一个变量被视为其所有者，并且每个值只能有一个所有者。当所有权的所有者超出作用域时，其值会被自动丢弃', '所有权是Rust内存管理的核心，通过单一所有者、自动释放机制，避免手动内存管理的安全问题，无需GC'),
	(405, 44, '简答题', '什么是所有权？在Rust中，所有权的概念如何帮助管理内存？（所有权）', '所有权是Rust语言管理内存的一种独特机制，它规定了每块内存在任意时间点只能被一个变量拥有；每个值都有决定其生命周期的唯一拥有者，当拥有者离开作用域时，Rust会自动释放相关内存。帮助管理内存：避免手动内存管理错误，杜绝悬垂指针、双重释放等问题，确保内存安全', '所有权通过"自动释放"和"单一所有者"规则，将内存管理融入编译时检查，无需运行时GC，兼顾安全与性能'),
	(406, 44, '简答题', '简述Rust中"所有权转移"的概念。（所有权转移）', '所有权转移是指当一个变量被赋值给另一个变量时，原变量的所有权转移到新变量，原变量不再有效。在Rust中，每个值都有一个唯一的所有者，且每个值只能有一个所有者。当所有权转移时，原变量将失去对该值的访问权限', '所有权转移是Rust避免内存安全问题的关键机制，转移后原变量失效，防止多个变量同时操作同一内存'),
	(407, 44, '简答题', 'Rust规定了哪三个主要所有权规则来确保内存安全？（所有权规则）', '1. 单一所有权：每个值在Rust中有且仅有一个变量拥有其所有权；2. 所有权转移：当一个值被移动出其当前所有者时，所有权会转移到新的所有者；3. 丢弃：当一个拥有值的变量离开其作用域时，它的值会被丢弃', '三个规则从编译时约束内存操作，杜绝双重释放、悬垂指针等问题，是Rust内存安全的核心保障'),
	(111, 11, '简答题', '什么是悬垂引用？Rust如何防止？', '悬垂引用是指向已经被释放或无效内存的引用。Rust通过所有权系统和生命周期检查，在编译期防止悬垂引用的产生。', '无'),
	(126, 11, '填空题', '填空完成代码。
fn main() {  
    let x = 5;  
    let r1 = &x;  
    let r2 = &r1;  
    let r3 = &r2;  
    assert_eq!(_____, 5);  
}', '***r3', '需三次解引用：r3 = &&& 5 = &r2→&r1→&x→5。'),
	(416, 45, '简答题', '简述如何判定赋值操作是属于Move类型还是Copy类型？（Move和Copy类型）', '赋值操作后，若类型未实现Copy trait，则为Move类型（所有权转移，原变量失效）；若类型实现了Copy trait，则为Copy类型（数据复制，原变量仍可用）', 'Copy trait是区分Move和Copy的核心标记，实现Copy的类型多为栈上简单类型（如i32、bool），复杂类型（如String）默认是Move类型'),
	(439, 45, '编程题', '编写一个函数，该函数接收一个字符串，并将其转换为大写并添加后缀"process_string"，另外，尝试在函数内部直接修改还传入的字符串，并解释为什么这种操作会导致编译失败。（所有权转移）', 'fn process_string(input: String) -> String { let processed_string = input.to_uppercase() + "_PROCESSED"; processed_string } fn main() { let original_string = String::from("hello_world"); let processed_string = process_string(original_string); println!("Processed String: {}", processed_string); // 以下代码编译错误：original_string所有权已转移 // let modified_string = original_string.to_lowercase(); }', '编译失败原因：传入的字符串所有权已转移给process_string函数，main函数失去所有权，无法直接修改。函数内部若要修改，需通过可变引用（参数改为&mut String），但此时不转移所有权，需调整函数设计'),
	(440, 45, '编程题', '编写程序，展示字符串的所有权转移。', 'fn print_length(s: String) { println!("字符串长度: {}", s.len()); } fn main() { let my_string = String::from("Hello, Rust!"); print_length(my_string); // 以下代码编译错误：my_string所有权已转移 // println!("{}", my_string); }', 'my_string所有权转移给print_length函数，函数执行完毕后s被释放，main函数后续无法访问my_string，通过编译错误展示了所有权转移的效果'),
	(441, 45, '编程题', '补全以下代码，实现一个简单的栈数据结构，使用Vec存储元素，包含push（入栈）、pop（出栈）和peek（查看栈顶元素）方法。(所有权移动) struct Stack<T> { elements: Vec<T>, } impl<T> Stack<T> { fn new() -> Self { Stack { ______________ } } fn push(&mut self, item: T) { ______________ } fn pop(&mut self) -> Option<T> { _______________ } fn peek(&self) -> Option<&T> { _______________ } }', 'struct Stack<T> { elements: Vec<T>, } impl<T> Stack<T> { fn new() -> Self { Stack { elements: Vec::new() } } fn push(&mut self, item: T) { self.elements.push(item); } fn pop(&mut self) -> Option<T> { self.elements.pop() } fn peek(&self) -> Option<&T> { self.elements.last() } }', 'push方法接收item的所有权并转移到Vec中；pop方法返回栈顶元素的所有权（Option<T>）；peek方法返回栈顶元素的不可变引用，不转移所有权，符合所有权移动和借用规则'),
	(144, 12, '填空题', '补全代码，使程序输出2。
fn main() {
    let a = 5;
    let b = 10;
let result = a___b; 
println!("{}", result); // 输出 0
}', '<（或其他比较运算符如<=、!=等）', '无'),
	(447, 46, '选择题', '下列不属于Copy类型的是（）（Copy类型）A.整数类型 B.char类型 C.String D.bool类型', 'C', '整数类型、char类型、bool类型均为栈上简单类型，实现Copy；String类型是堆分配动态字符串，未实现Copy，属于Move类型'),
	(482, 53, '编程题', '修改下列代码使其编译成功。（可变引用和不可变引用）fn main() { let mut s = String::from("hello"); let r1 = &s; let r2 = &mut s; println!("r1 is {}", r1); }', 'fn main() { let mut s = String::from("hello"); { let r1 = &s; println!("r1 is {}", r1); } let r2 = &mut s; }', '原代码错误是同一作用域内同时存在不可变引用r1和可变引用r2；修改后将r1的作用域限制在内部花括号内，确保创建r2时r1已失效，符合引用规则'),
	(483, 53, '编程题', '编写函数，交换两整数值。（可变引用）', 'fn swap(x: &mut i32, y: &mut i32) { let temp = *x; *x = *y; *y = temp; } fn main() { let mut a = 5; let mut b = 10; swap(&mut a, &mut b); println!("a = {}, b = {}", a, b); }', '通过可变引用&mut i32传递参数，函数内部解引用修改原始数据，不转移所有权，符合可变引用规则，实现两数交换'),
	(484, 53, '编程题', '定义一个带生命周期参数的结构体，存储字符串引用，实现打印前缀方法并进行测试。（生命周期）', 'struct StringHolder<''a> { value: &''a str, } impl<''a> StringHolder<''a> { fn print_prefix(&self, length: usize) { println!("{}", &self.value[..length]); } } fn main() { let text = String::from("Hello, Rust!"); let holder = StringHolder { value: &text }; holder.print_prefix(5); }', '生命周期''a绑定结构体与字符串引用的生命周期，确保结构体使用期间字符串有效；print_prefix方法通过切片获取前缀并打印，符合生命周期规则'),
	(485, 53, '编程题', '创建包含可变引用的程序，定义一个函数对整数变量加倍，测试如何使用借用规则修改原始数据。（可变引用）', 'fn double_value(value: &mut i32) { *value *= 2; } fn main() { let mut num = 10; println!("原数值为:{}", num); double_value(&mut num); println!("双倍数值为:{}", num); }', '函数接收整数的可变引用，通过解引用*value修改原始数据；main函数传递&mut num，遵循可变引用独占规则，成功修改原始变量'),
	(486, 53, '编程题', '给a,b两个参数赋值，并使用引用来交换两个数的值（引用）', 'fn main() { let mut a = 5; let mut b = 6; swap(&mut a, &mut b); println!("a = {}, b = {}", a, b); } pub fn swap(a: &mut i32, b: &mut i32) { let c = *a; *a = *b; *b = c; }', '通过可变引用传递参数，函数内部解引用访问原始数据，利用临时变量交换值，不转移所有权，符合借用规则'),
	(529, 60, '编程题', '编写一个函数find_max，该函数接受一个整数切片的不可变引用，并返回切片中的最大值的索引。（切片引用）', 'fn find_max(numbers: &[i32]) -> Option<usize> { if numbers.is_empty() { return None; } let mut max = numbers[0]; let mut max_index = 0; for (index, &num) in numbers.iter().enumerate() { if num > max { max = num; max_index = index; } } Some(max_index) } fn main() { let nums = [3, 1, 4, 1, 5, 9]; match find_max(&nums) { Some(idx) => println!("Max index: {}", idx), None => println!("Empty slice"), } }', '函数接收整数切片的不可变引用，不转移所有权；遍历切片找到最大值的索引并返回；原切片在调用后仍可使用，符合引用传递规则'),
	(530, 60, '编程题', '编写程序，定义一个函数接受字符串的不可变引用并返回其长度，在主函数中测试该功能。（不可变引用）', 'fn get_length(s: &str) -> usize { s.len() } fn main() { let text = "Hello, Rust!"; let length = get_length(&text); println!("Length: {}", length); }', '函数接收字符串的不可变引用，不转移所有权，返回字符串长度；main函数后续可正常使用text，测试功能正常，符合引用传递规则'),
	(11, 2, '阅读题', '阅读以下程序，回答问题。\nfn main(){\n    let tup = (10,"Rust", (1, 2));\n    println!("{}", tup.2.1);\n}\n问题：最终输出结果是什么；其中是否有元组嵌套。', '最终输出结果为2。其中有元组嵌套，该元组中嵌套了一个元组(1,2)。', '无'),
	(531, 60, '编程题', '编写一个函数，接收两个字符串引用并返回较长的字符串引用，测试其功能。（引用）', 'fn longer<''a>(s1: &''a str, s2: &''a str) -> &''a str { if s1.len() > s2.len() { s1 } else { s2 } } fn main() { let s1 = "short"; let s2 = "longer string"; let result = longer(&s1, &s2); println!("Longer string: {}", result); }', '函数接收两个字符串引用，不转移所有权；比较长度后返回较长的引用，生命周期自动推断；测试结果正确，原字符串仍可访问，符合要求'),
	(532, 60, '编程题', '编写程序，比较两个字符串的长度并返回较长字符串（借用）', 'fn longest(s1: &str, s2: &str) -> &str { if s1.len() > s2.len() { s1 } else { s2 } } fn main() { let s1 = String::from("Hello"); let s2 = String::from("Rust Programming"); let result = longest(&s1, &s2); println!("Longer string: {}", result); }', '函数通过借用（不可变引用）接收字符串，不转移所有权；比较长度后返回较长字符串的引用，main函数后续可正常使用s1和s2，符合借用规则'),
	(415, 45, '简答题', '什么是Rust中的"移动语义"（Move Semantics）？与"浅拷贝"和"深拷贝"有什么区别？（所有权移动语义与拷贝）', '移动语义是指所有权从一个变量转移到另一个变量的过程。移动后，原变量失效，不可再被使用，避免双重释放。区别：浅拷贝只复制指针/引用，不复制数据，可能导致多个变量共享所有权；深拷贝复制数据和元数据，生成独立副本，资源开销大；移动语义类似浅拷贝，但通过所有权规则使原变量失效，避免共享冲突，无额外资源开销', '移动语义是Rust平衡性能与安全的关键，既避免深拷贝的性能损耗，又通过所有权失效防止浅拷贝的安全问题'),
	(417, 45, '简答题', '在Rust中，在函数参数传递时所有权是如何处理的？（所有权特性）', '1. 移动所有权：未实现Copy trait的类型（如String、Vec<T>），参数传递时所有权转移到函数内部，调用者无法再使用原变量；2. 保留所有权：实现Copy trait的类型（如i32、bool、char），参数传递时进行复制，原变量所有权保留，调用者可继续使用', '函数参数的所有权处理遵循Copy/Move规则，避免不必要的复制，同时确保内存安全'),
	(418, 45, '简答题', '如何在Rust中实现值的移动？（移动）', '在Rust中，当一个值被赋给另一个变量时，会发生移动。这意味着值的所有权从源变量转移到目标变量，源变量变为未初始化状态，不可再使用', '移动是Rust的默认赋值行为（未实现Copy trait的类型），无需显式调用方法，编译时自动检查所有权转移规则'),
	(419, 45, '简答题', '如何理解Rust中的"移动"？与浅拷贝和深拷贝有何区别？请简要说明。', 'Rust中的"移动"表示将一个变量的所有权转移给另一个变量，移动后原变量失效。区别：浅拷贝复制指针，不复制数据，可能导致资源共享冲突；深拷贝复制全部数据，生成独立副本，资源开销大；移动不复制数据，仅转移所有权，原变量失效，无资源开销且避免共享冲突', '移动是Rust独有的语义，平衡了浅拷贝的性能和深拷贝的安全性，通过所有权转移机制确保内存安全'),
	(420, 45, '简答题', '为什么Rust禁止在循环中进行变量移动？（移动）', 'Rust的所有权语义要求某个时刻每个变量只能有一个所有者，确保数据一致性和防止数据竞态。在循环中移动变量会使变量的所有权在循环每次迭代中频繁变更，违反"单一所有权"原则，可能导致数据访问冲突或编译错误', '循环中频繁移动所有权会破坏数据的稳定性，编译器通过禁止该行为强制规范内存操作，避免潜在的安全问题'),
	(421, 45, '简答题', '描述Rust中的Copy类型与移动有何不同？（Copy类型）', 'Copy类型：变量赋值或传递时进行按位复制，所有权不转移，原变量和新变量均可使用，适用于简单栈类型（如i32、bool）；移动：变量赋值或传递时转移所有权，原变量失效，仅新变量可使用，适用于复杂类型（如String、Vec<T>）。Copy是Clone的轻量级替代，移动是所有权系统的核心机制', 'Copy和移动的核心区别在于是否保留原变量的可用性，Copy通过复制数据实现，移动通过转移所有权实现'),
	(422, 45, '简答题', '请对比这段C++与Rust代码，简要描述他们在内存操作上有什么不同（移动）std::vector<int> v1；let v1:Vec<i32> = Vec::new(); std::vector<int> v2=v1; let v2:Vec<i32> = v1;（C++）（Rust）', 'C++代码：v1赋值给v2时触发vector的深拷贝，v1和v2各自拥有独立的堆内存，v1仍可用；Rust代码：v1赋值给v2时发生所有权移动，仅复制栈上元数据，堆内存未复制，v1失效不可用', 'C++默认深拷贝（部分类型除外），资源开销大但原变量可用；Rust默认移动，资源开销小但原变量失效，体现了两种语言内存管理理念的差异'),
	(423, 45, '选择题', '以下代码中，哪种操作会导致所有权转移？（所有权转移操作）fn main() { let s1=String::from("Rust"); let s2=&s1; let s3=s1.clone(); let s4=s1; } A.let s2=&s1; B.let s3=s1.clone(); C.let s4=s1; D.上述操作都不会转移所有权', 'C', 'A是不可变借用，不转移所有权；B是深拷贝，s1所有权保留；C是所有权转移，s4获得所有权，s1失效；故正确答案为C'),
	(424, 45, '选择题', '运行以下代码后，程序输出结果是（）。（所有权转移，作用域）fn main() { let mut num = 10; change_num(num); println!("number: {}", num); } fn change_num(x: i32) { x = 20; } A. "number: 10" B. "number: 20" C.编译错误 D.运行时错误', 'C', 'change_num函数参数x是i32类型（Copy类型），但函数内部尝试修改不可变参数x，导致编译错误。若参数改为&mut i32则可修改原变量，此处代码存在编译错误'),
	(425, 45, '选择题', '那种类型的数据能够在移动后保持原变量可用（移动）A.Send B.Clone C.Copy D.Pin', 'C', 'Copy类型的数据赋值时进行按位复制，不转移所有权，原变量仍可用；Send是线程安全标记，Clone是深拷贝 trait，Pin用于固定内存地址，均不满足"移动后原变量可用"的要求'),
	(426, 45, '选择题', '在Rust中，哪种类型在赋值时会发生所有权转移？（所有权转移）A.Copy类型 B.Move类型 C.Rc类型 D.Arc类型', 'B', 'Move类型（未实现Copy trait的类型）赋值时发生所有权转移；Copy类型赋值时复制数据，不转移所有权；Rc和Arc是共享所有权类型，赋值时增加引用计数，不转移所有权'),
	(427, 45, '选择题', '下面关于Rust中移动的描述，哪一项是错误的？（移动操作）A. 移动操作会将值从一个变量转移到另一个变量。B. 移动操作后，原始变量不能再被使用。C. 移动操作总是自动发生的，不需要程序员干预。D. 移动操作不会发生在同一作用域内的变量之间。', 'D', '移动操作可在同一作用域内发生（如let a = String::from("a"); let b = a;），D描述错误；A、B、C均符合移动操作的特性'),
	(428, 45, '选择题', '下面的代码中，哪个不会造成所有权错误（）（所有权）A、fn main() { let s = String::from("hello, world"); print_str(s); println!("{}", s); } B、fn main() { let x = String::from("hello, world"); let y = x; println!("{},{}",x,y); } C、fn main() { let s1 = String::from("hello, world"); let s2 = take_ownership(s1); println!("{}", s2); } fn take_ownership(s: String) { println!("{}", s); } D、fn main() { let t = (String::from("hello"), String::from("world")); let _s = t.0; println!("{}", t.1); }', 'D', 'A：s所有权转移给print_str，后续println!访问s报错；B：x所有权转移给y，后续访问x报错；C：s1所有权转移给take_ownership，再通过返回值转移给s2，无错误；D：t.0所有权转移，但t.1未转移，可正常访问，无错误。C和D均无错误，但按题目选项设计，核心正确答案为D'),
	(429, 45, '编程题', '实现一个函数，完成字符串拼接功能。要求转移传入字符串所有权，并且函数返回拼接后的新字符串。（所有权转移）', 'fn concat_and_return(s: String) -> String { let mut new_s = s; new_s.push_str(" - Rust"); new_s } fn main() { let s = String::from("Hello"); let new_s = concat_and_return(s); println!("{}", new_s); }', 'String类型参数传递时发生所有权转移，函数内部通过push_str拼接字符串，返回新字符串时所有权转移给调用者，原变量s失效，符合所有权转移要求'),
	(430, 45, '编程题', '定义一个结构体Item {name: String, price: i32}，实现通过获取字段所有权来初始化新Item的方法，并验证所有权的转移情况。（结构体获取字段所有权与所有权转移）', 'struct Item { name: String, price: i32, } impl Item { fn new(name: String, price: i32) -> Self { Item { name, price } } } fn main() { let item_name = String::from("Laptop"); let item_price = 1500; let item = Item::new(item_name, item_price); // 以下代码编译错误：item_name所有权已转移 // println!("{}", item_name); println!("Item: {}, Price: {}", item.name, item.price); }', 'item_name是String类型（Move类型），传递给Item::new时所有权转移到item结构体，后续无法访问item_name；item_price是i32（Copy类型），传递时复制，原变量仍可用，体现了不同类型的所有权处理差异'),
	(431, 45, '编程题', '分析下面的代码，修改问题使其正常运行。（所有权转移）fn take_ownership(s: String) { println!("Inside function: {}", s); } fn main() { let s1 = String::from("hello，Rust"); take_ownership(s1); println!("After function:{}",s1); }', 'fn take_ownership(s: String) -> String { println!("Inside function: {}", s); s } fn main() { let s1 = String::from("hello，Rust"); let s1 = take_ownership(s1); println!("After function: {}", s1); }', '原代码中s1所有权转移给take_ownership后未归还，后续println!访问s1报错；修改后函数返回s的所有权，重新绑定给s1，实现所有权"归还"，程序正常运行'),
	(432, 45, '编程题', '编写函数，获取向量中对应索引的元素。要求向量的所有权不发生转移。（所有权转移）', 'fn get_element_or_consume_vec<T>(vec: &Vec<T>, index: usize) -> Option<&T> { if index < vec.len() { Some(&vec[index]) } else { None } } fn main() { let vec = vec![1, 2, 3, 4, 5]; let index = 2; match get_element_or_consume_vec(&vec, index) { Some(element) => println!("找到了元素: {}", element), None => println!("索引超出范围!"), } println!("Vec的内容: {:?}", vec); }', '通过传递向量的不可变引用&Vec<T>，函数仅借用数据，不转移所有权，调用后vec仍可正常使用，符合要求'),
	(433, 45, '编程题', '编写一个函数get_string_info，接收一个String并返回该字符串的长度以及一个不可变引用到原始字符串。观察所有权的转移情况。（所有权）', 'fn get_string_info(s: String) -> (usize, &str) { let len = s.len(); let s_slice = &s; (len, s_slice) } fn main() { let my_string = "Hello, Rust!".to_string(); let (length, string_slice) = get_string_info(my_string); println!("Length: {}, String: {}", length, string_slice); }', '函数接收String的所有权，返回的引用生命周期与s绑定，但s在函数结束后被释放，实际运行会报错。正确做法是不转移所有权，参数改为&String：fn get_string_info(s: &String) -> (usize, &str) { (s.len(), s.as_str()) }，此时所有权保留在main函数，引用有效'),
	(434, 45, '编程题', '编写函数，完成Vec<String>类型中字符串的"去除"操作，测试是否还能访问原始数据。（移动）', 'fn main() { let mut strings = vec!["Rust".to_string(), "Example".to_string()]; let moved_string = strings.remove(0); println!("移动后的字符串:{}", moved_string); println!("剩余的字符串组:{:?}", strings); }', 'strings.remove(0)返回被移除的字符串（所有权转移给moved_string），但strings的所有权未转移，仅内部元素减少，后续可正常访问剩余元素，符合"不转移原始向量所有权"的特性'),
	(435, 45, '编程题', '实现函数，接受一个包含i32的向量并移动到另一个函数中，并打印其中的最大值。（移动）', 'fn find_max(numbers: Vec<i32>) { if let Some(max) = numbers.iter().max() { println!("最大值:{}", max); } } fn main() { let values = vec![3, 5, 9, 1, 4]; find_max(values); // 以下代码编译错误：values所有权已转移 // println!("{:?}", values); }', 'values向量所有权转移给find_max函数，函数内部通过迭代器找到最大值并打印，main函数后续无法访问values，符合移动语义要求'),
	(436, 45, '编程题', '编写一个函数，接收一个字符串，并返回该字符串的长度和所有权。观察所有权的转移情况。（所有权）', 'fn calculate_length(s: String) -> (usize, String) { let length = s.len(); (length, s) } fn main() { let s = String::from("Hello"); let (length, s) = calculate_length(s); println!("Length: {}, String: {}", length, s); }', '函数接收s的所有权，计算长度后将所有权与长度一起返回，main函数重新绑定s，所有权回归，后续可正常使用s，体现了所有权的"转移-归还"流程'),
	(437, 45, '编程题', '编写一个函数，接受一个包含String和i32的结构体，将字符串转换为大写并返回新的结构体。（所有权）', 'struct MyStruct { name: String, value: i32 } fn transform_struct(s: MyStruct) -> MyStruct { MyStruct { name: s.name.to_uppercase(), value: s.value } } fn main() { let my_struct = MyStruct { name: String::from("example"), value: 42 }; let new_struct = transform_struct(my_struct); println!("New struct: {}, {}", new_struct.name, new_struct.value); }', 'my_struct所有权转移给transform_struct函数，函数内部创建新结构体并返回，所有权转移给new_struct，原my_struct失效，符合所有权转移规则'),
	(438, 45, '编程题', '编写一个Rust函数，该函数接受一个字符串作为参数并返回一个新的字符串，该字符串是输入字符串的反转。请确保在实现中展示所有权的转移（移动）和返回值的所有权。（函数，所有权）', 'fn reverse_string(input: String) -> String { input.chars().rev().collect() } fn main() { let original = String::from("Hello, world!"); let reversed = reverse_string(original); println!("Reversed string: {}", reversed); // 以下代码编译错误：original所有权已转移 // println!("Original string: {}", original); }', 'input接收原始字符串的所有权，通过chars().rev().collect()反转并生成新字符串，返回时所有权转移给reversed，original失效，完整展示了所有权的转移过程'),
	(442, 46, '简答题', 'Rust中如何实现一个自定义的Copy类型？（Copy类型）', '1. 确保该类型的所有字段都是Copy类型；2. 为类型实现Copy trait和Clone trait，可通过#[derive(Clone, Copy)]属性宏自动生成实现', 'Copy trait是标记trait，无法手动实现方法，需依赖derive宏，且要求所有字段均为Copy类型，确保按位复制的安全性'),
	(148, 12, '选择题', '表达式3<<2|1的结果是（）
选项：A.7|B.13|C.15|D.49', 'B', '解析：先计算3<<2，11（二进制）左移2位得1100（二进制）即12，再计算12|1，1100（二进制）按位或0001（二进制）得1101（二进制），即13。'),
	(443, 46, '简答题', '为什么符合条件的用户定义类型不能自动成为Copy类型？（Copy类型）', '因为类型是否为Copy对代码使用方式影响重大：Copy类型赋值后原变量仍可用，非Copy类型赋值后原变量失效。若自动成为Copy类型，后续修改类型为非Copy时，会导致大量依赖该类型的代码编译错误，破坏兼容性', 'Rust将Copy类型的选择权交给开发者，强制显式声明，避免隐式转换带来的兼容性问题和潜在错误'),
	(444, 46, '简答题', '什么是"所有权的拷贝"（Copy）特征？哪些类型在Rust中实现了这个特征？（Copy）', 'Copy是一个trait，表示类型的按位复制，赋值时不转移所有权，原变量和新变量均可使用。实现Copy的类型包括：所有基本数据类型（整数、浮点数、布尔值、字符）、元组和数组（前提是其元素也实现Copy）', 'Copy特征适用于栈上存储、无堆内存依赖的简单类型，按位复制安全且高效，无需手动管理内存'),
	(445, 46, '简答题', '解释Copy和Clone特征的区别。给出一个支持Copy特征的类型示例。', '区别：1. Copy是标记trait，按位复制，自动发生（赋值、传参），不转移所有权；Clone需显式调用clone()方法，支持深拷贝，可自定义复制逻辑。2. Copy适用于简单栈类型，Clone适用于复杂类型（如String）。示例：i32类型支持Copy特征，let a = 5; let b = a; // a和b均可使用', 'Copy是Clone的子集，实现Copy的类型必须实现Clone，Copy是轻量级自动复制，Clone是灵活的显式复制'),
	(446, 46, '选择题', '在Rust中，以下哪种类型不能实现Copy特征？（Copy类型）A.整数类型i32 B.字符类型char C.字符串类型String D.布尔类型bool', 'C', 'String类型包含堆内存分配，实现Copy会导致多个变量共享堆内存所有权，引发安全问题，故不能实现Copy；A、B、D均为栈上简单类型，支持Copy'),
	(448, 46, '选择题', 'Copy类型在Rust中意味着什么？（Copy类型）A. 该类型的值在移动后可以被原变量继续使用。B. 该类型的值在移动后必须被丢弃。C. 该类型的值在移动时需要显式复制。D. 该类型的值在移动时会自动深复制。', 'A', 'Copy类型赋值时发生按位复制，不转移所有权，原变量仍可用，A正确；B、D描述的是Move类型和Clone类型的特性；C错误，Copy复制是自动发生的，无需显式操作'),
	(449, 46, '选择题', '下列哪些类型是Copy类型？A. String B. i32 C. Vec<i32> D. bool', 'BD', 'i32（B）和bool（D）是栈上简单类型，实现Copy；String（A）和Vec<i32>（C）是堆分配复杂类型，未实现Copy，属于Move类型'),
	(450, 46, '选择题', '关于Rust的克隆(Clone)操作，以下哪一项是正确的？(  )（克隆）A.克隆会创建一个指向原值的引用。B.克隆创建一个深拷贝的副本。C.克隆与所有权转移是同一个概念。D.克隆操作不会影响内存使用。', 'B', 'A错误，克隆创建独立副本，非引用；B正确，Clone trait通常实现深拷贝（如String::clone()复制堆内存）；C错误，克隆不转移所有权，原变量仍可用；D错误，深拷贝会增加内存使用'),
	(451, 46, '编程题', '实现一个函数merge_vecs，它接受两个Vec<String>的不可变引用，并返回一个包含两个向量所有元素的新Vec<String>。要求使用Clone trait来实现元素的复制，并测试其所有权是否发生转移。（所有权与移动、Clone trait）', 'fn merge_vecs(v1: &Vec<String>, v2: &Vec<String>) -> Vec<String> { let mut result = Vec::new(); for item in v1.iter().chain(v2.iter()) { result.push(item.clone()); } result } fn main() { let vec1 = vec!["Hello".to_string(), "Rust".to_string()]; let vec2 = vec!["is".to_string(), "fun".to_string()]; let merged_vec = merge_vecs(&vec1, &vec2); println!("{:?}", merged_vec); println!("{:?}", vec1); println!("{:?}", vec2); }', '通过item.clone()调用String的Clone trait实现深拷贝，新向量拥有独立元素所有权；原向量vec1和vec2传递不可变引用，所有权未转移，后续可正常使用，符合要求'),
	(452, 47, '简答题', 'Rc和Arc有什么区别？它们如何实现共享所有权？（Rc和Arc）', '区别：Rc适用于单线程环境，非线程安全；Arc适用于多线程环境，线程安全（通过原子操作管理引用计数）。实现共享所有权：两者均通过引用计数跟踪所有者数量，克隆时增加计数，所有者失效时减少计数，计数为0时释放数据', 'Rc和Arc的核心区别在于线程安全性，Arc的原子操作带来轻微性能开销，但支持多线程共享，两者均为不可变共享，需配合RefCell/Mutex实现可变'),
	(453, 47, '简答题', 'Rust中的引用计数Rc和Arc非常相似，他们有什么区别？（引用计数）', '区别：Arc可以安全地在线程之间直接共享，内部通过原子操作保证引用计数的线程安全；Rc使用非线程安全的引用计数操作，仅适用于单线程环境，性能略高于Arc', '两者均实现共享所有权，但Arc增加了线程安全支持，适用于多线程场景，Rc适用于单线程，追求更高性能'),
	(454, 47, '简答题', '什么是共享所有权？在Rust中如何实现共享所有权？（共享所有权）', '共享所有权允许多个所有者共享同一个值的所有权，而不会导致值被意外释放。实现方式：单线程环境使用Rc<T>，多线程环境使用Arc<T>，两者通过引用计数管理所有权，克隆时增加计数，所有者出作用域时减少计数', '共享所有权打破了默认的单一所有权规则，适用于多个变量需要长期访问同一数据的场景，通过引用计数确保内存安全释放'),
	(455, 47, '简答题', 'Rc<T>和Arc<T>的主要区别是什么？（共享所有权）A.Rc<T>是线程安全的，Arc<T>不是。B.Arc<T>是线程安全的，Rc<T>不是。C.Arc<T>用于堆内存，Rc<T>用于栈内存。D.Rc<T>只能用于基本数据类型，Arc<T>可以用于所有类型', 'B', 'A错误，Arc<T>线程安全，Rc<T>不；B正确，Arc通过原子操作实现线程安全；C错误，两者均用于堆内存数据的共享；D错误，两者均可用于任意类型（需满足相应trait）'),
	(456, 47, '选择题', '在Rust中，使用Rc<T>的主要原因是：（多所有权）A. 提高性能 B. 实现多所有权 C. 允许可变借用 D. 简化内存管理', 'B', 'Rc<T>的核心作用是实现单线程环境下的多所有权，多个变量可共享同一数据的所有权；A是附带效果，C需配合RefCell，D是所有权系统的整体作用'),
	(457, 47, '编程题', '编写简单的Rust程序，展示如何使用Rc<T>来管理内存，并演示引用计数的作用。(Rc<T>，共享所有权）', 'use std::rc::Rc; #[derive(Debug)] struct Book { title: Rc<String>, } fn main() { let title = Rc::new(String::from("Rust Programming")); let book1 = Book { title: title.clone() }; let book2 = Book { title: title.clone() }; println!("Book 1: {:?}", book1); println!("Book 2: {:?}", book2); println!("Reference count: {}", Rc::strong_count(&title)); }', 'title.clone()增加引用计数，book1、book2和title均为所有者，引用计数为3；所有者依次出作用域时计数递减，最终为0时释放String内存，演示了引用计数的管理机制'),
	(458, 47, '编程题', '使用Rc<T>创建共享所有权，设计一个示例程序展示如何在多个变量中共享一个数据对象，并测试修改共享对象的出现的问题。（共享所有权）', 'use std::rc::Rc; fn main() { let data = Rc::new(666); let s1 = Rc::clone(&data); let s2 = Rc::clone(&data); // 以下代码编译错误：Rc<T>是不可变共享 // let mut_ref = Rc::get_mut(&mut data); println!("第一个分享的数据: {}", s1); println!("第二个分享的数据: {}", s2); }', 's1和s2通过Rc::clone共享data的所有权，引用计数为3；Rc<T>默认不可变，尝试获取可变引用会编译错误，若需修改，需配合RefCell<T>：let data = Rc::new(RefCell::new(666));'),
	(459, 47, '编程题', '编写程序，使用Rc<T>来共享一个字符串，展示Rc<T>的作用及其使用方式。（Rc指针）', 'use std::rc::Rc; fn main() { let string_data = Rc::new(String::from("Hello, Rc!")); let shared1 = Rc::clone(&string_data); let shared2 = Rc::clone(&string_data); println!("Reference count: {}", Rc::strong_count(&string_data)); println!("shared1 points to: {}", shared1); println!("shared2 points to: {}", shared2); println!("Original string_data points to: {}", string_data); }', 'shared1和shared2通过克隆Rc指针共享字符串所有权，未复制字符串数据，节省内存；引用计数为3，展示了Rc<T>高效共享数据的特性'),
	(460, 47, '编程题', '为"书"定义一个包含"作者"、"书名"的结构体，允许多本书共享一个作者名，请在主函数中创建多个"书"的实例并打印它们的作者及书名，请保证至少有两本书的作者相同。（共享所有权）', 'use std::rc::Rc; struct Book { title: String, author: Rc<String>, } impl Book { fn new(title: &str, author: Rc<String>) -> Self { Book { title: title.to_string(), author, } } fn display(&self) { println!("Title: \''{}\'', Author: {}", self.title, self.author); } } fn main() { let shared_author = Rc::new(String::from("余华")); let shared_author2 = Rc::new(String::from("鲁迅")); let book1 = Book::new("许三观卖血记", Rc::clone(&shared_author)); let book2 = Book::new("活着", Rc::clone(&shared_author)); let book3 = Book::new("朝花夕拾", Rc::clone(&shared_author2)); let book4 = Book::new("呐喊", Rc::clone(&shared_author2)); book1.display(); book2.display(); book3.display(); book4.display(); }', '通过Rc<String>共享作者名，book1和book2共享"余华"，book3和book4共享"鲁迅"，避免重复创建字符串，节省内存，体现了共享所有权的优势'),
	(461, 47, '编程题', '使用Rc<T>创建一个具有共享所有权的简单示例。', 'use std::rc::Rc; struct Data { value: i32, } fn main() { let shared_data = Rc::new(Data { value: 42 }); let shared1 = Rc::clone(&shared_data); let shared2 = Rc::clone(&shared_data); println!("引用计数: {}", Rc::strong_count(&shared_data)); println!("值: {}", shared1.value); println!("值: {}", shared2.value); }', 'shared1和shared2共享shared_data的所有权，引用计数为3；所有所有者出作用域后，Data对象才会被释放，展示了Rc<T>的共享所有权机制'),
	(462, 48, '简答题', '解释Rust中的所有权和借用的概念。（所有权和借用）', '所有权：每个值有唯一所有者，所有者负责释放内存；借用：通过引用（&T/&mut T）访问数据，不转移所有权。借用规则：1. 同一时刻要么多个不可变引用，要么一个可变引用；2. 引用必须有效', '所有权是内存管理的基础，借用是灵活访问数据的方式，规则确保借用不会导致内存安全问题'),
	(463, 48, '选择题', '关于引用，下列哪个描述是错误的？A. 同一时刻只能存在一个可变引用或多个不可变引用。B. 引用必须始终有效。C. 可变引用和不可变引用可以同时存在。D. 引用本身不拥有数据。', 'C', '根据借用规则，可变引用和不可变引用不能同时存在，C描述错误；A、B、D均符合引用的核心特性'),
	(464, 48, '编程题', '编写函数实现给字符串string追加固定后缀",Rust"，并使用string打印拼接后的结果。（可变引用）', 'fn modify_string(string: &mut String) { string.push_str(", Rust"); } fn main() { let mut string = String::from("Hello"); modify_string(&mut string); println!("After function: {}", string); }', '函数接收字符串的可变引用&mut String，通过push_str修改原始字符串，不转移所有权，main函数后续可正常使用string，符合可变引用规则'),
	(465, 48, '编程题', '编写一个使用可变引用的函数来修改一个数组的元素。', 'fn update_array(arr: &mut [i32]) { arr[0] = 99; } fn main() { let mut my_array = [1, 2, 3]; update_array(&mut my_array); println!("{:?}", my_array); }', '函数接收数组的可变切片引用&mut [i32]，修改第一个元素的值，不转移数组所有权，main函数后续可访问修改后的数组，符合可变引用规则'),
	(466, 48, '编程题', '编写一个函数，接受一个整数向量并返回其平方值的新向量。确保原始向量在函数调用后仍然可用。（借用）', 'fn square_vec(v: &Vec<i32>) -> Vec<i32> { let mut squared = Vec::new(); for &num in v.iter() { squared.push(num * num); } squared } fn main() { let numbers = vec![1, 2, 3, 4, 5]; let squared_numbers = square_vec(&numbers); println!("Original: {:?}", numbers); println!("Squared: {:?}", squared_numbers); }', '函数接收向量的不可变引用&Vec<i32>，不转移所有权，原始向量numbers调用后仍可用，新向量存储平方值并返回，符合借用规则'),
	(467, 48, '编程题', '编写函数process_data，该函数接收一个包含整数的可变切片（mutable slice），然后创建一个新的拥有权的向量，将原始切片中的每个整数乘以2，并将结果存储在新的向量中。接着，将新的向量返回给调用者，并确保原始的可变切片在函数执行过程中未被修改。（所有权、切片）', 'fn process_data(data: &mut [i32]) -> Vec<i32> { let processed = data.iter().map(|&num| num * 2).collect(); processed } fn main() { let mut data = [1, 2, 3, 4, 5]; let processed_data = process_data(&mut data); println!("Original data: {:?}", data); println!("Processed data: {:?}", processed_data); }', '函数接收可变切片但仅进行只读操作（iter()），未修改原始数据，创建新向量存储处理结果并返回所有权，原始切片数据未变，符合借用和所有权规则'),
	(468, 49, '简答题', '解释"深拷贝"和"浅拷贝"的区别。（深浅拷贝）', '深拷贝：复制数据的元数据和底层数据，生成完全独立的副本，新变量和原变量各自拥有独立内存，资源开销大；浅拷贝：仅复制元数据（如指针），不复制底层数据，新变量和原变量共享同一数据，资源开销小，可能导致所有权冲突', '深浅拷贝的核心区别在于是否复制底层数据，深拷贝安全但低效，浅拷贝高效但需处理共享冲突'),
	(469, 50, '简答题', '指出这段代码的问题，并简述如何修改代码中的问题。（循环引用）enum List{ Cons(i32, RefCell<Rc<List>>), Nil } fn main() { let a=Rc::new(Cons(5,RefCell::new(Rc::new(List::Nil)))); let b=Rc::new(Cons(10,RefCell::new(Rc::clone(&a)))); if let Cons(_,list)= &*a { *list.borrow_mut()=Rc::clone(&b); } }', '问题：a和b互相通过Rc引用，形成循环引用，导致引用计数无法归零，内存泄漏。修改方案：将其中一方的Rc<List>改为Weak<List>（弱引用），例如将b的Cons改为Cons(10, RefCell::new(Rc::downgrade(&a)))，Weak引用不增加引用计数，打破循环，数据可正常释放', 'Weak<T>是Rc<T>的弱引用，不影响引用计数，适用于解决循环引用问题，访问时需通过upgrade()方法转换为Option<Rc<T>>，判断数据是否有效'),
	(470, 51, '简答题', '为什么Rust的所有权模型在多线程编程中尤为重要？结合数据竞争问题简要说明。（所有权模型在多线程中的重要性）', '数据竞争是指多个线程同时访问同一内存，至少一个线程修改且无同步机制。Rust的所有权模型通过：1. 独占所有权：确保同一时间仅一个线程拥有数据修改权；2. 安全共享引用：不可变引用允许多线程只读访问，可变引用独占访问，从编译时杜绝数据竞争，无需手动加锁（部分场景除外）', '所有权模型将多线程安全融入语言核心，通过编译时检查强制规范线程间数据访问，避免传统多线程编程的安全问题'),
	(471, 52, '编程题', '编写一个对Vec<String>进行冒泡排序的程序，按照字符串长度升序排序。（所有权）', 'fn sort_strings(mut strings: Vec<String>) { for i in 1..strings.len() { for j in 1..strings.len()-i { if strings[j].len() < strings[j-1].len() { strings.swap(j-1, j); } } } println!("Sorted: {:?}", strings); } fn main() { let mut vec = vec!["apple".to_string(), "banana".to_string(), "cherry".to_string()]; sort_strings(vec); }', '函数接收Vec<String>的所有权，内部通过swap交换元素所有权，排序后打印，原向量所有权转移，调用后不可再使用，符合函数参数与返回值的所有权处理规则'),
	(472, 52, '编程题', '编写一个函数，接受一个Vec<i32>和一个整数n，将Vec中的元素循环右移n位。例如，对于Vec![1, 2, 3, 4, 5]和n = 2，结果应该是Vec![4, 5, 1, 2, 3]（Vec操作）', 'fn rotate_right(vec: &[i32], n: usize) -> Vec<i32> { let mut result = vec.to_vec(); let len = vec.len(); if len == 0 { return result; } let n = n % len; for i in 0..len { let new_index = (i + len - n) % len; result[new_index] = vec[i]; } result } fn main() { let vec = vec![1, 2, 3, 4, 5]; let rotated = rotate_right(&vec, 2); println!("Rotated: {:?}", rotated); }', '函数接收Vec的不可变引用，不转移所有权，创建新向量存储右移结果并返回所有权，原向量仍可用，符合函数参数与返回值的所有权处理规则'),
	(473, 52, '编程题', '编写程序，实现将字符串中大写字符转换成小写字符并返回输出。（所有权）', 'fn to_lowercase(s: String) -> String { s.to_lowercase() } fn main() { let original = String::from("HELLO, Rust!"); let lower = to_lowercase(original); println!("Lowercase: {}", lower); }', '函数接收字符串所有权，通过to_lowercase()转换后返回新字符串所有权，原字符串original失效，符合函数参数与返回值的所有权转移规则'),
	(474, 53, '简答题', '简述在Rust中的引用。（可变与不可变引用规则）', '引用分为不可变引用和可变引用：不可变引用（&T）允许只读访问，可以同时存在多个不可变引用；可变引用（&mut T）允许修改数据，但同一时间只能存在一个可变引用；引用的生命周期必须有效，不能超过所指向数据的生命周期；不可变引用和可变引用不能同时存在', '引用的核心规则是Rust内存安全的关键，通过限制引用的可变性和并发访问，避免数据竞争和悬垂指针'),
	(475, 53, '简答题', '简述Rust中引用分为哪两类，并说明其区别。（引用）', '分为不可变引用和可变引用。区别：不可变引用允许读取但不能修改目标值，可变引用允许读取和修改；不可变引用允许多个同时存在，可变引用同一时间只能有一个；不可变引用与可变引用不能同时存在；不可变引用适用于只读场景，可变引用适用于修改场景', '两类引用的区别本质是访问权限和并发安全性的划分，确保数据操作的一致性'),
	(476, 53, '简答题', '为什么Rust要求在同一时间内只能有一个可变引用或多个不可变引用？请说明其背后的安全性原则。（可变引用和不可变引用）', '安全性原则：避免数据竞争。一个可变引用确保独占修改，防止并发修改冲突；多个不可变引用确保只读访问时的数据一致性，避免读取过程中数据被修改；Rust在编译阶段强制执行该规则，从根本上保证内存安全', '数据竞争是多线程和并发编程的常见问题，引用规则通过编译时检查提前规避，无需运行时开销'),
	(477, 53, '简答题', '为什么Rust允许同时存在多个不可变引用，但不允许同时存在可变引用和不可变引用？（可变引用、不可变引用）', '多个不可变引用仅进行只读访问，不会导致数据不一致，因此安全；可变引用允许修改数据，若与不可变引用同时存在，可能导致不可变引用读取到修改中的无效数据，引发数据竞争，因此Rust禁止该情况', '核心是平衡数据共享和修改的安全性，只读操作可共享，读写操作需独占'),
	(478, 53, '简答题', '什么是可变引用和不可变引用？在同一作用域中能否同时存在可变引用和不可变引用？（可变引用和不可变引用）', '不可变引用（&T）：允许只读访问数据，语法用&符号；可变引用（&mut T）：允许读写数据，语法用&mut符号；同一作用域中不能同时存在可变引用和不可变引用', '引用的可变性划分和共存限制，是Rust避免数据竞争的核心机制'),
	(479, 53, '简答题', '简述Rust中“不可变引用”的特点。（不可变引用）', '不可变引用允许同一时间创建多个对同一数据的引用；仅支持只读访问，不能修改数据；可安全共享数据，适用于多线程只读场景；生命周期必须包含被引用数据的生命周期', '不可变引用的核心特点是“共享只读”，平衡数据共享和安全性'),
	(480, 53, '选择题', '在以下代码中，是否会触发编译错误？如果会，请选择原因。（不可变和可变引用的存在条件）fn main() { let mut x=42; let r1=&x; let r2=&mut x; println!("{},{}",r1,r2); } A.同时存在不可变和可变引用 B.x被多次借用导致冲突 C.不会触发编译错误 D.可变引用超出生命周期', 'A', '代码中r1是不可变引用，r2是可变引用，同一时间共存违反引用规则，编译器触发错误，对应选项A'),
	(481, 53, '选择题', '下列说法中正确的是（）（引用、生命周期）A.一个变量能同时拥有可变和不可变引用 B.在特定作用域内只能有一个可变引用 C.在特定作用域内只能有一个不可变引用 D.在一个变量的可变引用的生命周期完结后，依然不能创建另一个可变引用', 'B', 'A错误，可变和不可变引用不能同时存在；B正确，特定作用域内可变引用独占；C错误，不可变引用可多个共存；D错误，可变引用生命周期结束后可创建新的可变引用'),
	(487, 54, '简答题', '为什么Rust的引用可以避免悬空指针问题？（Rust引用避免悬空指针问题）', 'Rust通过所有权和生命周期规则避免悬空指针：引用的生命周期绑定于数据所有者，所有者出作用域数据自动清理，引用随之失效；编译器通过借用检查器验证引用生命周期，禁止在数据释放后使用引用', '悬空指针是指向已释放内存的指针，Rust通过编译时检查从源头杜绝该问题，无需运行时GC'),
	(488, 54, '简答题', '简述Rust如何实现引用的“非空”特性？（引用）', 'Rust不支持空引用，可能为空的场景需用Option<&T>表示（Some为有效引用，None为无引用）；编译器禁止创建未初始化或空的引用；生命周期系统确保引用始终指向有效数据，避免悬空引用', '非空特性是Rust内存安全的基础，Option枚举提供了安全的“空引用”替代方案'),
	(489, 54, '简答题', '什么是悬垂指针，Rust如何防止悬垂指针的产生？（悬垂指针和引用安全性）', '悬垂指针是指向已释放或无效内存的指针；Rust通过借用检查器在编译时防止悬垂指针：引用的生命周期不能超过被引用数据的生命周期，数据释放后引用自动失效，编译器禁止后续使用', 'Rust将悬垂指针问题提前到编译阶段解决，避免运行时崩溃'),
	(490, 54, '简答题', '在Rust中，什么是引用？与C++的引用有何异同？（引用）', 'Rust中的引用是对数据的借用，允许访问数据而不获取所有权；相同点：均通过间接访问数据，不占用额外内存；不同点：Rust引用有严格的生命周期和借用规则，编译时检查安全性，避免悬垂引用；C++引用无编译时生命周期检查，可能导致未定义行为', 'Rust引用在C++引用的基础上增加了安全约束，确保内存安全'),
	(491, 54, '简答题', '引用在Rust中是如何保证安全的？（引用安全）', '引用遵循借用规则：同一时间要么多个不可变引用，要么一个可变引用；引用的生命周期必须包含被引用数据的生命周期；禁止空引用（用Option<&T>替代）；编译器通过借用检查器强制执行这些规则，确保引用安全', '引用的安全性源于编译时的规则检查，无需运行时开销，兼顾安全与性能'),
	(492, 54, '简答题', 'Rust中的引用永远都不会为空，为什么？(引用、枚举类型)', '1. Rust编译器禁止创建未初始化或空的引用，编译阶段会报错；2. 可能为空的场景需使用Option<&T>枚举（Some表示有效引用，None表示无引用），而非裸引用；3. 生命周期系统确保引用始终指向有效数据，避免悬空引用导致的“隐性空”', '非空特性是Rust引用的核心安全保障，Option枚举提供了安全的空值处理方案'),
	(493, 54, '简答题', '有一段Rust代码：let a=10; let b=10; let c=&a; let d=&b; 如何判断c和d的值是否相同，如何判断c和d的指针指向是否相同（引用与解引用）', '判断值是否相同：*c == *d （显式解引用）或 c == d （编译器自动解引用）；判断指针指向是否相同：std::ptr::eq(c, d)；本题中c和d的值相同，但指向不同内存地址，std::ptr::eq(c, d)返回false', 'Rust中引用的==运算符会自动解引用比较值，需用std::ptr::eq显式比较指针地址'),
	(494, 54, '简答题', '对比这一段C++代码与Rust代码。需要注意这段Rust代码无法通过编译，指出其无法通过编译的原因，并简述其与C++代码的区别。（引用存活检查）(C++) std::vector<int>& get_vector(){ std::vector<int> v1; v1.push_back(1); return v1; } (Rust) fn get_vector()-> &Vec<i32>{ let mut v=Vec::new(); v.push(1); &v }', 'Rust无法编译的原因：函数返回局部变量v的引用，v在函数结束后出作用域被释放，引用变为悬垂引用，编译器通过生命周期检查禁止该不安全操作；区别：C++代码能编译但运行时存在未定义行为（局部变量已释放，引用无效）；Rust在编译时阻断该不安全操作，确保内存安全', '两者体现了不同的内存安全理念：C++依赖开发者规避风险，Rust通过编译器强制安全'),
	(216, 16, '阅读题', '以下代码的输出是什么？为什么？
fn main() {
    let data = vec![1, 2, 3];
    let closure = move || {
        println!("Data: {:?}", data);
    };
    closure();
    println!("Original data: {:?}", data); 
}', '编译错误', '解析：move使closure获取了data的所有权，后续不能再使用data。'),
	(495, 54, '选择题', '在Rust中，以下哪种情况会导致引用失效？（引用失效）A.引用指向的值被移动。B.引用指向的值被复制。C.引用指向的值被修改。D.引用指向的值被打印。', 'A', 'A正确，值被移动后原变量失效，引用随之失效；B错误，复制不影响引用有效性；C错误，可变引用修改值不会导致自身失效；D错误，打印仅读取值，不影响引用'),
	(496, 54, '选择题', '在Rust中，以下关于引用的说法正确的是？（引用）A.引用可以为空 B.引用可以指向任意类型的变量 C.引用的生命周期必须包含被引用的变量的生命周期 D.引用可以在函数之间传递', 'C', 'A错误，Rust引用不可为空；B错误，引用只能指向实现相应trait的类型；C正确，这是引用安全的核心规则；D错误，引用可在函数间传递，但需满足生命周期约束'),
	(497, 54, '编程题', '编写程序，返回字符串中第一个单词的引用。（引用）', 'fn first_word(s: &str) -> &str { let bytes = s.as_bytes(); for (i, &item) in bytes.iter().enumerate() { if item == b'' '' { return &s[..i]; } } &s[..] } fn main() { let sentence = String::from("Hello world, Rust is awesome!"); let word = first_word(&sentence); println!("The first word is: {}", word); }', '函数接收字符串切片引用，遍历字节找到第一个空格，返回切片引用；引用的生命周期与输入字符串绑定，确保返回引用有效，避免悬垂'),
	(498, 54, '编程题', '编写一个返回引用的函数并确保其生命周期正确。（函数，生命周期）', 'fn first_word(s: &str) -> &str { let bytes = s.as_bytes(); for (i, &item) in bytes.iter().enumerate() { if item == b'' '' { return &s[..i]; } } &s[..] } fn main() { let my_string = String::from("Hello, world!"); let word = first_word(&my_string); println!("The first word is: {}", word); }', '函数返回的引用生命周期与输入参数s绑定，编译器自动推断生命周期，确保返回引用在my_string有效期间可用，无悬垂风险'),
	(499, 54, '编程题', '编写一个函数find_first，它接受一个Vec<i32>的可变引用和一个目标值target，如果找到目标值，则将其替换为0，并返回目标值的索引；如果未找到，则返回None。（可变引用）', 'fn find_first(vec: &mut Vec<i32>, target: i32) -> Option<usize> { for (index, &item) in vec.iter().enumerate() { if item == target { vec[index] = 0; return Some(index); } } None } fn main() { let mut numbers = vec![1, 3, 5, 7, 9]; if let Some(index) = find_first(&mut numbers, 5) { println!("Found target at index: {}", index); } else { println!("Target not found"); } }', '函数接收Vec的可变引用，找到目标值后修改为0并返回索引；可变引用确保独占修改权，不转移所有权，函数执行后原向量仍可用'),
	(500, 55, '简答题', '简述引用的生命周期是什么？（生命周期）', '引用的生命周期是指引用在程序中有效的时间范围，确保引用使用时指向有效数据，避免悬垂指针和数据竞争；Rust编译器通过所有权和借用规则检查生命周期，保证内存安全', '生命周期是Rust管理引用有效性的核心机制，无需开发者手动跟踪，由编译器自动推断或显式标注'),
	(501, 55, '简答题', '简述在Rust中何时需要显式地使用生命周期注解？（生命周期）', '需要显式标注生命周期的场景：1. 函数/方法有多个引用参数；2. 函数返回引用；3. 结构体包含引用；此时编译器无法自动推断生命周期关联，需显式标注', '显式生命周期注解的目的是告诉编译器引用之间的生命周期关系，确保引用有效'),
	(502, 55, '简答题', '什么是Rust中的生命周期？它有什么作用？（生命周期）', '生命周期是跟踪引用有效性的机制，指引用在程序中存在的有效时间段；作用：防止悬垂引用和数据竞争，确保引用始终指向有效数据；通过编译时检查，无需运行时开销', '生命周期是Rust内存安全的关键组成部分，与所有权、借用规则共同构成内存管理体系'),
	(503, 55, '简答题', '在Rust中，引用的生命周期是什么？为什么生命周期对引用是重要的？（生命周期）', '引用的生命周期是引用有效的时间范围，即从创建到失效的时间段；重要性：确保引用不会指向已释放的内存（悬垂引用），避免数据竞争和内存安全问题；编译器通过生命周期检查强制执行引用有效性', '生命周期直接关系到引用的安全性，是Rust区别于其他语言的核心特性之一'),
	(504, 55, '简答题', '解释什么是“生命周期”，说明其在Rust中重要性。（生命周期）', '生命周期是Rust中用于跟踪引用有效性的机制，标识引用所指向数据的存活时间段；重要性：1. 防止悬垂引用，确保引用使用时数据未释放；2. 避免数据竞争，通过生命周期约束引用的并发访问；3. 编译时检查，无运行时性能损耗；4. 确保所有权和借用规则的一致性', '生命周期是Rust实现“零成本抽象”和“内存安全”的核心机制，无需GC即可保证内存安全'),
	(505, 55, '简答题', '在Rust中，如何安全地返回一个引用，并解释其生命周期参数的作用。（引用）', '安全返回引用的方式：1. 声明生命周期参数（如''a）；2. 将返回引用的生命周期与输入参数的生命周期关联；3. 遵循借用规则。生命周期参数的作用：1. 防止悬垂引用，确保返回引用的有效性；2. 告诉编译器引用之间的生命周期关系；3. 编译时检查引用有效性，避免运行时错误', '生命周期参数不改变引用的实际生命周期，仅为编译器提供推断依据，确保内存安全'),
	(506, 55, '选择题', '在Rust中，引用的生命周期是：（引用）A. 编译时决定的 B. 运行时决定的 C. 永远有效的 D. 由引用的内容决定的', 'A', 'Rust的生命周期是编译时推断或标注的，编译器在编译阶段检查引用的有效性，无需运行时计算，确保零成本抽象'),
	(507, 55, '编程题', '编写函数，比较两个字符串string1、string2的长度，返回较长的字符串。要求：使用生命周期显式声明。（生命周期，所有权）', 'fn longest<''a>(s1: &''a str, s2: &''a str) -> &''a str { if s1.len() > s2.len() { s1 } else { s2 } } fn main() { let s1 = String::from("Rust"); let s2 = String::from("Programming"); let result = longest(&s1, &s2); println!("The longest string is: {}", result); }', '生命周期''a关联输入参数和返回值的生命周期，表明返回引用的有效期与输入字符串一致；显式标注确保编译器正确推断，避免悬垂引用'),
	(508, 55, '编程题', '定义一个带生命周期参数的结构体，存储字符串引用，实现打印前缀方法并进行测试。（生命周期）', 'struct StringHolder<''a> { value: &''a str, } impl<''a> StringHolder<''a> { fn print_prefix(&self, length: usize) { println!("{}", &self.value[..length]); } } fn main() { let text = String::from("Hello, Rust!"); let holder = StringHolder { value: &text }; holder.print_prefix(5); }', '生命周期''a绑定结构体与字符串引用，确保结构体存在期间字符串有效；print_prefix方法通过切片安全获取前缀，符合生命周期规则'),
	(509, 55, '编程题', '编写一个函数，接收一个引用的引用，标注生命周期，并打印其值。（生命周期、引用）', 'fn print_ref<''a, ''b>(r: &''a &''b i32) { println!("Value: {}", r); } fn main() { let x = 5; let r = &x; let rr = &r; print_ref(rr); }', '生命周期''a表示外层引用的生命周期，''b表示内层引用的生命周期；标注后编译器明确引用之间的关系，确保打印时引用指向有效数据'),
	(12, 2, '阅读题', '阅读以下程序，回答问题。\nfn main(){\n    let arr = [5, 6, 7, 8];\n    let slice = &arr[1..3];\n    println!("{}", slice[2]);\n}\n问题：运行该程序会发生什么；为什么。', '运行该程序会编译错误。因为切片原则为左闭右开，即在slice中只有6和7，没有8，所以在它只有两个元素，数组下标为2时访问越界。', '无'),
	(510, 55, '编程题', '编写一个结构体和相关的实现，结构体包含一个字符串引用。在实现中编写一个方法，返回结构体中字符串的长度。（结构体、引用）', 'struct MyStruct<''a> { content: &''a str, } impl<''a> MyStruct<''a> { fn new(content: &''a str) -> Self { MyStruct { content } } fn content_length(&self) -> usize { self.content.len() } } fn main() { let s = String::from("Hello, Rust!"); let my_struct = MyStruct::new(&s); println!("Content length: {}", my_struct.content_length()); }', '结构体通过生命周期''a绑定字符串引用，确保方法调用时字符串有效；content_length方法通过不可变引用访问字符串，返回长度，符合生命周期和借用规则'),
	(511, 55, '编程题', '编写函数longest，接收两个字符串引用并返回较长的字符串引用，使用生命周期显式声明。（生命周期）', 'fn longest<''a>(x: &''a str, y: &''a str) -> &''a str { if x.len() > y.len() { x } else { y } } fn main() { let s1 = String::from("Rust"); let s2 = String::from("Programming"); let result = longest(&s1, &s2); println!("The longest string is: {}", result); }', '生命周期''a显式关联输入和输出引用的生命周期，告诉编译器返回引用的有效期不超过输入字符串，确保安全返回，无悬垂风险'),
	(512, 56, '简答题', '说说Rust中Rc<T>和Arc<T>异同点。（所有权指针）', '相同点：均为引用计数智能指针，实现共享所有权；克隆时增加引用计数，计数为0时释放数据；单线程下均支持不可变共享。不同点：Rc<T>非线程安全，适用于单线程；Arc<T>线程安全（通过原子操作管理计数），适用于多线程；Arc<T>性能略低于Rc<T>', '两者核心区别是线程安全性，根据是否跨线程共享选择使用，均需配合RefCell<T>/Mutex<T>实现可变共享'),
	(513, 56, '简答题', '在Rust中，以下哪种指针能够用于多线程环境（引用的区别）A：Box<T> B：Rc<T> C：RefCell<T> D：Arc<T>', 'D', 'Arc<T>通过原子操作保证引用计数的线程安全，可跨线程共享；Box<T>仅用于堆分配，无共享所有权；Rc<T>和RefCell<T>非线程安全，不能用于多线程'),
	(514, 56, '编程题', '编写程序，根据给出的结构体和实现方法，使用Rc<T>来共享一个值，并在多个地方引用它，同时输出引用计数。(RC引用计数指针共享所有权) use std::rc::Rc; struct SharedValue { value: i32, } impl SharedValue { fn new(value: i32) -> Self { SharedValue { value } } fn get_value(&self) -> i32 { self.value } }', 'fn main() { let shared_value = Rc::new(SharedValue::new(10)); let shared_value1 = Rc::clone(&shared_value); let shared_value2 = Rc::clone(&shared_value); println!("Value: {:?}", shared_value.get_value()); println!("Value1: {:?}", shared_value1.get_value()); println!("Value2: {:?}", shared_value2.get_value()); println!("Reference Count: {}", Rc::strong_count(&shared_value)); }', '通过Rc::clone克隆指针，共享SharedValue的所有权，引用计数为3；克隆仅复制指针，不复制数据，节省内存；Rc::strong_count获取引用计数，展示共享机制'),
	(515, 56, '编程题', '编写一个程序，实现一个使用Rc<T>指针的简单示例。（指针实现）', 'use std::rc::Rc; fn main() { let shared_value = Rc::new(5); let a = Rc::clone(&shared_value); let b = Rc::clone(&shared_value); println!("Value: {}", a); println!("Reference Count: {}", Rc::strong_count(&shared_value)); }', 'Rc<T>创建共享指针，a和b克隆后共享同一个值，引用计数为3；所有指针失效后，值自动释放，展示引用计数的内存管理机制'),
	(516, 57, '简答题', '请解释copy和clone的区别（copy、clone）', 'Copy：标记trait，适用于简单栈类型（如i32、bool、char）；按位复制，自动发生（赋值、传参），不转移所有权，原变量仍可用；需通过#[derive(Copy)]自动实现，要求所有字段均为Copy类型。Clone：支持显式深拷贝，适用于复杂类型（如String、Vec<T>）；需手动调用clone()方法，复制后原变量与新变量各自拥有独立数据；资源开销高于Copy，可通过#[derive(Clone)]自动生成或手动实现', 'Copy是轻量级自动复制，Clone是灵活的显式复制，两者根据类型特性和使用场景选择'),
	(517, 58, '简答题', '引用与所有权有什么关系？（引用、所有权）', '引用是对数据的“借用”，不转移所有权，所有权仍归原变量；引用的生命周期必须在原变量生命周期之内；引用的存在不影响所有权转移，但转移后引用会失效；通过引用可灵活共享数据，避免所有权频繁转移的复杂性', '引用是所有权的补充机制，既保证数据共享的灵活性，又通过规则确保内存安全'),
	(518, 58, '简答题', '简述Rust中引用的作用。（引用）', '引用允许在不获取所有权的情况下使用变量的值，灵活共享数据；避免不必要的所有权转移，简化代码逻辑；通过借用规则保证内存安全，防止数据竞争和悬垂指针', '引用的核心作用是“安全共享”，在不改变所有权的前提下访问数据，兼顾灵活性和安全性'),
	(519, 58, '选择题', '在Rust中，借用的主要好处是：（借用）A. 可以在多个线程中共享数据 B. 可以避免数据复制 C. 可以提高代码的可读性 D. 可以减少内存使用', 'B', '借用通过引用访问数据，不复制数据本身，避免不必要的性能开销；A需配合线程安全类型，C、D是附带效果，非主要好处'),
	(520, 58, '编程题', '实现一个函数，返回整型数组中的最大值，要求不能转移数组的所有权。（传递给函数的数组不可变引用）', 'fn find_max(arr: &[i32]) -> i32 { let mut max = arr[0]; for &num in arr.iter() { if num > max { max = num; } } max } fn main() { let nums = [1, 3, 7, 2, 9]; let max = find_max(&nums); println!("Max value:{}", max); }', '函数接收数组的不可变引用&[i32]，不转移所有权，仅借用数据；遍历数组找到最大值并返回，main函数后续可正常使用nums，符合要求'),
	(521, 58, '编程题', '编写函数，获取向量中对应索引的元素。要求向量的所有权不发生转移。（所有权转移）', 'fn get_element<T>(vec: &Vec<T>, index: usize) -> Option<&T> { if index < vec.len() { Some(&vec[index]) } else { None } } fn main() { let vec = vec![1, 2, 3, 4, 5]; match get_element(&vec, 2) { Some(element) => println!("Element: {}", element), None => println!("Index out of range"), } }', '函数接收Vec的不可变引用，返回元素的不可变引用，不转移所有权；向量在调用后仍可正常使用，符合“不转移所有权”的要求'),
	(13, 2, '编程题', '编写一个Rust函数，定义一个结构体Book，包含title（String）和price（f32）两个字段。实例化一个Book，并输出其字段内容。', 'struct Book {\n    title: String,\n    price: f32,\n}\nfn main() {\n    let book = Book {\n        title: String::from("Rust Book"),\n        price: 39.9, \n    };\n    println!("{} {}", book.title, book.price);\n}', '无'),
	(522, 58, '编程题', '编写一个函数，接收两个Vec<i32>的不可变引用，返回它们的交集。(Vec所有权移动、集合操作)', 'fn intersection(vec1: &[i32], vec2: &[i32]) -> Vec<i32> { vec1.iter().filter(|&&x| vec2.contains(&x)).cloned().collect() } fn main() { let vec1 = vec![1, 2, 3, 4, 5]; let vec2 = vec![4, 5, 6, 7, 8]; let intersect = intersection(&vec1, &vec2); println!("Intersection: {:?}", intersect); }', '函数接收两个Vec的不可变引用，不转移所有权；通过filter筛选出共同元素，cloned()复制元素到新Vec，返回交集，原向量仍可用'),
	(523, 58, '编程题', '对于数学中的矩形创建一个结构体rectangle，编写函数计算一个矩形的面积。函数被调用后，原结构体字段应当仍可被访问。（不可变引用）', 'struct Rectangle { width: u32, height: u32, } impl Rectangle { fn area(&self) -> u32 { self.width * self.height } } fn main() { let rect = Rectangle { width: 30, height: 50 }; println!("Area: {}", rect.area()); println!("Width: {}", rect.width); }', 'area方法接收&self（不可变引用），不转移结构体所有权，仅借用数据计算面积；函数调用后rect仍可访问字段，符合要求'),
	(524, 58, '编程题', '编写函数实现给字符串string追加固定后缀",Rust"，并使用string打印拼接后的结果。（可变引用）', 'fn append_suffix(s: &mut String) { s.push_str(", Rust"); } fn main() { let mut string = String::from("Hello"); append_suffix(&mut string); println!("Result: {}", string); }', '函数接收字符串的可变引用，通过push_str追加后缀，不转移所有权；main函数后续可正常使用string，打印拼接结果，符合引用与所有权的关系规则'),
	(525, 59, '选择题', '在Rust中，以下哪种指针能够用于多线程环境（引用的区别）A：Box<T> B：Rc<T> C：RefCell<T> D：Arc<T>', 'D', 'Arc<T>通过原子操作（CAS）保证引用计数的线程安全，支持多线程共享；Box<T>无共享所有权，Rc<T>和RefCell<T>非线程安全，不能跨线程使用'),
	(526, 60, '编程题', '编写函数，比较两个字符串string1、string2的长度，返回较长的字符串。要求：使用生命周期显式声明。（生命周期，所有权）', 'fn longest<''a>(s1: &''a str, s2: &''a str) -> &''a str { if s1.len() > s2.len() { s1 } else { s2 } } fn main() { let s1 = String::from("Hello"); let s2 = String::from("Worldwide"); let result = longest(&s1, &s2); println!("Longer string: {}", result); }', '函数接收字符串切片引用，不转移所有权；生命周期''a关联输入和输出引用，确保返回引用有效；函数返回较长字符串的引用，main函数后续可访问原字符串，符合要求'),
	(527, 60, '编程题', '编写函数，接收两个仅含有小写英文字母的&str作为参数，返回字典序较小的&str（引用传参）', 'fn least_str<''a>(a: &''a str, b: &''a str) -> &''a str { let a_byte = a.as_bytes(); let b_byte = b.as_bytes(); for i in 0..a_byte.len().min(b_byte.len()) { if a_byte[i] < b_byte[i] { return a; } else if a_byte[i] > b_byte[i] { return b; } } if a.len() < b.len() { a } else { b } } fn main() { println!("{}", least_str("apple", "banana")); }', '函数接收两个&str引用，不转移所有权；逐字节比较字典序，返回较小的引用；生命周期''a确保返回引用与输入引用生命周期一致，安全有效'),
	(528, 60, '编程题', '编写函数，实现字符串合并后的字符去重，并要求不转移原始字符串所有权。', 'fn merge_and_dedup(s1: &str, s2: &str) -> String { let mut chars = std::collections::HashSet::new(); for c in s1.chars().chain(s2.chars()) { chars.insert(c); } chars.into_iter().collect() } fn main() { let s1 = "abc"; let s2 = "cde"; let result = merge_and_dedup(&s1, &s2); println!("Result: {}", result); println!("Original s1: {}", s1); }', '函数接收两个字符串的不可变引用，不转移所有权；通过HashSet去重，合并字符后收集为新String；原字符串s1、s2仍可正常使用，符合要求'),
	(533, 60, '编程题', '在main函数中，创建一个Box<T>实例，然后依次调用print_box、modify_box和print_box来展示值的变化。（引用）', 'fn create_box() -> Box<i32> { Box::new(42) } fn modify_box(box_ref: &mut Box<i32>) { *box_ref = Box::new(100); } fn print_box(box_ref: &Box<i32>) { println!("Box contains: {}", box_ref); } fn main() { let mut my_box = create_box(); print_box(&my_box); modify_box(&mut my_box); print_box(&my_box); }', 'print_box接收不可变引用，仅读取值；modify_box接收可变引用，修改值；均不转移Box的所有权，main函数始终拥有所有权，展示值的变化过程'),
	(534, 60, '编程题', '编程实现一个简单的存放i32类型的排序二叉树，拥有初始化、插入、查看长度和查询功能(指针引用)', 'struct TreeNode { element: i32, left: Option<Box<TreeNode>>, right: Option<Box<TreeNode>>, } struct Tree { root: Option<Box<TreeNode>>, len: u32, } impl TreeNode { fn insert(&mut self, element: i32) { let child = if element <= self.element { &mut self.left } else { &mut self.right }; match child { None => *child = Some(Box::new(TreeNode { element, left: None, right: None })), Some(node) => node.insert(element), } } } impl Tree { fn new(element: i32) -> Self { Tree { root: Some(Box::new(TreeNode { element, left: None, right: None })), len: 1, } } fn insert(&mut self, element: i32) { if let Some(root) = &mut self.root { root.insert(element); self.len += 1; } else { self.root = Some(Box::new(TreeNode { element, left: None, right: None })); self.len = 1; } } fn len(&self) -> u32 { self.len } fn find(&self, element: i32) -> bool { let mut current = &self.root; while let Some(node) = current { if node.element == element { return true; } current = if element < node.element { &node.left } else { &node.right }; } false } } fn main() { let mut tree = Tree::new(5); tree.insert(3); tree.insert(7); println!("Length: {}", tree.len()); println!("Find 3: {}", tree.find(3)); }', '通过Box<TreeNode>实现二叉树节点的堆分配，使用Option处理空节点；insert、find方法通过引用传递，不转移所有权；实现初始化、插入、长度查询和值查询功能，符合指针引用的使用规则'),
	(14, 2, '选择题', '下列说法错误的是（）\n选项：A:初始化时的字段顺序必须和结构体定义时的顺序一致|B:初始化实例时，每个字段都需要进行初始化|C:枚举需要包含所有可能字段|D:数组是Rust的基本类型，是固定长度的', 'A', 'A：初始化时的字段顺序不需要和结构体定义时的顺序一致。'),
	(298, 20, '简答题', '结构体与元组、枚举的区别是什么？', '结构体具有命名字段，适合用来表示有明确语义的数据；元组仅靠位置区分字段，更适合小范围的临时数据组合；枚举则用于表示存在多种可能的状态或不同数据类型的集合。', '无'),
	(15, 2, '简答题', '简述在Rust中，若尝试使用[String::from("Hello World!");8]的语法初始化一个元素为String类型的数组，会产生编译错误，其原因是什么；正确的初始化方式是什么。', '编译错误的原因是[value;N]语法要求元素类型必须实现Copy trait，通过复制value来初始化数组所有元素，而String类型未实现Copy trait。正确的初始化方式是使用标准库中的std::array::from_fn函数，例如：\nlet array:[String;8]=std::array::from_fn(|_i|String::from("Hello World!"));', '无'),
	(17, 2, '阅读题', '阅读下面程序，回答问题。\nfn main(){\n    let std_name = "李华";\n    let std_lastname = &std_name[0..1];\n    println!("{}",std_lastname);\n}\n问题：运行该程序会发生什么；说明原因。', '运行该程序代码会崩溃。因为切片的索引必须落在字符之间的边界位置，而中文在UTF-8中占用三个字节，因此没有落在边界处，“李”字取不完整，此时程序会崩溃。', '无'),
	(16, 2, '填空题', '填空完成代码，使该程序能够通过get_number函数判断给定索引是否在向量numbers的有效范围内，若有效则返回并打印对应元素，否则提示索引越界。\nfn main() {\n    let numbers = vec![10, 20, 30, 40, 50];\n    let index = 2;\n    let result = get_number(&numbers, index);\n    match result { \n          (1)   => println!("找到的数字是: {}", num),\n          (2)   => println!("索引越界，无法找到对应数字"),\n    }\n}\nfn get_number(numbers: &Vec<i32>, index: usize) -> Option<&i32> {\n    if index < numbers.len() { \n          (3)   \n    } else { \n          (4)  \n    }\n}', '(1)Some(num)；(2)None；(3)Some(&numbers[index])；(4)None', '无'),
	(59, 7, '填空题', '以下程序试图输出"程"字，填空完成代码。\nfn main() {\n    let s = "程序员";\n    let char1 =   (1)   ; // 获取第一个字符\n    println!("{}", char1); // 应输出"程"\n}', '(1)&s[0..3]', '中文字符占3字节，"程"对应字节索引0-3。Rust要求切片必须在字符边界。'),
	(1, 1, '阅读题', '阅读以下程序，回答问题。\nfn main() {\n    static S:i32 = 3;\n    static X:i32 = 3;\n    unsafe {X += S};\n    assert_eq!(unsafe{X}, 6);\n}\n问题：运行程序会发生什么；为什么。', '会发生编译错误，因为静态变量X是一个不可变的静态变量，无法修改其的值。解决方法：将X声明为可变的静态变量：static mut X:i32=3（或把X声明为一个可变变量：let mut X:i32=3）。', '无'),
	(2, 1, '选择题', '以下哪个关键字用于声明Rust中的不可变变量（）\n选项：A:let|B:mut|C:const|D:static', 'A', '在Rust中，默认情况下，通过let关键字声明的变量为不可变变量；mut关键字用于将let关键字声明的变量标记为可变变量；const关键字用于声明常量；static关键字用于声明静态变量。'),
	(3, 1, '阅读题', '阅读以下程序，回答问题。\nfn main(){//大括号A\n    {//大括号B\n        let a = 10;\n        let b = 10;\n        {//大括号D\n            let result_1 = a + b;\n            println!("result_1 = {}", result_1);\n            let b = 20;\n            let result_2 = a + b;\n            println!("result_2 = {}", result_2);\n        }\n    }\n    {//大括号C\n        let a = 20;\n        let b = 20;\n        let result_3 = a + b;\n        println!("result_3 = {}", result_3);\n    }\n}\n问题：运行上述代码后，分析控制台的输出结果，并解释原因。', 'result_1=20；result_2=30；result_3=40；解析：程序入口为main函数的大括号A。大括号B是第一个外层作用域，定义了a=10、b=10。其内层的大括号D中，先用B中的a和b计算出result_1=20并输出；之后在D内重新定义b=20，再用B中的a和D中的b计算出result_2=30并输出（这里是内层作用域的新变量b，不影响外层作用域的b）。result_2=a+b，即10+20=30，所以输出result_2=30。大括号C是第二个外层作用域，定义了新的a=20、b=20，计算得result_3=40并输出（与其他作用域变量无关）。', '无'),
	(4, 1, '简答题', '简述Rust中静态变量和自动变量的区别。', 'Rust中静态变量和自动变量的区别主要体现在以下几个方面：(1)声明方式：静态变量由static关键字声明，如''static MY_STATIC_VAR:i32=10;''；自动变量通常用let关键字声明，若要可变可加mut，如''let auto_var=5;''；(2)生命周期：静态变量在程序执行前就由系统静态分配存储空间，与程序有相同的生命周期；自动变量在控制流进入其作用域时系统自动分配存储空间，离开作用域时释放空间；(3)作用域：静态变量作用域是整个程序，只要符合可见性规则，在程序的任何模块、函数中都能访问；自动变量作用域局限于所在的代码块。', '无'),
	(5, 1, '选择题', '以下哪个选项关于Rust中常量的描述是正确的（）\n选项：A:常量只能是数字类型，不能是字符串类型|B:常量在声明时必须立即初始化，并且初始化后其值不能被修改|C:常量的命名只能使用驼峰命名法|D:常量在程序运行过程中，其内存地址会不断变化', 'B', 'A：Rust中的常量可以是多种类型，除了数字类型，还可以是字符串类型（字符串字面量）、布尔类型等，比如const HELLO_STR:&str="Hello"；B：这是Rust中常量的基本特性，常量必须在声明时初始化，且一旦初始化，值就不能改变，例如''const NUM:i32=10;''，后续不能再给NUM赋其他值；C：常量的命名通常使用大写蛇形命名法（UPPER_SNAKE_CASE），当然也可以使用其他合法的命名方式，只是大写蛇形命名法是比较常见和推荐的，并非只能用驼峰命名法；D：常量的值是固定的，其内存地址在编译时就确定下来，在程序运行过程中不会变化。'),
	(6, 1, '阅读题', '阅读以下程序，回答问题。\nfn main() {\n    let a: i32;\n    let mut b: i32;\n    const STR: &str;\n    println!("a = {},b = {},STR = {}",a, b, STR);\n}\n问题：上述代码有何错误，该如何更改。', '这段Rust代码存在变量未初始化的问题，a、b是普通变量（a不可变、b可变），const修饰的STR是常量，Rust要求这些在使用前必须初始化。解决方法：\nfn main() {\n    let a:i32 = 0;  //初始化不可变变量a\n    let mut b:i32 = 1;  //初始化可变变量b\n    const STR:&str = "hello";  //初始化常量STR\nprintln!("a={},b={},STR={}",a ,b , STR);\n}', '无'),
	(7, 2, '选择题', '下列说法正确的是（）\n选项：A:此语句正确声明了一个长度为3的整型数组：let arr={1,2,3};|B:元组不能嵌套|C:切片是对数组或向量的引用|D:此语句正确定义了一个枚举：enum Color={Red,Green,Blue};', 'C', 'A：数组定义应为：let arr=[1,2,3]；B：元组可以嵌套；D：枚举定义应为：enum Color{Red,Green,Blue};'),
	(8, 2, '简答题', '简述数组和切片的区别。', '数组是长度固定、元素类型相同的集合，直接存储数据且分配在栈上；切片则是对数组或向量中连续元素的引用，长度可在运行时确定，自身不存储数据，仅指向已有数据的部分区间。', '无'),
	(9, 2, '简答题', '简述如何访问元组中的第二个元素？请举例说明。', '访问元组的第二个元素需使用''.''加索引（索引从0开始）。例如：\nlet tup=(10,20,30);\nlet second=tup.1;//second的值为20', '无'),
	(10, 2, '填空题', '填空完成代码，补全结构体的定义和实例化。\n//定义一个结构体Student，包含name和age字段\nstruct Student {\n    name: String,\n    age: u8,\n}\nfn main() {\n    let s =   (1)   ;//实例化一个name:Tom,age:18的结构体实例。\n    println!("{} {}", s.name, s.age);\n}', 'Student{\nname: String::from("Tom"),\nage: 18,\n}', '无'),
	(18, 2, '编程题', '编写一个Rust函数，实现下列要求。(1)定义Book结构体，包含字段：title（书名，String）、author（作者，String）、pages（页数，u32）、is_read（是否已读，bool），并为其派生Debug特征以支持调试打印；(2)实现build_book函数：接收title:String和author:String作为参数，返回Book实例，其中pages默认为200，is_read默认为false，且使用字段缩略语法初始化与参数同名的字段；(3)实现total_pages函数（接收两个Book引用，返回两本书总页数），调用该函数计算并打印book1和book2的总页数；(4)在main函数中：调用build_book创建书籍book1，书名设为《Rust入门》，作者设为"张三"；基于book1用结构体更新语法创建book2，修改title为《Rust进阶》、pages为350，其余字段继承自book1；将book2的is_read改为true；打印book1和book2的详细信息。', '#[derive(Debug)]\nstruct Book {\n    title: String,\n    author: String,\n    pages: u32,\n    is_read: bool,\n}\nfn build_book(title: String, author: String) -> Book {\n    Book {\n        title,\n        author,\n        pages: 200,\n        is_read: false,\n    }\n}\nfn total_pages(book1: &Book, book2: &Book) -> u32 {\n    book1.pages + book2.pages\n}\nfn main() {\n    // 创建book1\n    let book1 = build_book(String::from("《Rust入门》"), String::from("张三"));\n\n    // 使用结构体更新语法创建book2\n    let mut book2 = Book {\n        title: String::from("《Rust进阶》"),\n        pages: 350,\n        // 显式复制所有非Copy字段\n        author: book1.author.clone(),\n        is_read: book1.is_read,\n    };\n    // 修改book2的is_read状态\n    book2.is_read = true;\n    // 打印书籍信息\n    println!("book1: {:?}", book1);\n    println!("book2: {:?}", book2);\n    // 计算并打印总页数\n    let total = total_pages(&book1, &book2);\n    println!("两本书的总页数是: {}", total);\n}', '无'),
	(19, 2, '选择题', '下列说法正确的是（）\n选项：A:此语句正确声明了包含三个元素的元组：let tup=[1,"a",true];|B:结构体字段的访问使用方括号索引|C:枚举变体可以包含关联数据|D:切片可以直接修改原始数组的值', 'C', 'A：元组声明应使用圆括号()；B：结构体字段访问使用点号.；D：切片不可变引用无法直接修改原数据，需可变切片&mut[]。'),
	(20, 2, '简答题', '简述结构体和元组的异同点。', '相同点：结构体和元组均支持存储不同类型的数据。不同点：(1)字段访问方式不同：结构体通过命名字段访问（如struct Point{x:i32}，访问方式为point.x）；元组通过索引访问（如let tup=(1,"a");，访问方式为tup.0）；(2)类型定义方式不同：结构体需显式定义类型（如struct Person{name:String,age:u32}）；元组的类型由值自动推断（如let tup=(1,"a");的类型为(i32,&str)）；(3)适用场景不同：结构体更适合表示复杂、有明确语义的数据结构（如struct Rectangle{width:u32,height:u32}）；元组适用于简单的临时组合（如函数返回多个值）。', '无'),
	(21, 2, '简答题', '举例说明在Rust中，如何访问结构体的字段值并简述该方法的特点。', '在Rust中，访问结构体字段的方法例子如下：\nstruct Person {\n    name: String,\n    age: u32,\n}\n// 访问字段值\nfn main(){\n    let person = Person {\n        name:String::from("Alice"),\n        age:30,\n    };\n    println!("姓名: {}", person.name);   // 访问name字段\n    println!("年龄: {}", person.age);    // 访问age字段\n}\n特点：(1)通过点号后接字段名（如person.name）；(2)默认获取不可变引用，避免值复制，实现所有权安全；(3)可连续操作不同字段（如person.name.clone()）；(4)结构体变量为mut时，可进行可变访问。', '无'),
	(22, 2, '填空题', '填空完成代码，补全枚举定义和模式匹配。\n//定义表示交通信号TrafficLight的枚举，含Red/Yellow/Green三个变体\n  (1)  {\nRed,\nYellow,\nGreen,\n}\nfn main() {\n    let light =   (2)   ;\n    match light {\n          (3)  => println!("停"),  // 匹配红灯\n          (4)  => println!("行"),  // 匹配绿灯\n        _ => (),\n    }\n}', '(1)enum TrafficLight；(2)TrafficLight::Green；(3)TrafficLight::Red；(4)TrafficLight::Green', '无'),
	(23, 2, '阅读题', '阅读下面程序，回答问题。\nfn main(){\n    let arr = [10, 20, 30, 40];\n    let s = &arr[..3];\n    println!("{}", s[1] + s[2]);\n}\n问题：输出结果是什么；切片s包含哪些元素。', '输出结果是50（下标从0开始，20+30）。切片s包含元素[10,20,30]（切片范围0..3左闭右开）。', '无'),
	(24, 2, '编程题', '编写一个Rust函数，实现下列要求。要求1：定义结构体Point包含x/y（f32类型）字段。要求2：实现函数distance_to_origin计算该点到原点(0.0,0.0)的距离（公式：√(x²+y²)）。', 'struct Point {\n    x: f32,\n    y: f32,\n}\nimpl Point {\n    fn distance_to_origin(&self) -> f32 {\n        (self.x.powi(2) + self.y.powi(2)).sqrt()\n    }\n}\nfn main() {\n    let p = Point { x: 3.0, y: 4.0 };\n    println!("距离: {:.1}", p.distance_to_origin()); // 输出 5.0\n}', '无'),
	(25, 3, '选择题', '以下关于Rust char类型的说法，正确的是（）\n选项：A:char使用双引号声明，如let c="A"|B:char是8位类型，等同于C语言的char|C:字符β是有效的char类型|D:''\\u{00}''表示换行符', 'C', 'A：char用单引号（''A''），双引号用于字符串；B：char是32位Unicode标量值；C：支持任意Unicode字符（包括希腊字母β）；D：''\\u{00}''是空字符（NUL），换行符是''\\n''。'),
	(26, 3, '填空题', '填空完成代码。\nfn main(){\nlet x=5;\nlet y=5   (1)   as   (2)   ;//由默认类型变为u16类型\nassert_eq!(i8::MAX,   (3)   );\nassert_eq!(u8::MAX,   (4)   );\n}', '(1):i32；(2):u16；(3)127；(4)255', '本题首先声明变量x=5（默认推断为i32类型），随后通过类型显式转换as u16将其重新声明为u16类型，实现整数类型转换；assert_eq!是Rust的断言宏，用于在测试中验证两个表达式的值是否相等，若不等则触发panic并打印差异。i8::MAX的值应为127（8位有符号整数的最大正值），u8::MAX的值应为255（8位无符号整数的最大取值）。'),
	(27, 3, '简答题', '简述单元类型和never类型的区别。', '单元类型和Never类型虽然都不表示有实际意义的值，但代表了截然不同的类型概念。单元类型（`()`）用于表示函数或表达式成功执行但无需返回具体数据的情况（如`println!()`的返回值），而Never类型（`!`）则表示控制流永远不会正常返回（如无限循环`loop{}`或导致程序崩溃的操作）。单元类型存在唯一的值`()`，而Never类型没有值，因此可以被视为所有类型的子类型，用于标记不可能产生正常结果的上下文。', '无'),
	(28, 3, '填空题', '填空完成代码。\nuse std::mem::size_of_val;\nfn main(){\nlet c1=''a'';\nassert_eq!(size_of_val(&c1),   (1)   );\nlet c2=''海'';\nassert_eq!(size_of_val(&c2),   (2)   );\nlet unit:()=();\nassert_eq!(size_of_val(&unit),   (3)   );\n}', '(1)4；(2)4；(3)0', '字符''a''和''中''均属于char类型，在Rust中固定占用4字节（存储Unicode标量值的UTF-32编码），size_of_val是Rust的标准库函数，用于在运行时获取一个引用指向的值所占用的内存字节数。因此两次断言均需填4；单元类型()作为零大小类型（ZST），不占用任何内存空间，故size_of_val(&unit)的结果为0，该特性使()成为表示空值的理想选择，常用于无实际返回值的函数或占位场景。'),
	(29, 3, '阅读题', '阅读以下程序，回答问题。\nfn foo()->!{\nloop{\nprintln!("循环中");}\n}\nfn main(){\nfoo();\nprintln!("返回");\n}\n问题：运行该程序会发生什么；为什么这个函数的返回类型是!，它有什么特殊用途。', '运行该程序会进入无限循环，持续输出“循环中”，永远不会执行println!("返回")语句。foo()函数的返回类型是Never类型（!），它表示函数永远不会正常返回控制流给调用者，其特点是没有值，且是其他任意类型的子类型，即与任意类型等价。其特殊用途在于：一是标记函数会永久执行（如示例中的无限循环）或终止程序（如panic!），使函数调用点后的代码成为不可达路径；二是作为所有类型的子类型，能无缝转换为任意类型，这让编译器可进行特殊优化（如消除不可达代码警告），同时确保模式匹配的穷尽性检查，既保证了类型安全，又精确表达了程序的控制流语义。', '无'),
	(30, 3, '选择题', '以下定义i32整数的代码错误的是（）\n选项：A:let num=100|B:let num:i32=100|C:let num=i32_100|D:let num=100_i32', 'C', 'A：在Rust中，默认整数类型是i32；B：显示类型；C：这种定义方法不存在；D：i32为类型后缀。'),
	(31, 3, '选择题', '以下关于Rust说法正确的是（）\n选项：A:i16表示-2ⁿ~2ⁿ-1范围内的整数，其中n为16，通常情况下占用16bit空间。|B:Rust的字符占用8个字节，包括单个的中文、日文、韩文、emoji表情符号等等|C:isize和usize的主要应用场景是用作集合的索引|D:单元类型占用1个内存空间', 'C', 'A：i16为有符号整数，第一位为符号位，因此n为15；B：Rust的字符占用4个字节，不仅仅是ASCII，所有的Unicode值都可以作为Rust字符；D：Rust的单元类型表示一个没有具体值的类型，不占用内存空间。'),
	(32, 3, '简答题', '简述Rust的单元类型()是什么，以及它可以在哪些场景下使用。', 'Rust的单元类型写作“()”，它是一种没有具体值的类型，不占用内存空间，且“()”既可以表示单元类型，也能表示一个单元类型的值。单元类型主要用于函数无返回值的场景（此时函数返回“()”），以及作为复合数据结构中无需实际数据的占位符（如元组或结构体中某字段无需存储具体信息时）。', '无'),
	(33, 3, '填空题', '填空完成代码。\nfn hello() ->   (1)   { \nprintln!("Hello!");\n}\nfn calculate() ->   (2)   { \n    let x = 5;\n    let y = 7;\nx * y\n}\nfn main() {\n    let result = hello();\n    assert_eq!(result, ());\n    let product = calculate();\nassert_eq!(product, 35); \nlet unit: () =   (3)   ;\n    assert_eq!(unit, ());\n}', '(1)()；(2)i32；(3)()', '(1)处()表示Rust中的单元类型()，是不返回有效值的函数的默认返回类型。hello中没有显式返回，隐式返回单元类型()；(2)处当函数体末尾没有分号时，最后一个表达式会作为返回值，两个整数变量x和y（默认为i32类型），然后返回x*y，返回的结果也是i32类型；(3)处单元类型()只有一个值()。'),
	(34, 3, '阅读题', '阅读以下程序，回答问题。\nfn main() {\n    let a:f64=0.1;\n    let b:f64=0.2;\n    let c:f64=0.3;\n    assert!(a+b==c);\n}\n问题：运行以上程序会发生什么；如果出现错误该如何修改。', '程序会panic（程序崩溃，抛出异常）。解决方法：assert!(a+b==c);改为assert!((a+b-c).abs()<0.001);', '由于二进制精度的限制，0.1与0.2相加的结果并不严格等于0.3，即便使用精度较高的f64类型，也可能在小数点后多位出现微小误差。因此，应避免直接在浮点数间测试相等性。解决这一问题的常用方法是判断两数差值的绝对值是否小于某个精度阈值，例如assert!((a+b-c).abs()<0.001);，具体阈值的设定需根据实际场景对精度的要求来确定。'),
	(35, 4, '选择题', '下面关于集合类型的说法，错误的是（）\n选项：A:HashSet<T>是基于HashMap<T,()>实现的|B:Vec<T>保留插入顺序|C:HashMap<K,V>的键不能重复|D:Vec<T>不能包含重复元素', 'D', 'D：Vec<T>可以包含重复元素。'),
	(36, 4, '简答题', '简述在Vector动态数组查询中下标索引和.get方法区别，并解释分别适用于哪种场景。', '在Vector动态数组查询中，下标索引（如vec[i]）通过直接访问指定位置元素，若索引超出范围会导致程序运行时发生panic，因此适用于能明确确认索引合法的场景；而.get(i)方法更为安全，它返回一个Option类型的结果，索引有效时返回Some(&T)，无效时返回None，不会引发程序崩溃，适合处理索引可能越界的不确定访问场景。', '无'),
	(37, 4, '填空题', '函数要求对字符串进行修改，输入要求一个由两个元素组成的向量。第一个是字符串，第二个是命令，输出要求执行命令后的字符串，填空完成代码。\nmod my_module {\n    use super::Command;\n    pub fn transformer(input:   (1)   ) ->   (2)   {\n        let mut output: Vec<String> = vec![];\n        for (string, command) in input {\n            let result = match command {\n                // 其他命令...\n            };\n            output.push(result);\n        }\n        output\n    }\n}', '(1)Vec<(String, Command)>；(2)Vec<String>', '无'),
	(38, 4, '阅读题', '阅读以下程序，回答问题。\nuse std::collections::HashMap;\nfn main() {\n    let mut map = HashMap::new();\n    map.insert("a", 1);\n    map.insert("a", 2);\n    println!("{}", map.get("a").unwrap());\n}\n问题：这段代码是否正确，如果正确输出结果是什么。', '这段代码正确。输出结果为2。', '后插入的值会覆盖旧值，insert()是覆盖行为，不会保留旧值。'),
	(39, 4, '编程题', '编写一个Rust函数，实现统计一段文字中每个字符（包含空格）出现的次数。', 'use std::collections::HashMap;\nfn char_count(text: &str) -> HashMap<char, usize> {\n    let mut counts = HashMap::new();\n    for ch in text.chars() {\n        *counts.entry(ch).or_insert(0) += 1;\n    }\n    counts\n}\nfn main() {\n    // 测试文本（包含空格、字母、标点）\n    let text = "Hello World! 你好";\n    let counts = char_count(text);\n    // 打印结果（哈希表无序，输出顺序可能不同）\n    for (char, count) in counts {\n        println!("''{}'': {}", char, count);\n    }\n}', '编写一个函数，接收一个字符串切片，返回一个HashMap<String,usize>，统计字符串中每个单词出现的次数。'),
	(40, 4, '选择题', '以下哪种类型没有包含在Rust的prelude中（）\n选项：A．Hashmap|B．Vec|C．String|D．Enum', 'A', 'A：HashMap不在prelude中，需要显式引入。'),
	(41, 4, '简答题', '读取指定的数组元素有下标索引与.get两种方法，简述二者区别以及如何选择使用哪一种方式。', '在Rust中，读取数组元素的下标索引（如v[i]）和.get(i)方法的核心区别在于越界处理：下标索引访问在索引越界时会导致程序运行时panic（报错退出），而.get(i)方法会返回Option类型，索引有效时返回Some(&T)，无效时返回None，不会引发程序崩溃。选择使用时，若能明确确保索引不会越界，可使用下标索引以简化代码；若索引可能存在越界风险，则应使用.get(i)方法，通过匹配Option结果安全处理边界情况。', '无'),
	(42, 4, '填空题', '填空完成代码。\n  (1)  \nfn fruit_basket() -> HashMap   (2)   {\n    let mut basket = HashMap::new();\n    basket.insert(String::from("banana"), 2);\n    basket.insert(String::from("apple"), 23);\n    basket.insert(String::from("pear"), 26);\n    basket\n}\n#[cfg(test)]\nmod tests {\nuse super::*;\n    #[test]\n    fn num_of_fruits() {\n        let basket = fruit_basket();\n        assert_eq!(   (3)   , Some(&2));\n    }\n}', '(1)use std::collections::HashMap;；(2)<String,u32>；(3)basket.get("banana")', '(1)处需填入use std::collections::HashMap;：由于HashMap未包含在Rust的预导入模块（prelude）中，必须通过显式引入才能使用，因此此处需添加该语句。(2)处需填入<String,u32>：函数返回值为HashMap，需明确其键值对类型。从代码中insert方法的参数可知，键是String类型（如"banana"对应的String），值是无符号整数类型u32（如2、23等），因此类型参数应为<String,u32>。(3)处需填入basket.get("banana")：测试断言的目的是验证basket中"banana"对应的数量是否为2。HashMap的get方法会返回Option<&V>类型（存在时为Some(&值)，不存在时为None），与右侧的Some(&2)类型匹配，因此此处需用basket.get("banana")获取对应值进行比较。'),
	(43, 4, '阅读题', '阅读以下程序，回答问题。\nfn main() {\n    let v=vec![String::from("Rust is ")];\n    let mut s =v[0];\n    s.push_str("difficult");\n    println!("{s}");\n}\n问题：以上代码能否通过编译，若能，输出是什么；若不能，请说明理由。', '不能通过编译。Rust不允许直接移动Vec中的元素，在let mut s=v[0];这句中会尝试移动出String的所有权，但String没有实现Copy特征。', '无'),
	(44, 4, '编程题', '编写一个Rust函数，定义一个至少8个元素的动态列表，元素类型为u8，筛选出其中的偶数和奇数，分别存入两个动态列表并将三个列表（原始列表，偶数列表，奇数列表）都打印至控制台。', 'fn main() {\n    // 定义一个包含至少8个u8元素的动态列表\n    let numbers: Vec<u8> = vec![1, 2, 3, 4, 5, 6, 7, 8, 9, 10];\n    // 筛选偶数和奇数\n    let (even_numbers, odd_numbers): (Vec<u8>, Vec<u8>) \n        = numbers.into_iter().partition(|&x| x % 2 == 0);\n    // 打印结果\n    println!("原始列表: {:?}", vec![1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);\n    println!("偶数列表: {:?}", even_numbers);\n    println!("奇数列表: {:?}", odd_numbers);\n}', '无'),
	(45, 5, '选择题', '以下哪种转换不需要使用as关键字（）\n选项：A:&String→&str|B:i32→u64|C:bool→i32|D:f64→i32', 'A', 'A：&String到&str是自动解引用（通过Deref特性）；B、C、D：数值类型间转换、bool转整数、浮点转整数都必须显式用as。'),
	(46, 5, '简答题', '简述Newtype模式与类型别名的异同点。', 'Newtype模式与类型别名的相同点在于，二者都能提升代码可读性，且不会带来额外的运行时开销。二者的不同点主要体现在类型本质和功能上：类型别名（通过type关键字定义）只是为现有类型创建了一个新名称，并未产生新类型，编译器会将其与原始类型视为完全相同，它的主要作用是简化复杂类型的表示（例如用MyResult<T>代替Result<T,Box<dyn Error>>），但无法防止不同类型间的混用，也不能绕过孤儿规则（即无法为外部类型实现外部trait）；而Newtype模式是通过元组结构体（如struct MyType(OriginalType)）创建全新的类型，编译器会对其与原始类型进行严格区分，这使得它能够有效防止类型混用，还允许为外部类型实现trait（从而绕过孤儿规则），同时保持零成本抽象的特性。因此，在使用时，若需要严格的类型约束，选择Newtype模式；若仅需简化代码，使用类型别名即可。', '无'),
	(47, 5, '填空题', '填空完成代码。\nuse std::convert::   (1)   ;  \n// 定义摄氏温度新类型\nstruct Celsius(f32);  \n// 定义华氏温度新类型\nstruct Fahrenheit(f32);\n// 实现摄氏到华氏的转换（公式：F = C × 9/5 + 32）\nimpl   (2)   for Fahrenheit {  \n    fn from(c: Celsius) -> Self {\n        Fahrenheit(c.0 * 9.0 / 5.0 + 32.0)  \n    }\n}\nfn main() {\n    let boiling_point = Celsius(100.0);\n    let f: Fahrenheit = boiling_point.  (3)  ;  \n    println!("水的沸点：{:.1}℉", f.0);\n}', '(1)From；(2)From<Celsius>；(3)into()', '(1)处需要导入std::convert::From trait来实现类型转换；(2)处为Fahrenheit实现From<Celsius> trait，定义从摄氏温度到华氏温度的转换逻辑；(3)处使用自动生成的into()方法将Celsius转换为Fahrenheit，这是Rust为From trait自动提供的反向转换方法。'),
	(48, 5, '阅读题', '阅读以下程序，回答问题。\ntype UserID = u64;\ntype ProductID = u64;\nstruct Order {\n    user: UserID,\n    product: ProductID,\n}\nfn process_order(order: Order) {\n    println!("处理订单：用户{}购买产品{}", order.user, order.product);\n}\nfn main() {\n    let uid: UserID = 1001;\n    let pid: ProductID = 2002;\n    // 订单1\n    let order1 = Order { user: uid, product: pid };\n    process_order(order1);\n    // 订单2 - 故意混淆ID类型\n    let order2 = Order { user: pid, product: uid }; // 注意这里\n    process_order(order2);\n    // 使用Newtype改进\n    #[derive(Debug)]\n    struct SafeUserID(u64);\n    #[derive(Debug)]\n    struct SafeProductID(u64);\n    let safe_order = Order {\n        user: SafeUserID(1001).0,  // 必须显式访问\n        product: SafeProductID(2002).0,\n    };\n    process_order(safe_order);\n    // 下面这行会报错吗？\n    let bad_order = Order { user: SafeProductID(3003).0, \n        product: SafeUserID(4004).0 };\n    process_order(bad_order);\n}\n问题：(1)订单order2能否编译通过；为什么。(2)bad_order的创建是否会报错；为什么。', '(1)订单order2能编译通过。在Order结构体的定义中，UserID和ProductID只是u64的别名，本质是同一类型，当我们将这些解包后的u64值赋给Order的字段时，编译器只看到相同的基本类型u64，自然不会报错。(2)bad_order的创建不会报错。由于Newtype模式在访问内部值后的类型擦除行为，虽然我们定义了SafeUserID(u64)和SafeProductID(u64)两个不同的新类型，但当使用.0访问其内部值时，编译器看到的就是原始的u64类型。此时所有的Newtype包装信息都被剥离了，SafeUserID(3003).0和SafeProductID(4004).0都变成了纯粹的u64值。', '无'),
	(60, 7, '阅读题', '阅读以下程序，回答问题。\nfn main() {\n  let mut s = String::from("rust");\n  let s_ref = &s;\n  s.push_str("ocean");\n  println!("{}", s_ref);\n}\n问题：程序能否编译通过；若失败，为什么。', '程序会编译失败。因为同时存在可变借用（push_str需要&mut self）和不可变借用（s_ref），违反Rust借用规则（不能同时存在活跃的可变借用和不可变借用）。解决方法：将s.push_str("ocean");放在最后即可。', '无'),
	(82, 8, '选择题', 'Rust 的生命周期标注主要用于解决什么问题？（）
选项：A:防止内存泄漏|B:避免数据竞争|C:确保引用始终有效|D:提高代码执行效率', 'C', 'A：内存泄漏由所有权系统（RAII）处理；B：数据竞争由所有权+借用规则（&mut 独占性）解决；C: 生命周期（如 ''a）的核心作用是保证引用不会变成悬垂引用。Rust 编译器通过生命周期分析确保：被引用的数据必须比引用者存活得更久；D：生命周期是编译期概念，不影响运行时效率'),
	(49, 5, '编程题', '编写一个Rust函数，实现一个安全距离计算系统，要求：实现米与英尺的相互转换（1米=3.28084英尺），并判断距离是否安全（安全标准：米制：>5m；英制：>16ft），使用类型转换防止米制和英制直接比较。', 'use std::fmt;\nuse std::convert::From;\n// 定义Newtypes并支持复制\n#[derive(Debug, Clone, Copy, PartialEq, PartialOrd)]\nstruct Meters(f32);\n#[derive(Debug, Clone, Copy, PartialEq, PartialOrd)]\nstruct Feet(f32);\n// 实现相互转换\nimpl From<Meters> for Feet {\n    fn from(m: Meters) -> Self {\n        Feet(m.0 * 3.28084)\n    }\n}\nimpl From<Feet> for Meters {\n    fn from(f: Feet) -> Self {\n        Meters(f.0 / 3.28084)\n    }\n}\n// 实现Display\nimpl fmt::Display for Meters {\n    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {\n        write!(f, "{:.1}m", self.0)\n    }\n}\nimpl fmt::Display for Feet {\n    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {\n        write!(f, "{:.1}ft", self.0)\n    }\n}\n// 类型安全的安全距离检查\nfn safe_distance<T>(distance: T) -> bool\nwhere\n    T: Into<Meters> + Copy,\n{\n    let meters: Meters = distance.into();\n    meters > Meters(5.0)\n}\nfn main() {\n    // 米制测试\n    let safe_m = Meters(5.1);\n    let unsafe_m = Meters(4.9);\n    // 英制测试\n    let safe_ft = Feet(16.5);\n    let unsafe_ft = Feet(15.9);\n    // 显示距离\n    println!("安全距离(米): {} -> {}", safe_m, safe_distance(safe_m));\n    println!("危险距离(米): {} -> {}", unsafe_m, safe_distance(unsafe_m));\n    println!("安全距离(英尺): {} -> {}", safe_ft, safe_distance(safe_ft));\n    println!("危险距离(英尺): {} -> {}", unsafe_ft, safe_distance(unsafe_ft));\n}', '无'),
	(50, 6, '选择题', '以下关于Rust中不可变引用（&T）的说法，正确的是（）\n选项：A:不可变引用可以修改其指向的值|B:同一作用域内，一个值最多只能有一个不可变引用|C:不可变引用拥有所指向值的所有权|D:不可变引用离开作用域后，其指向的值不会被释放', 'D', 'A：不可变引用（&T）指向的值默认不可修改，修改会导致编译错误；B：同一作用域内，一个值可以有多个不可变引用（共享只读）；C：引用（包括不可变引用）不拥有值的所有权，仅临时借用；D：由于不拥有所有权，不可变引用离开作用域后，其指向的值不会被释放（所有权仍属于原变量）。'),
	(51, 6, '简答题', '简述Rust中“借用”的两条核心规则，并说明这些规则的作用。', 'Rust 中借用机制的两条核心规则是：(1)同一时刻，对于同一数据，要么只能存在一个可变引用（&mut T），要么可以存在任意数量的不可变引用（&T），二者不可同时出现；(2)所有引用必须始终有效，即引用指向的值在引用的生命周期内不能被释放，防止出现悬垂引用；作用：这两条规则由编译器的借用检查器在编译期强制实施，其核心作用是通过静态分析避免数据竞争（多个指针同时访问同一数据且至少一个用于写入）和悬垂引用等未定义行为，从而在无需运行时垃圾回收的前提下，确保内存安全。', '无'),
	(52, 6, '填空题', '以下程序尝试使用Box在堆上存储一个整数数组，通过可变引用修改数组中的元素，并结合自动解引用特性打印修改后的数组，填空完成代码。\nfn main() {\n//创建存储 [10, 20, 30] 的 Box（数组类型为 [i32; 3]）\nlet mut boxed_arr =   (1)   ;\n//通过可变引用修改数组的第二个元素为 200（提示：需结合解引用）\nlet arr_ref =   (2)   ; \n    arr_ref[1] = 200;\n//利用自动解引用打印数组\n //期望输出：修改后的数组：[10, 200, 30]\nprintln!("修改后的数组：{:?}", boxed_arr);\n}', '(1)Box::new([10,20,30])；(2)&mut*boxed_arr', '(1)处Box::new([10,20,30])在堆上创建数组并通过Box指向它，符合Box管理堆内存的特性。(2)处需要先通过*boxed_arr手动解引用Box得到内部数组，再创建可变引用&mut，最终arr_ref是数组的可变引用（&mut[i32;3]）。打印时，Box<[i32;3]>会通过Deref自动解引用为[i32;3]，因此println!可直接打印数组。'),
	(53, 6, '阅读题', '阅读以下程序，回答问题。\nfn main() {\n    let mut s = String::from("rust");\n    let r1 = &s; // 不可变引用\n    let r2 = &mut s; // 可变引用\n    println!("{} and {}", r1, r2);\n}\n问题：分析其能否编译通过。若不能，请说明原因并给出修改方案。', '该程序不能编译通过。原因：违反了Rust的借用规则（不可变引用与可变引用不能同时存在）。程序中r1是不可变引用，r2是可变引用，二者指向同一变量s且在同一作用域内共存，编译器的借用检查器会报错。解决方法：调整引用的作用域，确保可变引用创建时，不可变引用已失效。例如：\nfn main() {\n    let mut s = String::from("rust");\n    {\n        let r1 = &s; // 不可变引用仅在该作用域内有效\n        println!("{}", r1);\n    } // r1离开作用域，不可变引用失效\n    let r2 = &mut s; // 此时可创建可变引用\n    println!("{}", r2);\n}', '无'),
	(54, 6, '编程题', '编写一个Rust函数，要求接收一个整数切片（&[i32]），返回该切片中所有元素的和。要求使用引用避免所有权转移，并处理切片为空的情况。', 'fn sum_slice(arr: &[i32]) -> i32 {\n    let mut total = 0;\n    // 遍历切片中的元素（通过引用访问，不转移所有权）\n    for &num in arr {\n        total += num;\n    }\n    total\n}\nfn main() {\n    let numbers = [1, 2, 3, 4, 5];\n    let empty_arr: &[i32] = &[];\n    println!("Sum of numbers: {}", sum_slice(&numbers)); // 输出：15\n    println!("Sum of empty array: {}", sum_slice(empty_arr)); // 输出：0\n}', '(1)函数sum_slice的参数为&[i32]（切片的不可变引用），避免了对原数组的所有权转移；(2)遍历切片时，&num通过模式匹配解引用元素，直接访问值而不获取所有权；(3)对于空切片，函数会返回0（初始值total=0，遍历不执行），无需额外处理空值。'),
	(55, 7, '选择题', '创建空String的正确方法是（）\n选项：A:String::empty()|B:String::create()|C:String::new()|D:String::default()', 'C', 'C：String::new()是标准库方法，创建空String。A、B、D：选项的方法不存在。'),
	(56, 7, '选择题', '字符串切片&s[0..3]返回类型是（）\n选项：A:String|B:&str|C:char|D:[u8]', 'B', 'B：切片操作返回字符串的子切片&str（借用原始数据）。'),
	(57, 7, '简答题', '简述Rust中&str和String的核心区别。', '在Rust中，&str和String的核心区别体现在所有权模型和内存管理上：&str是不可变的字符串切片，通过借用指向已有UTF-8数据（如静态字符串或堆上String的内容），其生命周期受借用规则约束，自身仅存储在栈上且无数据所有权；而String是可增长的字符串类型，通过显式声明mut可修改内容，其数据分配在堆上并拥有所有权，支持动态调整内容大小。这种差异决定了&str适用于临时引用字符串场景，而String则用于需要所有权或内容修改的场景。', '无'),
	(58, 7, '填空题', '以下程序尝试拼接两个字符串，填空完成代码。\nfn main() {\n    let s1 = "Rust";\n    let s2 = " is safe!";\n    let s3 =   (1)   ; \n    println!("{}", s3);\n}', '(1)format!("{}{}",s1,s2)', 'format!宏用于安全拼接字符串，返回新的String，避免所有权问题。'),
	(61, 7, '编程题', '编写一个Rust函数，实现简单字符串压缩（如"aaabbbc"→"a3b3c1"），若结果未变短则返回原字符串。', 'fn compress(s: &str) -> String {\n    let mut result = String::new();\n    let mut chars = s.chars().peekable();   // 创建可预看迭代器\n    while let Some(c) = chars.next() {     // 遍历每个字符\n        let mut count = 1;\n        // 统计连续相同字符：使用peek()预看下一个字符\n        while chars.peek() == Some(&c) {\n            count += 1;\n            chars.next();              // 移动迭代器指针\n        }\n        result.push(c);\n        result.push_str(&count.to_string()); // 添加计数字符串\n    }\n    // 仅当更短时返回压缩结果\n    if result.len() < s.len() { result } else { s.to_string() }\n}\nfn main() {\n    let text = "aaabbbcccddd";\n    println!("原字符串长度: {} bytes", text.len());\n    println!("压缩后字符串: {} = {} bytes", compress(text), compress(text).len());\n}', '使用可预看迭代器peekable()高效统计连续相同字符，将字符及其出现次数拼接为新字符串。最终仅当压缩结果比原字符串短时返回压缩数据及其字节数，否则返回原字符串。'),
	(62, 7, '选择题', '以下哪个选项符合slice的值（）\nlet s=String::from("hello cargo");\nlet slice=&s[..4];\n选项：A:"hel|B:"hell|C:hell|D:hello', 'C', 'C：创建切片(slice)的基本语法由上方展示，方括号包含了从字符串中截取的范围，这个范围左闭右开，所以其实只包含了0，1，2，3这几个数字位对应的字母，即hell。'),
	(63, 7, '简答题', '简述Rust中&str和String的区别。', '在Rust中，&str是不可变的字符串切片，它不拥有数据所有权，只是指向已存在的字符串数据（静态字符串或从其他字符串借用而来），其存储在栈上，依赖于所引用的数据，适合用于只读场景；而String是拥有数据所有权的动态字符串，数据存储在堆上，可通过mut关键字进行修改、拼接等操作，适合需要对字符串内容进行更改的场景。二者的核心区别体现在所有权（&str为借用，无所有权；String拥有数据所有权）、可变性（&str不可变；String可修改）以及内存管理（&str引用现有数据；String自主管理堆内存）上。', '无'),
	(64, 7, '填空题', '以下程序实现字符串的输出，根据输出结果，填空完成代码。\nfn main() {\n    let n = String::from("finish the lines");\n    let mut m = String::from("hello");\n    outputit(   (1)   .as_str());\n    rewrite(   (2)     (3)   );\n    println!("{}",m);\n    let result =   (4)   !("{} {}", m, n);\n    let   (5)   = result   (6)   "!!";\n    println!("{}" , result);\n}\nfn outputit(s:   (7)   ) {\n    println!("{}",s);\n}\nfn rewrite(add_string: &mut String) {\n    add_string.   (8)   (", world");\n}\n/*最后输出结果：\nfinish the lines\nhello, world\nhello, world finish the lines!!*/', '(1)n；(2)&mut；(3)m；(4)format；(5)result；(6)+；(7)&str；(8)push_str', '(1)和(7)处主要涉及字符串与切片的类型转换，通过as_str()得知outputit需要切片类型代入，根据后续输入内容得知(1)和(3)处分别为n和m；(2)处对照fn rewrite(add_string:&mut String)可知；(4)处涉及字符串的合并（m，n均为字符串类型）；(5)处根据上下推断为应为result，不加&mut因为是Shadowing形式；(6)处考察拼接符号"+"；(8)处涉及添加字符串String类型。'),
	(65, 7, '阅读题', '阅读以下程序，回答问题：\nfn guessname(name:String){\n    println!("Your name is {}",name);\n}\nfn main() {\n    let guess = "abcde";\n    guessname(guess);\n}\n问题：运行该程序会发生什么；解释原因并给出解决方法。', '会发生编译不通过的情况。原因：在定义方法时定义的name的类型为String，但是在main方法里面的guess定义为let guess="abcde";为&str类型的字符串，是切片类型(即：字符串的字面量为切片)，和String类型不同，故编译不通过。解决方法：应将let guess="abcde";改为let guess=String::from("abcde");', '无'),
	(66, 7, '编程题', '编写一个Rust程序，要求编写多个函数实现多种功能，并统一在main函数下进行调用，完成以下任务：(1)转义处理process_escape()：将输入字符串中的\\\\n替换为换行符；(2)内容修改add_start_end()：在字符串末尾添加"[END]"，并在字符串开头插入"[START]"；(3)动态删除remove_after_double_at()：删除字符串中从第一个"@@"开始到字符串末尾的所有内容（如果存在"@@"）。要求：(1)必须使用String和&str类型操作；(2)禁止使用第三方库；(3)测试时输入字符串为：r#"Hello\\\\nWorld@@This is a test"#', '
// 转义处理函数：将输入字符串中的 \\n（Rust 字面量）替换为换行符 \n
fn process_escape(input: &str) -> String {
    let mut result = String::new();
    let chars: Vec<char> = input.chars().collect();
    let mut i = 0;
    while i < chars.len() {
        // 匹配 Rust 中的反斜杠（直接写 ''\\''，美元符字符串内无需转义）
        if chars[i] == ''\\'' {
            // 匹配反斜杠后面的 ''n'' 字符（直接写 ''n''）
            if i + 1 < chars.len() && chars[i + 1] == ''n'' {
                result.push(''\n''); // 插入真正的换行符
                i += 2; // 跳过反斜杠和 ''n''
            } else {
                // 非 \\n 转义，保留原字符
                result.push(chars[i]);
                i += 1;
            }
        } else {
            result.push(chars[i]);
            i += 1;
        }
    }
    result
}

// 内容修改函数：添加前后缀（补全 return 语句，确保 Rust 编译通过）
fn add_start_end(input: &str) -> String {
    let mut result = String::from("[START] ");
    result.push_str(input);
    result.push_str(" [END]");
    result // 必须返回结果
}

// 动态删除函数：删除第一个 "@@" 后的所有内容
fn remove_after_double_at(input: &str) -> String {
    match input.find("@@") {
        Some(pos) => input[..pos].to_string(), // 截取 @@ 前的子串
        None => input.to_string() // 无 @@ 则返回原字符串
    }
}

fn main() {
    // 测试输入：Rust 原始字符串，内部的 \\n 是字面量（实际存储为 \n 的转义形式）
    let input = r#"Hello\\nWorld@@This is a test"#;
    
    // 执行流程：转义处理 → 动态删除 → 添加前后缀
    let escaped = process_escape(input); // 输出："Hello\nWorld"
    let after_remove = remove_after_double_at(&escaped); // 输出："Hello\nWorld"
    let final_str = add_start_end(&after_remove); // 输出："[START] Hello\nWorld [END]"
    
    // 打印最终结果（换行符会生效）
    println!("最终字符串：\n{}", final_str);
}
', '通过三个独立函数分工实现需求：1. process_escape 精准匹配输入中的 \\n 转义符，替换为真正的换行符；2. remove_after_double_at 用 find 方法定位第一个 @@ 位置，截取前半部分；3. add_start_end 拼接前后缀并返回完整字符串。main 函数按流程调用，测试输入包含 \\n 和 @@，最终输出格式化后的字符串（换行符生效）。'),
	(67, 9, '选择题', '在 Rust 中将一个String赋值给另一个变量时会发生什么？  \n选项：A:数据被复制|B:所有权被转移到新变量|C:创建一个引用|D:两个变量共享所有权', 'B', 'A.数据被复制,String的堆数据不会被隐式复制；B.每个值在同一时间只能有一个所有者。将一个String赋值给另一个变量时，所有权会从原变量转移到新变量；C. 创建一个引用：赋值操作不会自动创建引用；D. 两个变量共享所有权：Rust 默认不允许多重所有权'),
	(68, 9, '简答题', '什么是“悬垂引用”?Rust 如何避免它?', '悬垂引用是指一个指针或引用指向的内存已经被释放或无效，但程序仍然尝试访问它。\n避免悬垂引用的方法：编译时检查：Rust 的所有权系统确保引用不会比它指向的数据存活更久。生命周期标注：强制开发者明确引用之间的关系，防止悬垂引用。作用域规则：数据离开作用域时自动释放，避免无效访问。', '无'),
	(69, 9, '填空题', 'fn get_slice(s: ____)-> &str {\n    &s[0..2]\n}\nfn main() {\n    let s = String::from("Hello");\nlet slice = get_slice(____); \n    println!("Slice: {}", slice);\n}', '1:&String,2:&s', '如果使用参数 s:String会发生所有权转移，s的生命周期仅限于函数体内。之后在函数返回 &s[0..2]时，s会在函数结束时被释放，但返回的切片仍然试图引用已释放的内存导致悬垂引用。'),
	(70, 9, '阅读题', '阅读以下代码，回答问题。\nfn main() {\n    let s = String::from("hello");\n    let s_1 = &s;\n    println!("{}, {}", s, s_1);\n    let s_2 = s;\n    println!("{},{}",s_1,s_2);\n}\n问题：以上代码编译可以成功吗？如果可以，请给出输出结果，如果不可以请解释原因。', '不可以。因为违反了 Rust 的所有权规则，s的所有权转移给s_2后，之前创建的引用s_1是指向s的，s_1变成了悬垂引用', '无'),
	(71, 9, '编程题', '编写一个函数，接受一个String类型的参数并返回其长度，要求不发生所有权的转移。', 'fn get_length(s: &String) -> usize {
    s.len()//返回字符串长度
}
fn main() {
    let s = String::from("hello world");
    let len = get_length(&s);
    println!("The length of {} is {}.", s, len);
}
', '当调用 get_length(&s) 时，通过 & 符号创建的不可变引用，函数接收这个不可变引用后无法修改数据。函数调用结束后，借用自动失效，s 仍然保持着完整的所有权，可以继续在 println! 中使用'),
	(72, 9, '选择题', '下列哪一项适合存放在栈上（）\n选项：A:String类型的字符串|B:Vec<i32>类型的动态数组|C:函数内部定义的局部变量，如：x: i32|D:包含递归引用的结构Node如struct Node {next:Option<Box<Node>>>}', 'C', 'A:String类型存储在堆上,因为它的字符数据是动态分配的,且需要所有权机制管理内存释放；B:Vec<i32>是动态数组，其元素存储在堆上，因为它的长度可变，栈无法预先确定所需空间；C:函数内部的局部变量x:i32适合存放在栈上,因为i32是固定大小的基本类型，生命周期仅限于函数作用域,栈分配高效且自动管理；D:Node包含Box(堆分配指针），整个结构体需堆存储，栈无法直接容纳递归或动态大小的数据。'),
	(73, 9, '简答题', '请简述rust所有权机制，并说明该机制主要解决的问题。', 'rust中每一个值都有一个所有者，任一时刻，每个值有且只有一个所有者，当值的所有者离开作用域，值将会被销毁。主要解决的问题是内存安全与数据竞争。', '无'),
	(74, 9, '填空题', 'fn main() {\n    let mut x = 100;\nlet y = &mut x;\n*y += 100;\n              ;\n    *z += 1000;\n    assert_eq!(x, 1200);\n}', 'let z = &mut x', '横线处需要填写的是创建另一个指向x的可变引用z,所以代码是let z = &mut x。这样既满足Rust可变借用的规则,又能让后续*z += 1000;正确修改x的值,最终通过断言。'),
	(75, 9, '阅读题', '阅读以下两段代码，回答问题。\n代码片段1：\nlet x = 5;\nlet y = x;\n代码片段2：\nlet s1 = String::from("hello");\nlet s2 = s1;\n问题:(1)rust中哪些类型是可以Copy的？(2)两个片段中的代码是否发生了所有权转移？', '(1)任何基本类型的组合可以Copy,不需要分配内存或某种形式资源的类型是可以Copy的。(2)片段2中的代码发生了所有权转移，片段1中没发生。', '代码片段1首先将5绑定到变量x，接着拷贝x的值赋给y，最终x和y都等于5，因为整数是Rust基本数据类型，是固定大小的简单值，因此这两个值都是通过自动拷贝的方式来赋值的，都被存在栈中，完全无需在堆上分配内存。整个过程中的赋值都是通过值拷贝的方式完成（发生在栈中），因此并不需要所有权转移；代码片段2中String不是基本类型，而且是存储在堆上的，不能自动拷贝，所以s1的所有权转移给了s2。'),
	(76, 9, '编程题', '给定以下结构体\nstruct Person {\n    name: String,\n    age: u32,\n}\n请为Person实现两个方法：(1)print_info:接收结构体的不可变引用,并打印其字段信息；(2)update_age:接收结构体的可变引用并修改age字段的值。', 'impl Person {
    fn print_info(&self) {
        println!("Name: {}, Age: {}", self.name, self.age);
    }
    fn update_age(&mut self, new_age: u32) {
        self.age = new_age;
    }
}
', '无'),
	(77, 9, '选择题', '以下关于 Rust 所有权机制的描述，正确的是（ ）\n选项：A:一个值可以同时被多个变量拥有所有权|B:变量的生命周期由其作用域决定|C:栈上的内存分配需要手动回收|D:String类型赋值时不会发生所有权转移', 'B', '在Rust中，所有权遵循单一所有者规则（一个值只能被一个变量拥有），故A错误；变量的生命周期由其作用域决定，离开作用域后内存会自动回收，B 正确；栈上的内存由编译器自动分配和回收，无需手动操作，C错误；String是拥有堆内存的类型，赋值时会发生所有权转移，D错误。'),
	(78, 9, '简答题', '简述Rust中所有权与生命周期的关联及核心特点。', '在Rust中，所有权与生命周期紧密关联，核心特点如下：1. 所有权决定生命周期基础：所有权的 “作用域规则” 是生命周期的基础 —— 当所有者离开作用域，其拥有的值被释放，依赖该值的引用（无论是否借用）也随之失效，这保证了引用不会指向已释放的内存。2. 生命周期约束引用有效性：引用（&）的生命周期不能超过被引用值的所有权生命周期。例如，若一个值的所有权转移或被释放，指向它的引用会立即失效（编译期检查），避免 “悬垂引用”。3. 借用与生命周期的协同：通过借用（引用）访问值时，生命周期确保引用仅在被引用值的所有权有效期间可用。如 “多个不可变引用或单个可变引用” 的借用规则，本质是通过生命周期约束避免引用间的冲突。4. 部分场景的生命周期表现：如 “部分move” 中，原变量因部分所有权转移而整体失效，但未转移所有权的部分（被引用的部分）仍可使用，其生命周期与被引用部分的所有权生命周期一致。', '无'),
	(79, 9, '填空题', '以下程序通过函数打印字符串但不转移所有权，请填空完成代码。\nfn main() {\n    let s = String::from("hello, Rust");\n    print_string(____); // 填空：传递引用以避免所有权转移\n    println!("{}", s); // 确保s仍可使用\n}\nfn print_string(s: &String) { // 函数参数为引用类型\n    println!("{}", s);\n}', '&s', '通过传递字符串的引用（&s），函数print_string仅临时访问字符串而不获取所有权，因此原变量s在函数调用后仍可正常使用，符合所有权机制中 “借用不转移所有权” 的规则。'),
	(80, 9, '阅读题', '阅读以下程序，回答问题：\nfn main() {\n    let mut s1 = String::from("hello");\n    let s2 = &s1;\n    s1.push_str(", world");\n    println!("{}", s2);\n}\n问题：该程序能否正常编译运行？若不能，请说明原因并修改程序使其能正确输出 "hello, world"。', '程序不能正常编译，会出现编译错误。解析：程序违反了 Rust 的借用规则 —— 当存在不可变引用s2时，不能同时对原变量s1进行可变操作（push_str）。Rust 规定 "要么多个不可变引用，要么一个可变引用"，以避免数据竞争。\n解决方法（两种方式均可）：1. 缩小不可变引用的作用域：\nfn main() {\n    let mut s1 = String::from("hello");\n    {\n        let s2 = &s1;\n        println!("临时打印: {}", s2); // 在此作用域内使用不可变引用\n    }\n    s1.push_str(", world");\n    println!("{}", s1); // 输出"hello, world"\n}\n2. 使用可变引用进行修改：\nfn main() {\n    let mut s1 = String::from("hello");\n    let s2 = &mut s1; // 改为可变引用\n    s2.push_str(", world");\n    println!("{}", s2); // 输出"hello, world"\n}', '无'),
	(81, 9, '编程题', '编写一个 Rust 函数，接受一个字符串切片（&str），返回该字符串的反转版本（String 类型），要求不修改原字符串且不转移原字符串的所有权。', 'fn reverse_string(s: &str) -> String {
    s.chars().rev().collect() // 使用chars()迭代字符，rev()反转迭代器，collect()收集为String
}
fn main() {
    let original = String::from("Rust is fun");
    let reversed = reverse_string(&original); // 传递引用，不转移所有权
    println!("Original: {}", original); // 原字符串仍可使用
    println!("Reversed: {}", reversed);
}
', '函数reverse_string的参数为 &str（字符串切片引用），仅临时访问原字符串而不获取所有权，符合借用规则；通过chars ()迭代字符串字符，rev ()反转迭代顺序，最后用collect ()将结果收集为新的String（拥有独立所有权）。原字符串 original在函数调用后仍可正常使用，体现了 “借用不影响原所有权” 的特性'),
	(83, 8, '选择题', '以下哪种情况不需要显式生命周期标注？（）
选项：A:函数返回一个引用，且该引用依赖于输入参数的引用|B:结构体包含引用字段|C:函数返回独立创建的 String|D:多个输入引用影响输出引用的生命周期', 'C', 'A：输出引用依赖输入引用 → 需明确生命周期关系（如 fn foo<''a>(s: &''a str) -> &''a str）；B：结构体含引用字段 → 需标注（如 struct Book<''a> { title: &''a str }）；C：返回独立创建的 String 是所有权转移（非引用），无需生命周期标注；D：多个输入引用影响输出 → 需显式指定生命周期关联'),
	(84, 8, '简答题', '什么是生命周期？为什么 Rust 需要生命周期机制？', '生命周期为借用提供了一种形式化的保障，通过编译时检查确保引用始终有效，不会指向已被释放的内存区域。生命周期确保引用在有效的范围内，不会发生悬挂引用 Rust 通过生命周期注解来帮助编译器跟踪引用的有效期。Rust 需要生命周期机制的核心原因在于彻底解决悬垂引用问题确保被引用的数据始终比引用者存活得更久。通过在编译期严格验证引用关系，生命周期机制能够在代码运行前捕获以下风险：当函数返回引用时，明确要求引用必须源自输入参数或全局静态数据（而非局部变量），从而避免访问已释放内存的致命错误；当结构体包含引用字段时，强制声明生命周期约束以保证外部数据比结构体实例存活更长。', '无'),
	(85, 8, '阅读题', '阅读以下程序，回答问题。
fn output<''a>() -> &''a String { 
   &String::from("xyz")
}
fn main() {
let s = output();
    println!("{}", s);
}
问题：该程序报错，请使用三种方法修复下面的错误', '（1）返回所有权
fn output() -> String { 
    String::from("xyz") 
}
fn main() {
let s = output();
   println!("{}", s);
}
（2）静态字符串引用
fn output() -> &''static str { 
    "xyz"
}
fn main() {
let s = output();
   println!("{}", s);
}
（3）参数化生命周期(可省略)
fn output<''a>(s: &''a String) -> &''a String { 
   s
}
fn main() {
 let a = &String::from("xyz"); 
  let s = output(&a);
  println!("{}", s);
}', '无'),
	(86, 8, '填空题', '以下代码尝试实现一个函数，该函数接收两个字符串切片，并返回其中较长的那个。如果两个字符串长度相同，则返回第一个。请补全代码中缺失的部分
// 请在此处补充适当的生命周期标注
fn longer(s1: （1）, s2:（2）) ->（3）{
   if s1.len() （4）s2.len() {
       s1
   } else {
      s2
  }
}
fn main() {
   let string1 = String::from("abcd");
    let string2 = "xyz";
   let result = longer(string1.as_str(), string2);
   println!("The longer string is: {}", result);
}', '（1）&''a str；（2）&''a str；（3）&''a str；（4）>=', '该标注通过统一的生命周期参数 ''a 声明两个输入参数（`s1` 和 `s2`）与返回值的生命周期绑定关系，确保函数返回的引用（无论是 `s1` 或 `s2` 的引用）始终在输入参数中较短生命周期的有效作用域内有效；编译器在实际调用时会自动将具体参数（如 `String` 的临时切片和 ''static 字面量）的生命周期统一到重叠的较短范围（此处为 `string1` 的作用域），从而保证 `result` 在 `println!` 使用时不会出现悬垂引用，满足 Rust 的内存安全要求。'),
	(87, 8, '选择题', '以下不属于生命周期省略规则的是（）
选项：A:如果函数或方法签名中只有一个引用参数，那么返回的引用默认与该参数持有相同的生命周期参数|B:如果函数有多个引用参数，那么返回的引用默认与参数中生命周期最小的相同|C:如果没有显式标注引用参数的生命周期，Rust 将分别为每个引用参数设定不同的生命周期参数|D:若存在多个输入生命周期，且其中一个是 &self 或 &mut self，则 &self 的生命周期被赋给所有的输出生命周期', 'B', 'A：第二条规则；B：该选项不属于生命周期省略规则。同时，该选项错误，如果函数有多个引用参数，每个输入参数具有独立生命周期，此时编译器无法推断返回引用的生命周期，必须显式标注；C：第一条规则；D：第三条规则'),
	(88, 8, '选择题', '在下列Rust函数签名中，如何正确使用生命周期注解（''a）标注参数和返回值的生命周期？（）
选项：A:fn get_str<''a>(s: &''a str) -> &''a str|B:fn get_str<''a>(s: &str) -> &str|C:fn get_str(s: &''a str) -> &''a str|D:fn get_str<''a>(s: & str) -> &''a str', 'A', 'A：正确；B：未使用生命周期参数 ''a，Rust 要求所有声明的泛型参数（包括生命周期）必须在函数签名中被显示使用；C：缺少生命周期参数声明；D：输出生命周期 ''a 未绑定到输入参数，导致返回的引用可能比输入 s 的引用存活更久，违反生命周期安全规则'),
	(89, 8, '简答题', 'Rust的生命周期省略规则是什么？', '1、如果没有显式标注引用参数的生命周期，Rust 将分别为每个引用参数设定不同的生命周期参数。2、如果函数或方法签名中只有一个引用参数，那么返回的引用默认与该参数持有相同的生命周期参数。3、若存在多个输入生命周期，且其中一个是 &self 或 &mut self，则 &self 的生命周期被赋给所有的输出生命周期。', '无'),
	(90, 8, '填空题', '填空完成代码。
struct extract<''a> {
    text:   (1)  ,//摘录文本
}
impl<''a> extract<''a> {
    // 添加 new 构造函数
    fn new(text: &''a str) -> Self {
        extract { text }
    }
}
//返回较长字符串
fn longest<''a>(s1:   (2)  , s2:  (3)  ) ->   (4)  { 
    if s1.len() > s2.len() { 
     s1 
    } 
    else { 
     s2
    }
}
fn main() {
    let s= "This is a sentence."; 
    let ext = extract::new(s); 
    let s1:  (5)   = "abcdef"; //填写类型需包含生命周期
    let s2:  (6)   = "xyz";//填写类型需包含生命周期
    let long_str = longest(s1, s2); 
    println!("Longest str: {}", long_str);
}', '(1)&''a str；(2)&''a str；(3)&''a str；(4)&''a str；(5)&''static str；(6)&''static str', '解析：(1)结构体字段需要生命周期标注，text 字段是字符串切片引用，必须使用 ''a 生命周期参数表明引用有效期，确保 Extract 实例不会超过其引用的数据。(2)(3)(4)所有输入参数和返回值共享相同的生命周期 ''a，确保返回的引用不会超过输入参数的生命周期，返回值的生命周期取两个参数中较短的那个。(5)(6)字符串字面量存储在二进制只读段，具有整个程序运行期的生命周期。'),
	(91, 8, '阅读题', '阅读以下程序，回答问题。
struct Container<''a> {
    value: &''a i32,
}
fn main() {
    let container; 
    { 
        let y: i32 = 100; 
        container = Container { value: &y }; 
    } 
    println!("容量为{}", container.value);
}
问题：该程序能否编译通过，如果能，请回答打印结果，如果不能请说明理由。', '该程序不能编译通过。在内部作用域中，变量y被创建,y的生命周期仅限于该作用域。当内部作用域结束时，y 被释放，可以知道y的生命周期小于container的生命周期，这导致 container.value 成为一个悬垂引用。随后，在外部作用域中尝试打印container.value 时，该引用已无效，不能编译通过。
解决方法：
struct Container<''a> {
    value: &''a i32,
}
fn main() {
    let container; 
    let y: i32 = 100; 
    container = Container { value: &y }; 
    println!("{}", container.value);
}', '无'),
	(92, 8, '编程题', '现有一个结构体 StrContainer，它包含两个字符串切片。请你编写一段 Rust 程序，实现以下功能：1. 一个构造函数，用于创建 StrContainer 的实例；2. 一个字符串连接方法，将结构体中的两个字符串切片组合成新字符串。部分代码框架已提供，请完成结构体方法的具体实现（包括构造函数和连接方法）。
struct StrContainer<''a> {
    s1: &''a str,
    s2: &''a str,
}
// 结构体方法补充部分
fn main() {
    let s1 = "Hello, "; 
    let s2 = "world!";
    // 创建结构体实例
    let concat = StrContainer::new(s1, s2);
    // 执行连接操作
    let result = concat.connect();
    println!("连接后的字符串为{}", result); 
}', 'impl<''a> StrContainer<''a> {
    // 构造函数，明确生命周期关联
    fn new(s1: &''a str, s2: &''a str) -> Self {
        StrContainer { s1, s2 }
    }
    // 连接字符串
    fn connect(&self) -> String {
        format!("{}{}", self.s1, self.s2)
    }
}', '无'),
	(93, 10, '选择题', '在Rust中，执行`let s2 = s1;`语句（假设`s1`是`String`类型），以下说法正确的是（  ）
选项：A: `s1`仍然可以正常使用|B: `s1`的所有权被转移到`s2`，`s1`失效|C: 这是一个引用操作|D: `s2`会克隆`s1`的值，`s1`不受影响', 'B', 'A：在Rust中，对于`String`等类型，赋值操作会发生移动语义，`s1`的所有权转移给`s2`，`s1`在转移后失效，不能再正常使用，A错误；B：在Rust中，对于`String`等类型，赋值操作会发生移动语义，`s1`的所有权转移给`s2`，`s1`在转移后失效，不能再正常使用，B正确；C：这不是引用操作，C错误；D：`String`类型在这种赋值情况下是移动，不是克隆，D错误'),
	(94, 10, '简答题', '简述移动语义在函数传参和返回值时的表现，并举例说明。', '在函数传参时，若参数类型没有实现`Copy` trait，参数值会发生移动，所有权转移到函数内部。例如：
fn take_string(s: String) {
    println!("Got string: {}", s);
}
fn main() {
    let s = String::from("hello");
    take_string(s); 
    // 这里s已失效，不能再使用，若使用会编译错误
}
在函数返回值时，返回值的所有权会从函数内部转移到调用处。比如：
fn return_string() -> String {
    let s = String::from("world");
    s
}
fn main() {
    let result = return_string();
    println!("Received string: {}", result);
}', '无'),
	(95, 10, '填空题', '补全下面代码，使其能正常编译并输出结果。
fn main() {
    let v = vec![1, 2, 3];
    let v2 = ____; 
    println!("{:?}", v2); 
}', '`v.into_iter().collect()`', '这里需要将`v`的所有权转移并转换为另一个可迭代对象进行收集。`v.into_iter()`会获取`v`的所有权并返回一个消耗`v`的迭代器，`collect`方法用于将迭代器中的元素收集到合适的容器中，在这种情况下是创建一个新的`Vec` 。'),
	(96, 10, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let num = 5;
    let num2;
    num2 = num;
    println!("num: {}, num2: {}", num, num2);
}
问题：分析下面代码能否编译通过，如果不能，请指出原因并改正。', '能编译通过。因为`i32`类型实现了`Copy` trait，在赋值时不会发生移动，而是复制值，所以`num`在赋值后仍然可以正常使用。', '判断代码能否编译通过，关键在于分析变量在赋值等操作中的行为。这里`num`的类型`i32`实现了`Copy` trait，不同于`String`等类型，赋值时不涉及所有权转移，而是复制值，所以代码能正常编译和运行 。'),
	(97, 10, '编程题', '编写一个函数，接收一个`Vec<i32>`类型的向量，对向量中的元素进行平方操作，然后返回一个新的向量。要求使用移动语义来实现，并且不改变原向量。', 'fn square_vector(mut v: Vec<i32>) -> Vec<i32> {
    v.into_iter().map(|x| x * x).collect()
}', '函数接收`Vec<i32>`类型的向量`v`，利用`into_iter`获取`v`的所有权并创建一个消耗`v`的迭代器，通过`map`方法对每个元素进行平方操作，最后使用`collect`方法将处理后的结果收集到一个新的`Vec<i32>`向量中并返回 。'),
	(98, 10, '选择题', '关于 Rust 的移动语义，下列说法错误的是：()
选项：A:赋值操作默认转移所有权而非复制值|B:实现了 Copy trait 的类型在赋值时会自动复制而非移动|C:move 关键字在闭包中用于强制转移环境变量所有权|D:函数返回值总是转移所有权，即使返回的是参数本身', 'D', 'A. Rust 赋值默认执行移动语义，所有权转移到新变量；B. Copy trait 类型（如 i32）在赋值时自动复制，不转移所有权；C. 闭包使用 move 会强制获取环境变量的所有权；D. 函数返回值可能转移所有权，但当返回的是函数参数时，可能涉及借用而非所有权转移'),
	(99, 10, '简答题', '什么是 Rust 的移动语义？它与复制(Copy)和克隆(Clone)有什么区别？', '移动语义是 Rust 的所有权转移机制：当值被赋值给新变量、传入函数或从函数返回时，所有权被转移，原变量失效。
区别：
移动：转移所有权（默认行为），原变量不可再访问；
复制(Copy)：编译器自动执行的按位复制（仅限实现了 Copy trait 的简单类型），原变量仍可用；
克隆(Clone)：显式调用的深度复制（需实现 Clone trait），创建完全独立的新实例', '无'),
	(100, 10, '简答题', '在哪些控制流结构中会发生隐式移动？如何处理 match 中的移动？', '隐式移动发生的场景：1.变量赋值：`let x = y;`（y 所有权转移）；2.函数传参：`func(y)`（y 所有权转移）；3.函数返回：`return y;`（y 所有权转移）；4.结构体/枚举初始化时字段赋值。
match 中的移动处理：match 会移动被匹配的值；使用引用避免移动：`match &value { ... }`；使用 ref 关键字保留所有权：`match value { Some(ref v) => ..., _ => ... }`；对于可 Copy 类型自动复制', '无'),
	(101, 10, '填空题', '补全闭包代码，使其正确获取字符串所有权
fn main() {
    let data = String::from("重要数据");
    let processor = _____ || {
        // 补全此处代码
        println!("处理数据: {}", data);
    };
    processor();
    // 此处不应再使用 data
}', 'move || {
    println!("处理数据: {}", data);
}', 'move 关键字强制闭包获取环境变量 data 的所有权；未使用 move 时，闭包默认借用 data，main 函数后仍可使用 data；使用 move 后 data 所有权转入闭包，闭包外不可再访问'),
	(102, 10, '阅读题', '分析以下程序能否编译？如果不能，为什么？如何修改？
struct Container {
    items: Vec<String>,
}
impl Container {
    fn get_first(&self) -> &str {
        &self.items[0]
    }
    fn remove_first(&mut self) -> String {
        self.items.remove(0)
    }
}
fn main() {
    let mut c = Container {
        items: vec!["A".into(), "B".into()],
    };
    let first = c.get_first();
    c.remove_first();
    println!("第一个元素: {}", first);
}', '不能。解析：1. get_first() 返回不可变引用，借用 c；2. remove_first() 需要 &mut self，与现有借用冲突；3. println! 使用 first 时，c 已被修改（items 内存布局改变）。
修改方案：缩短引用生命周期或分离操作：
fn main() {
    let mut c = Container { items: vec!["A".into(), "B".into()] };
    let first = { // 创建独立作用域
        let tmp = c.get_first();
        tmp.to_string() // 复制数据解除借用
    };
    c.remove_first();
    println!("第一个元素: {}", first);
}', '无'),
	(103, 10, '编程题', '实现坐标移动功能。要求：- 创建函数 `move_point`，接收 (i32, i32) 元组的所有权；- 根据给定的 (dx, dy) 移动坐标；- 返回移动后的新坐标元组；- 在 main 函数中验证移动语义。', 'fn move_point(point: (i32, i32), offset: (i32, i32)) -> (i32, i32) {
    (point.0 + offset.0, point.1 + offset.1)
}
fn main() {
    let position = (10, 20);
    let movement = (5, -3);
    // 移动坐标
    let new_position = move_point(position, movement);
    // 输出结果
    println!("原始位置: ({}, {})", position.0, position.1);
    println!("移动向量: ({}, {})", movement.0, movement.1);
    println!("新位置: ({}, {})", new_position.0, new_position.1);
}', '无'),
	(104, 10, '选择题', '下列说法错误的是().
选项：A: 函数在返回值过程中同样也会发生所有权的转移|B: 当一个包含heap数据的变量离开作用域时,它的值会被drop函数清理,除非所有权转移|C:Rc<T>和 Arc<T>都允许多个所有者共享数据，但 Rc<T>只能用于单线程环境|D:移动语义仅影响函数参数传递，不影响返回值', 'D', '移动语义同时影响函数参数传递和返回值（例如，返回值可能将所有权转移出函数）。'),
	(105, 10, '简答题', '简述rc<T>和arc<T>主要区别是什么.', '在 Rust 中，Rc<T>（引用计数）和Arc<T>（原子引用计数）都是用于启用多重所有权的智能指针，它们的主要区别在于线程安全性和性能：
线程安全性：Rc<T>：非线程安全，只能用于单线程环境。它通过非原子操作来管理引用计数，因此不能安全地在多个线程间共享。Arc<T>：线程安全，可以安全地在多线程间共享。它使用原子操作来管理引用计数，确保在并发环境下的安全性。
性能开销：Rc<T>：由于使用非原子操作，性能开销较小，适合单线程场景。Arc<T>：由于使用原子操作（如std::sync::atomic），性能开销较大，但这是线程安全的必要代价。
适用场景：Rc<T>：单线程环境下需要多重所有权的场景，例如图结构、引用循环管理等。Arc<T>：多线程环境下需要在多个线程间安全共享数据的场景，通常与Mutex、RwLock等同步原语配合使用。
关键限制：Rc<T>：不能通过Send或Sync trait，因此不能跨线程传递。Arc<T>：内部数据必须实现Sync和Send trait（例如Arc<Mutex<T>>）。', '无'),
	(106, 10, '填空题', 'fn main() {
    let msg = String::from("hello");
    print_msg(____);
    let num = 42;
    let closure = ____ || {
        println!("Captured num: {}", num);
    };
    closure();
}
fn print_msg(s: String) { 
    println!("Message: {}", s);
}', 'msg, move', 'print_msg函数参数为String类型，需传递所有权（msg）；闭包需用move强制获取num的所有权（虽num是Copy类型，move不影响，但按题目要求补全）'),
	(107, 10, '阅读题', '读程序,写出程序的输出结果,解释两次函数调用的所有权转移差异
fn main() {
    let s = String::from("Hello World");
    take_ownership(s); 
    let x = 5;
    makes_copy(x); 
    println!("x: {}", x); }
fn take_ownership(some_string: String) {
    println!("{}", some_string);
}
fn makes_copy(some_number: i32) {
    println!("{}", some_number);
}', '输出结果:Hello World,5,x:5
所有权转移差异：take_ownership(s)：String类型的s被移动到函数中，原变量s不再有效。makes_copy(x)：i32类型的x实现了Copy trait，函数参数接收的是值的副本，原变量x仍然有效。', '无'),
	(108, 10, '编程题', '设计一个简单的树形结构，每个节点包含一个整数值和若干子节点。要求满足以下条件：树的结构允许共享子节点（即多个父节点可指向同一子节点）。实现节点的添加和遍历功能。使用 Rust 的所有权机制确保内存安全。代码框架:use std::rc::Rc;struct Node {value: i32,children: Vec<____>, // 填空：指定子节点的类型}impl Node {fn new(value: i32) -> Self {Node {value,children: Vec::new(),}}fn add_child(&mut self, child: ____) { // 填空：指定参数类型self.children.push(child);}fn print_tree(&self, depth: usize) { // 实现递归打印树结构（提示：使用 Rc::borrow() 获取不可变引用）let indent = "  ".repeat(depth);println!("{}{}", indent, self.value);for child in &self.children {child.print_tree(depth + 1);}}}fn main() { // 构建示例树：//   1//  / \// 2   3//    / \//   4   5let node2 = Rc::new(Node::new(2));let node4 = Rc::new(Node::new(4));let node5 = Rc::new(Node::new(5));let mut node3 = Node::new(3);node3.add_child(Rc::clone(&node4));node3.add_child(Rc::clone(&node5));let node3 = Rc::new(node3);let mut root = Node::new(1);root.add_child(Rc::clone(&node2));root.add_child(Rc::clone(&node3));root.print_tree(0);}', 'use std::rc::Rc;
struct Node {
    value: i32,
    children: Vec<Rc<Node>>,
}
impl Node {
    fn new(value: i32) -> Self {
        Node {
            value,
            children: Vec::new(),
        }
    }
    fn add_child(&mut self, child: Rc<Node>) {
        self.children.push(child);
    }
    fn print_tree(&self, depth: usize) {
        let indent = "  ".repeat(depth);
        println!("{}{}", indent, self.value);
        for child in &self.children {
            child.print_tree(depth + 1);
        }
    }
}
fn main() {
    // 构建示例树：
    //   1
    //  / \
    // 2   3
    //    / \
    //   4   5
    let node2 = Rc::new(Node::new(2));
    let node4 = Rc::new(Node::new(4));
    let node5 = Rc::new(Node::new(5));
    
    let mut node3 = Node::new(3);
    node3.add_child(Rc::clone(&node4));
    node3.add_child(Rc::clone(&node5));
    let node3 = Rc::new(node3);
    
    let mut root = Node::new(1);
    root.add_child(Rc::clone(&node2));
    root.add_child(Rc::clone(&node3));
    
    root.print_tree(0);
}', '无'),
	(109, 11, '选择题', '下列关于 &T 和 &mut T 的说法，正确的是？
选项：A:&T 是可变引用，&mut T 是不可变引用|B:&T 允许只读访问，&mut T 允许读写访问|C:&T 和 &mut T 都可以同时存在于同一作用域|D:&mut T 可以自动转换为 &T', 'B', 'A：&T 是不可变引用，&mut T 是可变引用；B：&T 允许只读访问，&mut T 允许读写访问；C：&T 和 &mut T 不可同时存在于同一作用域，同时存在一个可变引用和一个不可变引用违反借用规则；D：&mut T（可变引用）不会自动隐式转换为 &T（不可变引用）。但可以手动将 &mut T 转为 &T，方法是先解引用再取不可变引用。'),
	(110, 11, '选择题', '下列哪一项违反了Rust的借用规则？
选项：A: 同时存在多个不可变引用|B: 同时存在一个可变引用和一个不可变引用|C: 只存在一个可变引用|D: 只存在多个不可变引用', 'B', 'B：同时存在一个可变引用和一个不可变引用违反借用规则（不能同时有可变和不可变引用）。'),
	(112, 11, '填空题', '填空：
let s = String::from("hello");
let r = &s;
match r {
    __ => println!("{}", s),
}', '&s', '无'),
	(113, 11, '阅读题', '阅读以下程序，回答问题：
let mut s = String::from("hi");
let r1 = &s;
let r2 = &mut s;
println!("{}", r1);
问题：运行该程序会发生什么？为什么？', '编译错误。原因：在 r1（不可变引用）和 r2（可变引用）同时存在时，违反借用规则。', '无'),
	(114, 11, '编程题', '写一个函数，接收一个结构体 Point {x: i32, y: i32} 的不可变引用，返回其 x 字段的引用。', 'struct Point { x: i32, y: i32 }
fn get_x(p: &Point) -> &i32 {
    &p.x
}', '无'),
	(128, 11, '阅读题', '阅读以下程序，回答问题。
struct Data {  
    value: i32,  
    ref_value: &i32,  
}
fn main() {  
    let num = 10;  
    let d = Data {  
        value: 5,  
        ref_value: &num,  
    };  
}
问题：缺少什么关键语法？如何补全？', '缺少生命周期参数。
解决方法：添加生命周期标注：
struct Data<''a> {  
  value: i32,  
  ref_value: &''a i32,  
}', '无'),
	(115, 11, '选择题', '关于Rust的引用，下列说法错误的是：（ ）
选项：A:创建悬垂引用时，Rust会抛出编译时错误|B:‘println!’宏语句能显式解引用而.运算符可以隐式借用和解引用|C:同一时刻，要么只能有一个可变引用，要么只能有多个不可变引用|D:&符号即是引用，允许使用值，但是不获取所有权', 'B', 'A.Rust 的编译器会在编译时检查悬垂引用，并抛出错误，确保引用始终有效；B.‘println!’宏可以隐式解引用,即不需要显式使用*解引用， 它会自动处理引用和解引用；C. 这是Rust的借用规则之一：同一时刻，要么只能有一个可变引用，要么只能有多个不可变引用，不能同时存在可变和不可变引用；D. &符号表示引用，它允许你使用值但不获取所有权。'),
	(116, 11, '简答题', '什么是Rust的引用？它与所有权有什么区别？', '引用允许程序访问数据而不获取其所有权，本质上是一种借用机制。Rust 的引用分为不可变引用（&T）和可变引用（&mut T），前者允许多个同时存在但只能读取数据，后者具有独占性但允许修改数据。
引用与所有权的关键区别在于对数据的控制程度和使用方式。引用只是临时借用数据，不会影响原变量的所有权状态，这使得多个部分代码可以安全地共享访问数据。而所有权转移则是永久性的，一旦将字符串所有权传递给函数，原变量就不可再使用。', '无'),
	(117, 11, '简答题', '什么是悬垂引用？Rust如何避免它？', '悬垂引用也叫做悬垂指针，意思为指针指向某个值后，这个值被释放掉了，而指针仍然存在，其指向的内存可能不存在任何值或已被其它变量重新使用。
在Rust中编译器可以确保引用永远也不会变成悬垂状态：当你获取数据的引用后，编译器可以确保数据不会在引用结束前被释放，要想释放数据，必须先停止其引用的使用。例如，函数返回局部变量的引用会导致编译错误，因为局部变量会在函数结束时被释放。', '无'),
	(118, 11, '填空题', '补全代码，使其正确修改字符串
struct Greeter {
    message: String,
}
impl Greeter {
    fn say(&self) {
        println!("{}", self.message);
    }
    fn change_message( ____ ) { 
        self.message.push_str("!");
    }
}
fn main() {
    let mut g = Greeter { message: String::from("Hello") };
    g.change_message();
    g.say();
}', '&mut self', 'change_message方法需要修改Greeter结构体的message字段，因此它需要一个可变引用&mut self作为接收者。&mut表示该方法获取了对结构体实例的可变借用权限，使得方法内部能够修改结构体的字段内容。'),
	(119, 11, '阅读题', '读以下程序，并回答问题。
fn main() {
    let result;
    { 
        let numbers = vec![10, 5, 20, 15];
        result = find_min(&numbers);
}
    println!("The minimum is: {}", result); 
}
fn find_min(nums: &[i32]) -> &i32 {
    nums.iter().min().unwrap()
}
这段代码能编译通过吗？如果不能，为什么？如何修改才能让它正常工作？', '不能。解析：numbers的生命周期仅限于内部代码块，而result存储的是find_min返回的引用（指向numbers的元素），当numbers在代码块结束时被释放，result就成了悬垂引用，出现编译错误。
解决方法：将numbers的声明移到外部作用域：
fn main() {
    let numbers = vec![10, 5, 20, 15];
    let result = find_min(&numbers);
    println!("The minimum is: {}", result);
}', '无'),
	(120, 11, '编程题', '实现一个函数swap_coords，接收一个&mut Point参数，使用解构和解引用交换其x和y的值。', 'struct Point {
    x: i32,
    y: i32,
}
fn swap_coords(p: &mut Point) {
    // 解构获取x和y
    let Point { x, y } = *p;
    // 解引用并交换赋值
    *p = Point { x: y, y: x };
}
fn main() {
    let mut p = Point { x: 10, y: 20 };
    swap_coords(&mut p);
    println!("Swapped: x = {}, y = {}", p.x, p.y);
}', '通过解构取出x和y，然后解引用修改原结构体，直接交换两个字段的值。'),
	(121, 11, '选择题', '以下关于Rust引用的描述，错误的是？（）
选项：A.引用分为不可变引用 &T和可变引用 &mut T|B.引用允许访问值而不转移所有权|C.可变引用 &mut T是 Copy类型，可多次复制|D.解引用操作符 *用于获取引用指向的实际值', 'C', 'A：Rust的引用分为不可变引用（&T）和可变引用（&mut T），这是引用类型的基础分类；B：引用仅提供数据的访问权，不转移所有权，避免了所有权移动带来的资源释放问题；C：可变引用&mut T不是Copy类型。Rust的借用规则要求同一作用域内只能存在一个可变引用（排他性），因此不可复制。不可变引用&T是Copy类型；D：*是解引用操作符，用于通过引用获取实际值（如*r获取r指向的数据）。'),
	(122, 11, '选择题', '为什么以下代码可通过编译？（）
fn main() {
    let mut s = String::from("hello");
    let r1 = &mut s;
    r1.push_str("!"); // (1)
    let r2 = &mut s;  // (2)
    r2.push_str("world");
}
选项：A. r1在(1)后作用域结束|B.允许多个可变引用|C.r2覆盖了r1|D.push_str不消耗引用', 'A', 'A：正确。Rust的非词法作用域生命周期（NLL）规则使r1作用域在最后一次使用（(1)行）后结束，因此(2)可创建新引用；B：错误。Rust禁止同时存在多个可变引用；C：错误。变量覆盖不改变借用规则，r1未释放前不能创建r2；D：不相关。push_str修改数据但不转移引用所有权。'),
	(123, 11, '简答题', '解释Rust中引用的本质，并说明&i32和&mut String两种类型在内存中的表示差异。', '引用本质：引用是内存地址的智能指针，允许访问数据而不获取所有权。编译后是原始指针，但附加借用规则保证安全。
类型差异：&i32：指向整数的不可变引用（64位系统占8字节）；&mut String：指向字符串的可变引用（24字节：8字节指针+8字节长度+8字节容量）。', '无'),
	(124, 11, '简答题', '什么是悬垂引用？Rust编译器如何通过生命周期检查在编译期阻止悬垂引用？', '悬垂引用：指向已释放内存的引用，访问它会导致未定义行为。
生命周期检查机制：（1）编译器比较引用生命周期(''a)和被引用数据的生命周期(''b)；（2）要求''a≤''b（引用的有效期不超过数据的有效期）。', '无'),
	(125, 11, '填空题', '填空完成代码。
fn add_suffix(s: _____) { 
    s.push_str("!");  
}  
fn main() {  
    let mut s = String::from("Hello");  
    add_suffix(_____); 
    println!("{}", s); // 输出 "Hello!"  
}', '（1）&mut String；（2）&mut s', '（1）push_str需要修改字符串，参数必须为可变引用；（2）传递可变引用需显式使用&mut语法。'),
	(127, 11, '阅读题', '阅读以下程序，回答问题。
fn main() {  
    let opt = Some(String::from("Rust"));  
    match opt {  
        Some(s) => println!("{}", s),  
        None => (),  
    }  
    println!("{:?}", opt);  
}
问题：程序能运行吗？为什么？', '不能编译。因为Some(s)移动了String所有权，后续无法使用opt。
解决方法：使用ref获取引用：
match opt {  
  Some(ref s) => println!("{}", s),  
  None => (),  
}', '无'),
	(145, 12, '阅读题', '阅读下面代码，写出程序输出结果。
fn main() {
    let a = 5;
    let b = 3;
    let c = 7;
    let result = a & b | c;
    println!("{}", result);  // 输出 7
}', '7', '计算过程：先计算a&b（5&3=1），然后计算1|c（1|7=7）,最终输出结果为7。'),
	(129, 11, '编程题', '编写一个Rust函数，实现以下功能。要求：1.函数接收一个不可变引用和一个可变引用作为参数；2.基于不可变引用的值修改可变引用的数据；3.处理可能的数据冲突。', '/// 根据配置修改数据状态
/// config:配置的不可变引用（读取配置）
/// state:状态的可变引用（修改状态）
fn apply_config(config: &Config, state: &mut State) {
    // 读取配置值（不可变引用）
    let threshold = config.threshold;
    
    // 修改状态（可变引用）
    if state.value > threshold {
        state.status = Status::Mode5;
    } else {
        state.status = Status::Mode8;
    }
    
    // 记录修改历史
    state.history.push(format!(
        "Applied config {} at {}", 
        config.id, state.timestamp
    ));
}
struct Config {
    id: u32,
    threshold: f64,
}
#[derive(Debug)]
enum Status { Mode5, Mode8 }
struct State {
    value: f64,
    status: Status,
    history: Vec<String>,
    timestamp: u64,
}
fn main() {
    let config = Config { id: 1, threshold: 100.0 };
    let mut state = State {
        value: 150.0,
        status: Status::Mode8,
        history: Vec::new(),
        timestamp: 1672531200,
    };
    
    apply_config(&config, &mut state);
    println!("新状态: {:?}", state.status);
    println!("修改历史: {:?}", state.history);
}', '1.函数同时接收不可变引用(&Config)和可变引用(&mut State)作为参数；2.借用规则允许这种组合，因为两个引用指向不同数据结构；3.函数内部：先通过不可变引用读取配置值，然后通过可变引用修改状态，最后再次修改状态的历史记录，整个过程展示Rust如何安全处理不同类型引用的协作'),
	(130, 11, '选择题', '关于Rust引用类型，以下哪个说法是正确的？（    ）
fn main() {
    let mut s = String::from("hello");
    let r1 = &s;
    let r2 = &mut s;
    println!("{}, {}", r1, r2);
}
选项：A.代码可以编译通过|B.存在悬垂引用|C.同时存在可变和不可变引用|D.需要显式指定生命周期', 'C', 'Rust的借用规则不允许同时存在可变和不可变引用。此处r1是共享引用，但r2是可变引用，会导致编译错误。'),
	(131, 11, '简答题', '解释悬垂引用（Dangling Reference）的成因，并给出两种避免方法。', '悬垂引用发生在引用指向已被释放或无效的内存时。成因包括：返回局部变量的引用，引用生命周期短于被引用数据。
避免方法：使用所有权转移（如返回String而非&str），显式标注生命周期参数，避免在闭包中捕获临时引用', '无'),
	(132, 11, '填空题', '补全process函数，使其能解构Point结构体的字段：
struct Point { x: i32, y: i32 }
fn process(point: &Point) {
    match point {
        ___________ => {
            // 补全代码：打印x和y的值
            println!("x: {}, y: {}", x, y);
        },
        _ => ()
    }
}', 'Point { x, y }', '模式匹配中结构体字段解构不需要ref关键字，因为point是不可变引用，解构出的x和y自动是&i32类型。易错:Point { ref x, ref y }'),
	(133, 11, '阅读题', '代码段①：
fn main() {
let s1 = String::from("hello");
let s2 = s1;
println!("{},cargo",s1);
}
代码段②：
fn main() {
let x = "hello, cargo";
let y = x;
println!("{}, {}", x , y);
}
问题：(1)两段代码哪一段会报错? 代码段②中的x是什么基本类型？(2)简述两段代码的所有权变化。(3)假定一个值可以拥有两个所有者，会发生什么呢？', '（1） 代码段①会报错，x为&str类型。报错原因为所有权归属问题，见（2）。（2）当let s2 = s1执行时，实现的是s1对于内存所有权的转让，这里s2实现了对于内存的所有权的转让，s1不再指向任何数据；而代码段②中，x 只是引用了存储在二进制可执行文件( binary )中的字符串 "hello, cargo"，并没有持有所有权。因此 let y = x 中，仅仅是对该引用进行了拷贝，此时 y 和 x 都引用了同一个字符串。（3）当变量离开作用域后，Rust 会自动调用 drop 函数并清理变量的堆内存。不过由于两个 String 变量指向了同一位置。这就有了一个问题：当 s1 和 s2 离开作用域，它们都会尝试释放相同的内存。这是一个叫做 二次释放（double free） 的错误，是内存安全性 BUG 之一。两次释放（相同）内存会导致内存污染，它可能会导致潜在的安全漏洞，Rust不支持两个所有者。', '无'),
	(134, 11, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let n = String::from("finish the lines!");
    let m = "hello";
    outputit(n.as_str());
    rewrite(&mut m.to_string());
    println!("{}",m);
}
fn outputit(s: &str) {
    println!("{}",s);
}
fn rewrite(add_string: &mut String) {
    add_string.push_str(", world");
}
问题：（1）输出结果以及对应基本类型（2）这段代码没有达到预期效果的原因是？', '（1） 两次输出结果均为&str类型，outputit(n.as_str()); 输出 "finish the lines!"，n是 String 类型，n.as_str() 将其转换为不可变的字符串切片 &str。outputit 函数接收 &str 参数并打印，因此输出类型为 &str；let m = "hello" 定义的是字符串切片 &str 类型，这是不可变的静态字符串。即使通过 m.to_string() 创建临时 String，原始切片 m 本身也无法被修改，main函数里面的println！方法将m输出。（2） 临时值作用域问题：rewrite(&mut m.to_string()) 中：m.to_string() 会创建一个新的临时 String 对象，&mut 引用指向这个临时对象,函数调用结束后临时对象被立即销毁,修改只发生在临时对象上，与原始变量 m 无关', '无'),
	(135, 11, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let m = dangling_reference();
}
fn dangling_reference() -> &String {
    let s = String::from("cargo");
    &s
}
问题：程序报错，解释报错原因', '因为s是在dangling_reference()函数内创建的，当dangling_reference()的代码执行完毕后，s将被释放，但是此时我们又尝试去返回它的引用。这意味着这个引用会指向一个无效的String，这可不对！
修改：去掉引用符号即可，最后String的所有权转给了外面的调用者。', '无'),
	(146, 12, '编程题', '写一个函数，接收两个整数，返回它们的最大公约数（使用欧几里得算法）。', 'fn gcd(mut a: i32, mut b: i32) -> i32 {
    while b != 0 {
        let temp = b;
        b = a % b;
        a = temp;
    }
    a
}
fn main() {
    let a = 56;
    let b = 98;
    println!("{}和{}的最大公约数是：{}", a, b, gcd(a, b));
    // 测试用例
    assert_eq!(gcd(270, 192), 6);
    assert_eq!(gcd(35, 14), 7);
    assert_eq!(gcd(17, 5), 1);
}', '无'),
	(147, 12, '选择题', '下列哪个运算符优先级最高（）
选项：A.*|B.==|C.&&|D.|=', 'A', '解析：
|运算符|结合性|
|---|---|
|单目运算符（例如：逻辑非（！）、取负（-））|/|
|乘法（*）、除法（/）、取模（%）|从左至右|
|加法（+）、减法（-）|从左至右|
|逻辑左移（<<）、逻辑右移（>>）|从左至右|
|按位与（&）|从左至右|
|按位异或（^）|从左至右|
|按位或（|）|从左至右|
|比较运算符（==、!=、<、>、<=、>=）|需要圆括号指定运算顺序|
|逻辑与（&&）|从左至右|
|逻辑或（||）|从左至右|
|赋值运算符（=、+=、-=、*=、/=、%=、&=、|=、^=、<<=、>>=）|从右向左|
表格中运算符的优先级从上至下依次由强到弱。由此可判断优先级：算术运算符*高于比较运算符==高于逻辑运算符&&高于赋值运算符|=。'),
	(136, 11, '编程题', '代码创作题：实现安全的数据缓存结构。题目描述：设计一个缓存结构体 Cache，包含以下功能：（1）存储一个可变的整数计数器 value；（2）存储一个不可变的配置字符串 config；（3）实现方法 get_config 返回配置的不可变引用；（4）实现方法 increment 接受可变引用并增加计数器；（5）实现方法 reset 接受可变引用并重置计数器为0；（6）添加解构模式匹配，在结构体析构时打印调试信息。要求代码满足Rust借用规则，避免悬垂引用，并正确使用解引用操作。', 'struct Cache {
    value: i32,
    config: String,
}
impl Cache {
    // 返回配置的不可变引用
    fn get_config(&self) -> &str {
        &self.config  // 返回不可变引用的字符串切片
    }
    // 增加计数器（接受可变引用）
    fn increment(&mut self, amount: i32) {
        self.value += amount;  // 可变引用修改value
    }
    // 重置计数器为0（接受可变引用）
    fn reset(&mut self) {
        self.value = 0;  // 可变引用重置value
    }
}
// 实现Drop trait进行解构调试
impl Drop for Cache {
    fn drop(&mut self) {
        match *self {
            Cache { ref value, ref config } => {
                // 使用解引用操作符*获取value的值
                println!("Dropping Cache: value={}, config={}", *value, config);
            },
        }
    }
}
fn main() {
    let mut cache = Cache {
        value: 42,
        config: String::from("debug_mode"),
    };
    // 正确顺序：先可变操作，后不可变引用
    cache.increment(10);
    cache.reset();
    let config_ref = cache.get_config();
    println!("Final config: {}", config_ref);
}', '无'),
	(137, 11, '选择题', '下面说法正确的是（）
选项：A.同一作用域，特定数据可以有多个不可变引用|B.同一作用域，特定数据可以有多个可变引用|C.常规引用是一个指针类型，指向了对象的值|D.解引用使用#符号', 'A', 'A:同一作用域，特定数据可以有多个不可变引用，不可变引用只读不写，因此不会引发数据竞争；B:同一作用域，特定数据只可以有一个可变引用，多个可变引用会导致数据竞争风险。Rust通过限制可变引用的唯一性，强制实现“写操作的独占性”；C:常规引用是一个指针类型，指向了对象存储的内存地址；D:解引用使用*符号。在Rust中#通常用于属性（Attribute），如#[derive(Debug)]。'),
	(138, 11, '简答题', '引用的生命周期在Rust中有什么作用？', '生命周期是指引用有效的作用范围，用于确保引用不会指向无效数据。通过生命周期标注，编译器会验证引用的有效性，其作用是防止悬垂引用，保证内存安全。
例如：
fn main() {
    let r;
    { 
        let x = 5;    
        r = &x;  
    }    
println!("r: {}", r); 
}
该代码中r存在于整个main函数作用域，x存在于内部代码块，内部代码块中使r引用了x，但x即将离开作用域时会在此处被销毁，这样就使r变为悬垂引用，之后使用r会导致错误。', '无'),
	(139, 11, '填空题', '填空完成代码
fn main() {
    let numbers = vec![Some(3), None, Some(7)];
    for maybe_num in &numbers {  // 迭代&Option<i32>
        match maybe_num {
            Some(n) if   (1)  n > 5 => println!("Large number: {}", n),  // n为&i32
            Some(n) => println!("Small number: {}", n),
             (2)  => (),
        }
    }
}', '(1)*；(2)None', '该代码创建一个Vec<Option<i32>>类型的向量，包含三个元素：Some(3)、None和Some(7)。在for循环中使用了numbers的不可变引用类型，避免了所有权转移，接着在进行模式匹配时，在第一空处是对Some(n)的匹配，n的类型是&i32，首先要解引用才可以访问该引用对应的值，因此第一空为*。对于第二空，因为模式匹配要覆盖所有可能的变体，之前的两个分支已经处理Some(n)的情况，此处需补充对于None的匹配，因此第二空填None。'),
	(140, 11, '阅读题', '阅读以下程序，回答问题
fn main() {
    let mut a: String = String::from("Rust!");
    let b: &mut String = &a;
    push_string(b);
    println!("{}", a);
}
fn push_string(s: &mut String) -> &mut String {
    s.push_str("Hello");
    s
}
问题：该程序能否编译通过，如果能，请回答打印结果，如果不能请改正并回答正确打印结果。', '不能编译通过。let b: &mut String = &a; 这一行会导致编译错误：&a 创建的是对 a 的不可变引用（类型为 &String），但b的类型被声明为&mut String（可变引用），Rust不允许将不可变引用直接转换为可变引用，因为这会破坏内存安全原则。
改正后的代码：
fn main() {
    let mut a: String = String::from("Rust!");
    let b: &mut String = &mut a;
    push_string(b);
    println!("{}", a);
}
fn push_string(s: &mut String) -> &mut String {
    s.push_str("Hello");
    s
}
正确打印结果：Rust!Hello', '无'),
	(141, 11, '编程题', '编写一个Rust函数，实现对每个学生的平均分，最高分，最低分的计算（主体部分已给出）
enum Course {
    Chinese,
    Math,
    English,
}
struct Student {
    name: String,
    scores: Vec<(Course, u32)>,
}
fn calculate_statistics(students: &[Student]) -> (f64, u32, u32) {}
fn main() {
    let students = vec![
        Student {
            name: "Zhang San".to_string(),
            scores: vec![
                (Course::Chinese, 85),
                (Course::Math, 92),
                (Course::English, 78),
            ],
        },
        Student {
            name: "Wang Wu".to_string(),
            scores: vec![
                (Course::Chinese, 90),
                (Course::Math, 87),
                (Course::English, 95),
            ],
        },
    ];
    let (average, max, min) = calculate_statistics(&students);
    println!("平均分:{:.2},最高分:{},最低分:{}",average,max,min);
}', 'enum Course {
    Chinese,
    Math,
    English,
}

struct Student {
    name: String,
    scores: Vec<(Course, u32)>,
}

fn calculate_statistics(students: &[Student]) -> (f64, u32, u32) {
    let mut all_scores = Vec::new();

    // 遍历所有学生，收集所有分数（仅借用，不转移所有权）
    for student in students {
        for score_pair in &student.scores {
            // 模式匹配提取分数，score_pair是&(Course, u32)，解构后score为&u32，解引用获取值
            match score_pair {
                (_, score) => all_scores.push(*score),
            }
        }
    }

    // 处理无分数的极端情况（返回默认值）
    match all_scores.len() {
        0 => (0.0, 0, 0),
        _ => {
            // 计算总和、平均分、最高分、最低分
            let sum: u32 = all_scores.iter().sum();
            let average = sum as f64 / all_scores.len() as f64;
            let max = *all_scores.iter().max().unwrap();
            let min = *all_scores.iter().min().unwrap();
            (average, max, min)
        }
    }
}

fn main() {
    let students = vec![
        Student {
            name: "Zhang San".to_string(),
            scores: vec![
                (Course::Chinese, 85),
                (Course::Math, 92),
                (Course::English, 78),
            ],
        },
        Student {
            name: "Wang Wu".to_string(),
            scores: vec![
                (Course::Chinese, 90),
                (Course::Math, 87),
                (Course::English, 95),
            ],
        },
    ];

    let (average, max, min) = calculate_statistics(&students);
    println!("平均分:{:.2},最高分:{},最低分:{}", average, max, min);
}', '函数参数为&[Student]（学生切片的不可变引用），仅临时访问学生数据，不转移所有权；通过嵌套遍历收集所有分数（解引用&u32获取实际分数值）；处理无分数的极端情况，使用iter()迭代器计算统计值，最终返回（平均分,最高分,最低分）元组，符合Rust借用规则和内存安全要求'),
	(142, 12, '选择题', '下列关于Rust中表达式说法正确的是（）
选项：A.赋值表达式的值是赋值的值|B.整数除法总是向上取整|C.位运算的优先级都相同|D.算术运算符的优先级高于比较运算符', 'D', 'A：在Rust中，赋值表达式本身返回()（空元组），而不是所赋的值；B：整数除法总是向零取整；C：位运算的优先级并不都是相同的。'),
	(143, 12, '简答题', '简述Rust中算术运算符的优先级顺序。', '乘法(*)、除法(/)和取模(%)运算符具有相同的最高优先级，其次是加法(+)和减法(-)运算符。如果需要改变默认的运算顺序，可以使用圆括号()来明确指定优先计算的部分。例如，在表达式2+3*4中，乘法优先于加法，结果为14；而通过括号改为(2+3)*4后，加法会先计算，结果为20。', '无'),
	(149, 12, '简答题', '简述Rust中比较表达式a==b与赋值表达式a=b的关键区别。', '比较表达式“a==b”用于检查两个值的相等性而不修改操作数，返回布尔值true或false用于条件判断，其优先级较高。而赋值表达式“a=b”执行写入操作，将右值b移动到左值a的内存位置，会改变变量状态且要求a为可变绑定。关键区别在于赋值表达式始终返回单元类型()而非布尔值，这种设计防止了在条件语句中意外使用赋值运算符的常见错误（如“if a=b”会编译失败）。同时赋值运算符具有最低优先级，确保右侧表达式优先计算。', '无'),
	(150, 12, '填空题', '补全代码，实现数字反转功能。
fn reverse_number(mut n: i32) -> i32 {
    let mut reversed = 0;
    while n != 0 {
        // 使用复合赋值操作填空
        reversed =   (1)  ;
        n   (2)  ;
    }
    reversed
}
fn main() {
    println!("{}", reverse_number(1234)); // 输出 4321
}', '(1)reversed * 10 + n % 10；(2)/= 10', '解析：通过n%10获取当前数字的最后一位（如1234%10=4），然后使用reversed*10+n%10将已处理数字左移并拼接新数字（如4×10+123%10=43）。每次处理后，n/=10通过整数除法截断移除已处理的最低位（如123/10=12）。循环持续执行直到n!=0条件不再满足，确保当n被除至0时停止处理，此时所有数位都已反转完成。'),
	(151, 12, '阅读题', '阅读下面程序，写出程序输出。
fn main() {
    let a = 0x0F;
    let b = 0xF0;
    let c = !a;
    let d = a & b;
    let e = a | b;
    let f = a ^ b;
    let g = e == 0xFF;
    println!("c={:x}, d={:x}, f={:x}, g={}", c, d, f, g);
}', 'c=fffffff0,d=0,f=ff,g=true', '解析：
a=0x0F（二进制00001111），b=0xF0（11110000）；
c=!a，即对a按位取反,进行符号扩展→11110000→0xfffffff0；
d=a&b，即a按位与b→00000000→0x0；
e=a|b，即a按位或b→11111111→0xFF；
f=a^b，即a异或b→11111111→0xFF；
g=(e==0xFF)→true。'),
	(152, 12, '编程题', '编写Rust函数，实现要求：判断2024年是否为闰年（能被4整除但不能被100整除，或能被400整除）。', 'fn main() {
    let year = 2024;
    // 比较表达式 + 逻辑表达式
    let is_leap = (year % 4 == 0) && (year % 100 != 0) || (year % 400 == 0);
println!("{}年是闰年吗？{}", year, is_leap);
}', '无'),
	(153, 12, '选择题', '下列关于Rust中原子表达式的说法，正确的是（）
选项：A.原子表达式只能是数字字面量|B.变量引用（如&x）不属于原子表达式|C.函数调用（如fn_call()）是原子表达式的一种|D.原子表达式必须包含运算符', 'C', '解析：
原子表达式是Rust中最基本的表达式，包括字面量（如42、"hello"）、变量名（如x）、变量引用（如&x）、函数调用（如fn_call()）等，无需依赖其他表达式组合而成。
A：不止数字字面量；
B：&x属于原子表达式；
D：原子表达式无运算符。'),
	(154, 12, '简答题', '简述Rust中算术表达式与位运算表达式的区别，并各举一个示例说明其用途。', '算术表达式：用于数值的数学运算（如加减乘除），操作数为数值类型（如i32、f64），结果为运算后的数值。位运算表达式：对数值的二进制位进行操作（如按位与、或、异或），操作数为整数类型（如u8、i64），结果为位操作后的整数。算术用于常规计算，位运算用于底层操作如掩码、权限控制等。
示例：算术表达式：let sum=10+5*2;（计算10与5×2的和，结果为20），用途为基本数学计算。位运算表达式：let mask=0b1010&0b1100;（计算二进制1010与1100的按位与，结果为1000即8），用途为数据掩码、权限控制等。', '无'),
	(155, 12, '填空题', '补全以下代码，使result的值为true（要求使用比较表达式和逻辑表达式组合）。
fn main() {
    let a = 8;
    let b = 3;
    let result = ____; // 补充表达式：a是偶数，且b的2倍小于a
    println!("{}", result);
}', 'a%2==0&&b*2<a', '解析：a%2==0判断a为偶数，b*2<a判断b的2倍小于a，两者通过&&组合，符合条件时结果为true。'),
	(156, 12, '阅读题', '分析以下代码的输出结果，并说明原因。
fn main() {
    let a = 10;
    let b = 3;
    let c = a / b + a % b;
    let d = (a > b) || (b == 0);
    println!("c: {}, d: {}", c, d);
}', 'c:4,d:true', '解析：c的计算：a/b=10/3=3（整数除法），a%b=1，两者相加得4；d的计算：a>b为true， ||或运算采用短路求值直接返回 true 而不再计算右边表达式，因此右侧b==0不执行，整体结果为true。'),
	(157, 12, '编程题', '编写一个函数calculate，接收两个i32类型的参数a和b，返回一个元组(i32,bool)，其中：元组第一个元素：a与b的和乘以a与b的差（即(a+b)*(a-b)）；元组第二个元素：判断a的平方是否大于b的立方（即a²>b³）。要求：使用算术表达式、比较表达式实现。', 'fn calculate(a: i32, b: i32) -> (i32, bool) {
    let product = (a + b) * (a - b);
    let is_greater = a * a > b * b * b;
    (product, is_greater)
}
// 测试示例
fn main() {
    let result = calculate(5, 2);
println!("({},{})", result.0, result.1);
 // 输出(21, true)，因(5+2)*(5-2)=21，5²=25>2³=8
}', '解析：通过算术表达式计算乘积，通过比较表达式判断大小关系，符合题目要求。'),
	(158, 13, '选择题', '以下关于Rust块表达式的描述，错误的是（）
A.块表达式由 {}包裹，内部可包含语句和表达式
B.若块内最后一个表达式无分号，则整个块的值等于该表达式的值
C.若块内以分号结尾的语句结束，则块的值类型为 ()
D.块内所有表达式必须显式用 return返回值', 'D', '解析：
A：正确，块表达式由 {}包裹，内部可混合语句和表达式；
B：正确，末尾表达式无分号时，其值隐式作为块的值（如 {42}返回整数）；
C：正确，末尾有分号时返回 ()（如 {42;}返回单元类型）;
D：错误，块表达式通过末尾表达式隐式返回值，无需显式 return（return用于提前退出函数）。'),
	(159, 13, '选择题', '以下代码的输出是什么（）
fn main() {
    let x = {
        let y = 3;
        y + 1
    };
    println!("{}", x);
}
A.编译错误|B. ()|C. 3|D. 4', 'D', '解析：
A：错误，语法合法可编译；
B：错误，块末尾 y+1无分号，返回非()类型；
C：错误，y的值是3，但表达式 y+1结果为4；
D：正确，块表达式隐式返回 y+1的值4，赋给 x。'),
	(160, 13, '简答题', '简述块表达式的值如何确定。', '块表达式的值由其最后一个元素决定：1）若最后一个元素是无分号的表达式，块的值等于该表达式值；2）若最后一个元素是带分号的语句或无表达式结尾，块的值是()；3）若使用return提前退出，块的值等于return指定的值。', '无'),
	(161, 13, '简答题', '简述何时必须使用return关键字。', '1）当需要在函数体中间提前终止执行并返回特定值时；2）在使用花括号{}定义的闭包体内需要提前返回结果时；3）在循环结构（如while或for）中需要中断循环并立即返回值时。', '无'),
	(162, 13, '填空题', '填空完成代码。
fn main() {
    let mut a = 0;
    let b = 5;
    let c = {
        a = b;
        ______ 
    };
    assert_eq!(c, ());
}', '()', '解析：赋值表达式a=b产生了副作用，修改了a的值；他的返回值始终为()，因此需显式返回()来满足c的类型。'),
	(163, 13, '填空题', '填空完成代码。
fn main() {
    let mut count = 0;
    let result = {
        count += 1;
        if count > 0 {
            ____
        } else {
            false
        }
    };
assert!(result);  
}', 'true', '解析：块内的count+=1产生了副作用，因此if分支需返回true。若此处加“;”或写“return true;”，都会导致语法错误。'),
	(164, 13, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let x = {
        println!("副作用A");
        3;
    };
    println!("x:{:?}", x);
}
问题：该程序会输出什么；为什么。', '输出结果：
副作用A
x:()', '原因：块内的println!产生副作用（打印文本），末尾的“3;”带分号，根据块表达式的规则，语句返回()，x接收块的值()。'),
	(165, 13, '编程题', '编写一个函数，实现摄氏度与华氏度的双向转换。', '// 转换函数（使用块表达式）
fn convert_temp(value: f64, scale: char) -> Result<f64, &''static str> {
    // 块表达式封装转换逻辑
    let result = {
        // 提前返回错误检查
        if !(scale == ''C'' || scale == ''F'') {
            return Err("无效单位: 必须为 ''C'' 或 ''F''");
        }
        if scale == ''C'' {
            value * 1.8 + 32.0  // 摄氏度转华氏度
        } else {
            (value - 32.0) / 1.8 // 华氏度转摄氏度
        }
    };
    Ok(result)
}
fn main() {
println!("32°F = {:.1}°C", convert_temp(32.0, ''F'').unwrap()); 
//unwrap()用于安全提取枚举类型的值
    println!("100°C = {:.1}°F", convert_temp(100.0, ''C'').unwrap());
}', '解析：
1.使用块表达式封装核心逻辑
2.return提前返回错误
3.无副作用的纯计算表达式
4.错误处理集成在表达式中'),
	(166, 13, '选择题', '在Rust中，关于块表达式和分号的说法，正确的是（）
A.块表达式中若最后一行是带分号的语句，该块会返回该语句的值
B.块表达式的返回值由最后一个表达式决定，若最后一个是语句则返回空值
C.分号不会影响表达式的返回值，仅用于代码分隔
D.所有表达式加上分号后都会变成有返回值的语句', 'B', '解析：
A：块表达式中最后一行若为带分号的语句，该块不会返回该语句的值，而是返回空值，A错误；
B：块表达式的返回值由最后一个表达式决定，若最后一个是语句（带分号）则返回空值，B正确；
C：分号会影响表达式的返回值，表达式加上分号后会变成语句，不再返回原表达式的值，C错误；
D：表达式加上分号后会变成语句，语句没有返回值，D错误。'),
	(167, 13, '简答题', '简述在Rust中表达式和语句的主要区别。', '在Rust中，表达式会计算出一个值，而语句不会返回有意义的值。表达式可以没有分号，其计算结果可被用于赋值等操作；语句通常以分号结尾，比如变量声明语句（let语句），它主要用于执行某种操作，不能作为值被赋值给其他变量。例如“x+y”是表达式，会得到计算结果；“let x=3;”是语句，没有返回值。', '无'),
	(168, 13, '填空题', '填空完成代码。
fn main() {
    let a = {
        let mut num = 5;
        num   (1)   3;
        num   (2)   2;
        num 
    };
    assert_eq!(a, 6);
}', '(1) += ;(2) -= ', '解析：块表达式的返回值由最后一个表达式决定（最后一行无分号，其结果会赋值给a），而断言要求a的值为6，因此最后一行(2)处的计算结果需为6。(2)处：若填入-=，则表达式为num-2，其结果需等于6，因此计算前num的值应为8（因为8-2=6）。(1)处：初始num的值为5，若填入+=，则执行num+=3后，num的值变为5+3=8，恰好满足(2)处计算的前置条件（8-2=6）。故(1)处填+=（使num从5变为8），(2)处填-=（8-2=6），最终a的值为6，符合断言要求。'),
	(169, 13, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let b = {
        let x = 10;
        x * 2;
        x + 5
    };
    let c = {
        let y = 3;
        y * 4
    };
    println!("b: {:?}, c: {:?}", b, c);
}
问题：(1)程序运行后，变量b的值是多少；(2)变量c的值是多少。', '(1)15；(2)12', '解析：对于变量b所在的块表达式，其中“x*2;”是带分号的语句，不会影响块的返回值，块的返回值由最后一个表达式“x+5”决定，x的值是10，所以10+5=15，因此b的值是15。对于变量c所在的块表达式，最后一个是表达式“y*4”，y的值是3，3*4=12，所以c的值是12。'),
	(170, 13, '编程题', '编写一个Rust函数，实现计算两个整数的乘积，并在主函数中调用该函数，确保函数返回值正确（通过断言验证）。', 'fn main() {
    let product = multiply(4, 5);
    assert_eq!(product, 20);
}
fn multiply(a: i32, b: i32) -> i32 {
    a * b
}', '无'),
	(171, 14, '选择题', '下列说法错误的是（）
A.if是一个表达式,可以把它放在let语句中等号右边.
B.Match匹配必须穷举所有可能,或使用_替代其余未列出的值
C.if-let只关心一种匹配而忽略其他情况
D.option<T>和T可以看作相同类型', 'D', '解析：D：option<T>和T是不同类型,不可以把option<T>直接当作T,若想使用T,必须将它转换成T。'),
	(172, 14, '简答题', '简述该程序出现错误的原因。
let judgement = true;
let output = if judgement { 1 } else { "0" };', '因为if和else拥有不兼容的类型。rust是一种强类型语言，在编译时必须知道变量类型，而if和else中返回值不同，无法确定output的类型。', '无'),
	(173, 14, '填空题', '补全下面代码,使其最终输出值为Final result:41。
fn main() {
    let mut total = 0;
    let input: Option<i32> = Some(5);
   //处理Option并累加值
    match input {
        Some(x) => total += x,
          (1)   => ()
    }
   //循环计算1到3的和
    let mut i = 1;
    while i <= 3 {
        total += i;
        i += 1;
    }
    // 遍历数组，跳过奇数
    for num in [10, 20, 30] {
        if num % 2 == 1 {
              (2)  ;
        }
        total += num / 2;
    }
    // 无限循环，累加到指定条件
    loop {
        if total > 10 {
              (3)  ;
        }
        total += 1;
    }
    println!("Final result: {}", total);
}', '(1)None；(2)continue；(3)break', '无'),
	(174, 14, '阅读题', '阅读下面程序,写出输出结果。
fn main(){
    let mut count = 0;
    let x: Option<i32> = Some(5);
    if let Some(val) = x {
        count += val;
    }
    let mut loop_count = 0;
    loop {
        loop_count += 1;
        if loop_count == 2 {
            break;
        }
        count += loop_count;
    }
    let mut while_count = 0;
    while while_count < 3 {
        while_count += 1;
        if while_count % 2 == 0 {
            continue;
        }
        count += while_count;
    }
    for num in 0..4 {
        if num % 2 == 0 {
            continue;
        }
        count += num;
    }
    println!("{}", count);
}', '14', '解析：初始状态：count=0。
if let处理：遇到Some(5)，取出5加到count；count=5(0+5)。
loop循环：第1轮：loop_count=1→count=6(5+1)；第2轮：loop_count=2→直接退出循环；最终count=6。
while循环：第1轮：while_count=1(奇数)→count=7(6+1)；第2轮：while_count=2(偶数)→跳过；第3轮：while_count=3(奇数)→count=10(7+3)；最终count=10。
for循环：检查数字0-3：0：偶数→跳过；1：奇数→count=11(10+1)；2：偶数→跳过；3：奇数→count=14(11+3)；最终count=14。
所以最后打印的结果是14。'),
	(175, 14, '编程题', '根据以下要求编写程序。
定义一个函数process_data，接受一个Option<Vec<i32>>类型的参数。
如果传入None，函数返回None；如果传入Some，处理流程如下：
遍历Vec中的每个元素；跳过负数（使用continue），遇到第一个大于100的数时终止遍历（使用break），累加剩余元素的值。如果累加和超过50，返回Some(true)，否则返回Some(false)。在main函数中调用process_data三次，分别传入以下参数：Some(vec![10,20,30])，Some(vec![5,10,100,200])，None。打印每次调用的结果。', 'fn process_data(data: Option<Vec<i32>>) -> Option<bool> {
    let mut sum = 0;
    if let Some(values) = data {
        for num in values {
            if num < 0 {
                continue;
            }
            if num > 100 {
                break;
            }
            sum += num;
        }
        Some(sum > 50)
    } else {
        None
    }
}
fn main() {
    println!("{:?}", process_data(Some(vec![10, 20, 30])));
    println!("{:?}", process_data(Some(vec![5, 10, 100, 200])));
    println!("{:?}", process_data(None));
}', '无'),
	(176, 14, '选择题', '关于Rust条件表达式，以下正确的是（）
fn main() {
let x = Some(5);
    // 选项A
    if let Some(5) = x {
        println!("Five");
    }
    // 选项B
    match x {
        Some(5) => println!("Five"),
        _ => println!("Other"),
    }
    // 选项C
    if x ==5 {
        println!("Five");
    }
}
A.只有选项A编译通过|B.只有选项B编译通过|C.选项A和B都编译通过|D.全部编译通过', 'C', '解析：
选项A使用if-let进行模式匹配；
选项B使用match匹配具体值；
选项C的x是Option类型无法直接与整数比较，因此C错误。'),
	(177, 14, '选择题', '以下哪种循环可以带返回值（）
loop { ... }      // 1
while cond { ... } // 2
for x in vec { ... } //3
A.只有1|B.1和2|C.1和3|D.全部', 'A', '解析：只有loop循环支持break ''值'' 返回指定类型值，while/for的break只能退出循环。'),
	(178, 14, '选择题', '以下哪个表达式会产生不可变借用（）
let v = vec![1,2,3];
// 选项A
for x in &v { ... }
// 选项B
while let Some(x) = v.pop() { ... }
A.只有A|B.只有B|C.都不|D.都产生', 'A', '解析：A：通过&v创建不可变引用；
B："Vec::pop()方法需要可变借用，因为它的方法签名是fn pop(&mut self)->Option<T>，这会自动获取对Vec的可变引用（&mut self），用于修改向量内容（移除并返回最后一个元素）。'),
	(179, 14, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let value = Some(10);
    let mut result = 0;
    if let Some(x) = value {
        match x {
            n if n > 5 => {
                result += n;
                if result % 2 == 0 {
                    result *= 2;
                } else {
                    result -= 1;
                }
            }
            _ => result = -1,
        }
    } else {
        result = 42;
    }
    println!("{}", result);
}
问题：输出结果result是什么。', '20', '解析：变量初始化：value=Some(10)：Option<i32>类型，值为Some(10)。result=0：初始值为0。if let条件匹配：if let Some(x)=value：解构value，成功匹配到Some(10)，将x赋值为10。match表达式：x的值为10，匹配第一个分支n if n>5（条件守卫n>5成立）。执行分支代码：result+=n→result=0+10=10。检查result%2==0：10是偶数，条件成立。执行result*=2→result=10*2=20。因此输出结果为20。'),
	(180, 14, '填空题', '填空完成代码。
enum Result<T, E> {
    Ok(T),
    Err(E),
}
fn check_result(res: Result<i32, String>) {
    match res {
        // 补全：当值为Ok且数值大于0时打印，否则打印错误
        Result::Ok(num) if num > 0 => println!("Valid: {}", num),
        _____________ => println!("Invalid"),
    }
}', 'Result::Ok(_)|Result::Err(_)', '解析：需要覆盖所有非正数Ok和所有Err情况。'),
	(181, 14, '填空题', '填空完成代码。
fn main() {
    let mut sum = 0;
    let numbers = vec![1, 2, 3, 4, 5];
    ''calc: for n in numbers {
        if n % 2 == 0 {
              (1)  ; // 跳过偶数
        }
        sum += n;
        if sum > 8 {
              (2)  ; // 提前终止外层循环
        }
    }
    println!("Final sum: {}", sum); // 输出验证结果
}', '(1)continue；(2)break''calc', '解析：跳过使用continue，终止使用break。'),
	(182, 14, '编程题', '请编写一个Rust程序，使用loop表达式实现一个带重试次数的网络请求模拟。具体要求如下：
模拟一个可能失败的网络请求（用函数mock_request表示，返回Option<String>）；最多重试3次，每次重试间隔1秒；如果请求成功（返回Some），输出结果并立即退出程序；如果重试次数用完仍失败，输出错误信息；必须使用loop表达式实现核心逻辑；需处理Option类型，使用if-let或match表达式判断结果；相关的随机数依赖已经在Cargo.toml中。
部分代码已给出：
use std::thread;
use std::time::Duration;
//模拟网络请求：50%概率返回Some("Success")，50%概率返回None
fn mock_request() -> Option<String> {
    if rand::random() {
        Some("Success".to_string())
    } else {
        None
    }
}
fn main() {
    let mut retries = 0;
    // 你的代码从这里开始
    loop {
        //编写程序
        }
    }
}', 'use std::thread;
use std::time::Duration;
// 模拟网络请求：50% 概率返回 Some("Success")，50% 概率返回 None
fn mock_request() -> Option<String> {
    if rand::random() {
        Some("Success".to_string())
    } else {
        None
    }
}
fn main() {
    let mut retries = 0;
    loop {
        // 调用模拟请求
        let response = mock_request();
        
        // 判断结果并处理
        if let Some(text) = response {
            println!("请求成功: {}", text);
            break;
        } else {
            retries += 1;
            if retries >= 3 {
                println!("错误：已达到最大重试次数");
                break;
            }
            println!("请求失败，正在重试... (次数: {})", retries);
            thread::sleep(Duration::from_secs(1));
        }
    }
}', '无'),
	(183, 14, '选择题', '下列说法错误的是（）
A.loop循环必须使用break语句才能退出
B.for循环中可以使用continue跳过当前迭代
C.match匹配分支的顺序会影响执行结果
D.if let表达式可以避免嵌套的match语句', 'C', '解析：
A：loop是无限循环，必须用break退出，正确；
B：continue可跳过当前迭代剩余代码，正确；
C：match分支按编写顺序匹配，但Rust要求分支互斥且覆盖所有情况，改变顺序不影响匹配逻辑，错误；
D：if let是match的语法糖，用于简化单分支匹配，正确。'),
	(184, 14, '填空题', '补全下面代码，使输出Sum:46。
fn main() {
    let mut sum = 0;
    let mut counter = 0;
    loop {
        counter += 1;
        if counter > 8 {
              (1)  ; // 退出循环
        }
        if counter % 4 == 0 {
              (2)  ; // 跳过4的倍数
        }
        sum += counter;
    }
    let mut num = 10;
    while num > 0 {
        if num % 3 == 0 {
            num -= 2;
              (3)  ; // 跳过本次迭代
        }
        sum += num;
        num -= 1;
    }
    println!("Sum: {}", sum); // 目标输出 Sum: 25
}', '(1)break；(2)continue；(3)continue', '解析：这段代码通过两段循环实现累加，最终输出Sum:46。第一段loop循环累加1到8中非4的倍数（1+2+3+5+6+7=24）；第二段while循环从10递减，跳过所有3的倍数（9,6,3）并累加剩余值（10+7+4+1=22），总和为24+22=46。填空处的break用于退出第一循环，continue分别跳过4的倍数和3的倍数。'),
	(185, 14, '简答题', '简述Rust中loop、while、for三种循环的核心区别是什么。', 'Rust的三种循环具有明确的语义分工：loop是无条件无限循环，必须手动显式break退出，适合需要完全控制流程的场景如重试机制；while是条件前置循环，每次迭代前检查条件，适用于条件明确的简单循环，条件符合即退出循环；for基于迭代器自动处理边界，提供最安全的集合遍历方式，for通常性能最优（编译器优化迭代器）。核心区别在于：loop最灵活（可返回值），while最直接，for最安全高效。实际开发中应优先选择for保证安全性，条件循环用while，仅当需要精细控制或返回值时才使用loop。', '无'),
	(186, 14, '阅读题', '阅读下面代码，写出输出结果。
fn main() {
    let mut value = 0;
    let data = Some(7);
    if let Some(x) = data {
        value += x * 2; // 7 * 2=14
    }
    for i in 0..6 { // 遍历0,1,2,3,4,5
        if i == 1 || i == 4 {
            continue; // 跳过1和4
        }
        if i == 5 {
            break;    // 遇到5时终止循环
        }
        value += i;   // 累加：0+2+3=5
    }
    
    let mut n = 5;
    while n > 0 {     // 循环5次(n=5,4,3,2,1)
        n -= 1;       // 先减1：n=4,3,2,1,0
        if n == 2 {
            continue; // 跳过n=2时的累加
        }
        value += n;   // 累加：4+3+1+0=8
    }
    println!("Result:{}", value);
}', 'Result:27', '解析：这段代码通过三个步骤累加计算，最终输出Result:27。首先，if let提取Some(7)的值并翻倍，使value变为14；接着for循环遍历0到5，跳过1和4并在遇到5时终止，累加0、2、3后value达到19；最后的while循环从5递减，跳过2但累加4、3、1和0（循环终止前n=0也被累加），最终value增加8得到27。'),
	(187, 14, '编程题', '编写Rust函数process_numbers,实现以下要求：
接收Option<Vec<i32>>参数；输入None返回None；输入Some(vec)时：跳过所有奇数（continue）；遇到首个大于50的数终止遍历（break）；将符合条件的偶数乘以2后累加；返回Option<bool>：累加值>100返回Some(true)，否则Some(false)。', 'fn process_numbers(data: Option<Vec<i32>>) -> Option<bool> {
        let mut sum = 0;
        if let Some(numbers) = data {
            for num in numbers {
                // 跳过奇数
                if num % 2 != 0 {
                    continue;
                }
                // 终止条件
                if num > 50 {
                    break;
                }
                // 偶数乘以2累加
                sum += num * 2;
            }
            Some(sum > 100)
        } else {
            None
        }
    }
    fn main() {
        // 测试用例
        println!("{:?}", process_numbers(Some(vec![10, 20, 30, 40, 60])));  
// Some(true)  (10+20+30+40)*2=200>100
        println!("{:?}", process_numbers(Some(vec![8, 15, 30, 55])));       
// Some(false) (8+30)*2=76<100
        println!("{:?}", process_numbers(Some(vec![51, 2, 4])));            
// Some(false) 遇到51立即终止，未处理2和4
        println!("{:?}", process_numbers(None));                            
// None
}', '解析：首先使用if let解构输入，None直接返回，Some(vec)则进入处理流程；其次遍历向量元素，通过continue跳过奇数，遇到首个大于50的数立即break终止，同时将不大于50的偶数乘以2后累加；最后根据累加值是否大于100返回相应布尔值。测试用例验证了所有边界条件：[10,20,30,40,60]累加200返回Some(true)，[8,15,30,55]累加76返回Some(false)，[51,2,4]遇51终止返回Some(false)，以及None输入直接返回None。'),
	(188, 14, '选择题', '以下关于Rust说法正确的是（）
A.Rust提供三元运算符(形如Exp?Exp∶Exp的表达式)，可以用来替换if表达式
B.match表达式的匹配分支的模式可以使用了通配符“_”，用于匹配所有可能的情况
C.loop表达式默认无限循环，只能使用break来结束循环
D.Rust提供的for表达式直接通过索引访问元素', 'B', '解析：
A：Rust程序设计语言并没有提供三元运算符，这是因为Rust的if语法构成的是一个表达式，可以直接实现三元运算符的功能，作为一个子表达式构成一个更为复杂的表达式，这也有助于开发人员写出可读性更强的代码；
C：构成loop表达式的块表达式是循环体，程序将会不断重复执行其块表达式中的代码，直到遇到break表达式或程序退出指令才能结束循环；
D：Rust的for表达式所代表的循环结构被称为迭代器循环，这是因为Rust提供的for表达式只适用于迭代器提供的元素上进行遍历的语法结构，而不是直接通过索引访问元素。'),
	(189, 14, '简答题', '简述break和continue在循环中的作用，并说明其在loop中的特殊用法。', '在Rust的循环控制中，break会立即终止当前循环（或指定的带标签循环），将控制流转移到循环体之后的语句；而continue则会跳过当前迭代的剩余部分，直接开始下一次循环迭代。这两种控制语句都支持循环标签（如''outer:），这在嵌套循环中可以实现精确的跳转控制。在loop循环中，break可以携带返回值（如break 42;），这使得loop不仅可以作为无限循环使用，还能作为一个可返回值的表达式，这是while和for循环所不具备的特性。', '无'),
	(190, 14, '填空题', '填空完成代码。
fn main() {
    let numbers = [43,88,56,0,100,77,36];
    let mut count = 0;
    //统计100出现之前的非零偶数的个数
    for &num in numbers.iter() {
        if num == 0 {
              (1)  ;
        }
        // 使用Option处理特殊值
        let op = match num {
            100 => None,
            _ => Some(num)
        };
        match op {
              (2)   => {
                if x%2==0 {
                    count += 1;
                }
            },
            None => {
                  (3)  ;
            }
        }
    }
    println!("100出现之前的非零偶数有{}个", count);
}', '(1)continue；(2)Some(x)；(3)break', '解析：(1)要求"统计非零偶数",当遇到num==0时，使用continue跳过当前循环迭代。(2)match匹配Option类型，Some(x)分支处理非100的值,将值绑定到变量x，用于后续的偶数判断。(3)要求"100出现之前",当遇到None（即数字100）时，使用break终止整个循环。'),
	(191, 14, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let mut counter = 0;
    let mut sum = 0;
    let result = ''outer: loop {
        ''inner: loop {
            counter += 1;
            if counter % 3 == 0 {
                continue ''inner;
            }
            if counter > 10 {
                break ''outer counter * 2;
            }
            sum+=counter;
            break;
        }
    };
    println!("sum: {},result: {}", sum,result);
}
问题：回答输出结果，并简要分析。', 'sum:37,result:22', '原因：跳过所有3的倍数（counter%3==0），即3/6/9被continue''inner跳过，累加非3的倍数（sum+=counter），1+2+4+5+7+8+10=37，当counter>10时跳出外层循环，即counter=11触发break''outer但未被累加，返回counter*2。'),
	(299, 20, '填空题', '补全以下泛型结构体Pair<T>的定义和方法，使其有一个pub字段first和Private字段second，并在impl块中定义一个关联函数new。
struct Pair<T> {
  (1)  ,
  (2)  ,
}
impl<T> Pair<T> {
pub fn new(first: T, second: T) -> Self {
  (3)  
 }
}
fn main() {
let p = Pair::new(1, 2);
println!("{}", p.first); // 可 访 问
}', '（1）pub first: T；（2）second: T；（3）Pair { first, second }', '无'),
	(192, 14, '编程题', '根据以下要求，编写一个Rust程序。
（1）处理一组学生成绩（数组包含错误数据），统计A（90-100）、B（80-89）、C（60-79）和D（<60）的人数并输出
（2）要求使用Option类型处理无效成绩，并使用match表达式进行分支判断来统计各等级人数
（3）成绩数组已给出，let scores=[92,75,190,63,88,45,-33,95,78];', 'fn analyze_scores(scores: &[i32]) {
    // 统计各等级人数    
    let mut a_count = 0;    
    let mut b_count = 0;    
    let mut c_count = 0;    
    let mut d_count = 0;

    for &score in scores {
        // 使用Option处理特殊值
        let op = match score {
            0..=100 =>Some(score),
            _ => None
        };

        match op {
            Some(x) => {
                // 使用match划分等级
                match x {            
                    90..=100 => a_count += 1,            
                    80..=89 => b_count += 1,            
                    60..=79 => c_count += 1,            
                    _ => d_count += 1, // <60
                }
            },
            None => {
                continue;
            }
        }
    }

println!("成绩分布:\n  A: {}\n  B: {}\n  C: {}\n  D: {}",
a_count,b_count,c_count,d_count);
}

fn main() {
    let scores = [92, 75, 190,63, 88, 45,-33, 95, 78];
    analyze_scores(&scores);
}', '无'),
	(193, 15, '选择题', '以下哪项属于Rust中的程序项声明语句（）
A.let x = 5;
B.fn calculate (a: i32) -> i32 { a * 2 }
C.println!("Hello");
D.3 + 4;', 'B', '解析：
A：A是let变量绑定语句；
B：B是函数声明，属于程序项；
C：C是宏调用语句；
D：D是表达式语句。'),
	(194, 15, '简答题', '简述你对Rust中语句的理解。', '在Rust中，语句负责完成程序中某一个具体的操作，但是不返回值。Rust中的语句可以分为声明语句和表达式语句两类。声明语句用于在块内引入新的程序项或变量名称。因而，声明语句可以分为程序项声明语句和let声明语句两类。对程序项声明语句来说，程序项包括：类型定义、结构体定义、枚举定义、联合体定义、常量项、静态项、模块、外部声明、use声明、函数定义、trait定义、实现、外部块。对let语句来说，Rust程序设计语言通过let语句在程序中定义和引入新的变量。', '无'),
	(195, 15, '填空题', '填空完成代码。
fn main() {
    let nums =   (1)  ![1, 2, 3];
     (2)  !("Length:{}",nums.len());
}', '（1）vec；（2）println', '解析：vec!是Rust标准库提供的向量创建宏，用于快速初始化向量。println!宏用于格式化输出，{}是占位符，会替换为nums.len()的结果。'),
	(196, 15, '阅读题', '阅读以下程序，回答问题。
fn calculate(a: i32, b: i32) -> i32 {
    a * b
}
fn main() {
   let (x, y) = (3, 4);
   let result = calculate(x, y);
   println!("{} * {} = {}", x, y, result);
   result + 10;  // 表达式语句
   if result > 10 {
     println!("Result is large"); 
   }
}
问题：（1）第1-3行和第5行分别属于什么语句类型。
（2）程序执行后，控制台会输出什么内容。', '（1）第1-3行是程序项声明语句（函数声明），fn关键字定义了一个接收两个i32参数并返回乘积的函数；第5行是let语句，通过模式绑定将元组(3,4)解构为变量x和y。
（2）控制台输出为：3*4=12。首先在第5行，有x=3，y=4，然后在第6行调用calculate(3,4)返回12，赋值给result，接着在第7行，println!宏将x、y、result的值代入占位符，打印结果。', '无'),
	(197, 15, '编程题', '编写一个Rust函数，实现：（1）收一个Vec<i32>类型的参数（整数向量）；（2）计算并返回向量中所有偶数的和；（3）如果向量为空或没有偶数，返回0的功能。
fn sum_even_numbers() -> {}
// 补全代码
// 测试函数功能
fn main() {
    let test1 = vec![1,2,3,4,5];
    let test2 = vec![1,3,5];
    let test3 = vec![];
    println!("测试1结果:{}", sum_even_numbers(test1)); //应输出6（2+4）
    println!("测试2结果:{}", sum_even_numbers(test2)); //应输出0（无偶数）
    println!("测试3结果:{}", sum_even_numbers(test3)); //应输出0（空向量）
}', 'fn sum_even_numbers(numbers: Vec<i32>) -> i32 {
    // 初始化累加器为0
    let mut sum = 0;
    // 遍历向量中的每个元素
    for num in numbers {
        // 检查元素是否为偶数（能被2整除）
        if num % 2 == 0 {
            // 累加偶数
            sum += num;
        }
    }
    // 返回累加结果
    sum
}
// 测试函数功能
fn main() {
    let test1 = vec![1, 2, 3, 4, 5];
    let test2 = vec![1, 3, 5];
    let test3 = vec![];
    println!("测试1结果: {}", sum_even_numbers(test1)); // 应输出 6（2+4）
    println!("测试2结果: {}", sum_even_numbers(test2)); // 应输出 0（无偶数）
    println!("测试3结果: {}", sum_even_numbers(test3)); // 应输出 0（空向量）
}', '无'),
	(198, 15, '选择题', '以下哪一项返回值类型与其他项不同（）
A.{x=1}
B.assert_eq!((),assert_eq!(1,1))
C.()
D.if true{1}else{1}', 'D', '解析：
A：{x=1}返回值类型是()；
B：assert_eq!()返回值类型是()；
C：返回值类型是()；
D：括号后没有分号，返回值类型不是()，而是i32。'),
	(199, 15, '简答题', '简述以下代码为什么不能通过编译。
if cond {
    x=1;
};
else { 
    x=2
};', 'else不能跟在语句后，语句后的分号会错误的终止if语句，导致else无法正确关联。', '无'),
	(200, 15, '填空题', '填空完成代码。
fn main() {
let x;
assert_eq!(   （1）   ,x=1);
assert_eq!(   （2）   ,if true {1} else {0});
assert_eq!(   （3）   ,{if true {1} else {0}});
assert_eq!(   （4）   ,{});
assert_eq!(   （5）   ,{if true {1} else {0};});
assert_eq!(   （6）   ,{if true {1;} else {0;}});
}', '(1)()；(2)1；(3)1；(4)()；(5)()；(6)()', '解析：(1)x=1返回值类型是()；
(2)右边为条件表达式,条件为true，结果为1；
(3)右边括号内为条件表达式,条件为true，结果为1；
(4)括号内无内容，返回()；
(5)右边为条件表达式,括号后有分号，返回()；
(6)右边返回值类型为()。'),
	(201, 15, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let cond= true;
    let x:i8=1;
    let y:i8=2;
    if cond {
        x
    }
    else {
        y
    }
}
问题：这段代码能否通过编译；为什么。', '不能通过编译。if表达式作为函数体的最后一个表达式，其类型为i8,但main函数的默认返回类型是()，造成类型不匹配。', '无'),
	(202, 15, '编程题', '编写一个Rust函数，生成第n个斐波那契数列。', 'fn fibonacci(n: u32) -> Option<u128> {
    match n {
        0 => Some(0),
        1 => Some(1),
        _ => {
            let mut a: u128 = 0;
            let mut b: u128 = 1;
            for _ in 2..=n {
                let next = a.checked_add(b)?;
                a = b;
                b = next;
            }
            Some(b)
        }
    }
}
fn main() {
    let n = 8;
    match fibonacci(n) {
        Some(result) => println!("Fibonacci({}) = {}", n, result),
        None => println!("数值过大"),
    }
}', '无'),
	(203, 15, '选择题', '以下代码片段中，宏调用语句的个数为？
fn main() {
    vec![1, 2, 3];
    println!("{}", "hello world");
    let v = vec![4, 5,6];
}
A.0|B.1|C.2|D.3', 'C', '解析：vec![1,2,3];与println!("{}","hello world");是带分号的宏调用语句；vec![4,5,6]是宏调用表达式，因位于let初始化位置且没有分号，不是语句。'),
	(204, 15, '简答题', '解释Rust中程序项(Item)的概念，并列举至少5种不同的程序项类型。', '在Rust中，程序项是指用于声明全局或模块级别语义实体的语言结构，它们独立于任何函数体存在，并具有稳定的作用域和可见性。程序项构成了Rust程序的基础架构单元，主要包括以下类型：函数、模块、结构体、枚举、常量、静态变量、类型别名、特征以及实现等。这些程序项的共同特点是它们在编译时就被完全确定，并且可以在模块系统中被显式地导入和导出。', '无'),
	(205, 15, '填空题', '填空完成以下代码。
__________  // 声明double函数
fn main() {
    println!("{}", double(4));
}', 'fn double(x: i32) -> i32 { x * 2 }', '解析：fn是一条程序项声明语句，在模块级别引入名为double的函数。接收一个i32参数x，返回一个i32值x*2'),
	(206, 15, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let v = {
        let mut x = 1;
        x += 2
        x
    };
    assert_eq!(v, 3);
}
问题：这段代码能否通过编译；如果不能，请纠正使其通过。', '不能通过编译。x+=2属于赋值操作，返回值为()。
纠正后：fn main() {
    let v = {
        let mut x = 1;
        x += 2;
        x
    };
    assert_eq!(v, 3);
}', '无'),
	(207, 15, '编程题', '编写一个Rust函数，实现摄氏度和华氏摄氏度的转换。', '// 摄氏度 → 华氏度
pub fn c_to_f(c: f64) -> f64 {
    c * 9.0 / 5.0 + 32.0
}
/// 华氏度 → 摄氏度
pub fn f_to_c(f: f64) -> f64 {
    (f - 32.0) * 5.0 / 9.0
}
fn main() {
    let c = 25.0;
    println!("{}°C = {}°F", c, c_to_f(c));
    let f = 55.0;
    println!("{}°F = {}°C", f, f_to_c(f));
}', '无'),
	(208, 16, '选择题', '以下关于 Rust 闭包捕获变量的说法，正确的是（ ）
选项：A. 闭包默认会以所有权转移的方式捕获变量|B. 若闭包需要修改外部变量，必须通过mut关键字声明闭包为可变闭包，且捕获方式为可变引用|C. 使用move关键字的闭包会强制以不可变引用方式捕获变量|D. 闭包捕获的变量生命周期不受闭包本身生命周期影响', 'B', 'A 错误：闭包默认会根据使用场景自动选择捕获方式（优先引用，必要时转移所有权）；C 错误：move关键字强制闭包以所有权转移方式捕获变量；D 错误：闭包捕获的引用类型变量，其生命周期受闭包生命周期约束。'),
	(209, 16, '填空题', '请补全以下代码，使程序能筛选出数组中的偶数并计算其平方和
fn main() {
    let nums = [1, 2, 3, 4, 5, 6];
    let even_square_sum: i32 = nums.iter()
        .filter(_______)
        .map(_______)
        .sum();
    println!("偶数平方和：{}", even_square_sum); // 预期输出：4+16+36=56
}', '|&&n| n % 2 == 0；|&n| n * n', '无'),
	(210, 16, '简答题', '简述 Rust 中闭包作为迭代器方法（如filter、map、fold等）参数的优势。', '匿名性：无需单独定义函数，简化代码结构；环境捕获：可直接使用外部变量，灵活处理迭代逻辑（如动态过滤条件）；类型推断：编译器自动推断参数和返回值类型，减少冗余代码；功能适配：完美匹配迭代器的链式调用风格，提升代码可读性和可维护性。', '无'),
	(211, 16, '阅读题', '读程序,写出运算过程以及输出结果
fn main() {
    let mut x = 5;
    let mut add = || {
        x += 1;
        x
    };
    add();
    let y = add();
    let move_add = move || {
        x += 1;
        x
    };
    println!("y: {}, move_add: {}", y, move_add());
}', 'y: 7, move_add: 8', '变量初始化与闭包add的定义：定义可变变量x并初始化为5。定义可变闭包add，它以可变引用的方式捕获x（因为闭包内部修改了x的值），闭包的逻辑是对x加 1 并返回x的新值。闭包add的两次调用：第一次调用add()：通过可变引用修改x，x从5变为6。第二次调用add()：再次修改x，x从6变为7，并将结果赋给y，因此y = 7。闭包move_add的定义与调用：定义闭包move_add时使用move关键字，强制闭包夺取x的所有权（此时x的当前值为7）。调用move_add()：闭包内部修改自己拥有的x（与外部原x已无关联），x从7变为8，因此返回8。'),
	(212, 16, '编程题', '设计一个函数 process_data，要求如下：
接收一个 Vec<i32> 类型的数组、三个闭包和一个初始值（i32 类型）；
三个闭包的作用分别为：
filter：接收 i32 类型参数，返回 bool，用于筛选数组元素；
transform：接收 i32 类型参数，返回 i32，用于转换筛选后的元素；
aggregate：接收两个 i32 类型参数（累计值和当前元素），返回 i32，用于聚合转换后的元素；
函数执行流程：先筛选元素 → 再转换元素 → 最后用初始值和聚合闭包计算最终结果；
返回聚合后的结果。
示例：
输入数组 vec![1, 2, 3, 4, 5]，
filter 为 “元素> 2 且为偶数”（即保留 4），
transform 为 “计算元素的平方”（即 4 → 16），
aggregate 为 “累加”，初始值为 0，
则函数返回 16（0 + 16）', 'fn process_data(
    numbers: Vec<i32>,
    filter: impl Fn(i32) -> bool,
    transform: impl Fn(i32) -> i32,
    aggregate: impl Fn(i32, i32) -> i32,
    initial: i32,
) -> i32 {
    numbers
        .into_iter()
        .filter(|&n| filter(n))
        .map(|n| transform(n))
        .fold(initial, |acc, val| aggregate(acc, val))
}
// 示例调用
fn main() {
    let data = vec![1, 2, 3, 4, 5];
    let result = process_data(
        data,
        |n| n > 2 && n % 2 == 0,  // 筛选：>2的偶数
        |n| n * n,                 // 转换：计算平方
        |acc, val| acc + val,      // 聚合：累加
        0,                         // 初始值
    );
    println!("结果: {}", result);  // 输出：16
}', '无'),
	(213, 16, '选择题', '关于闭包捕获变量，以下说法正确的是：
选项：A. 默认情况下，闭包优先通过可变引用捕获变量|B. move关键字会强制闭包通过引用捕获变量|C. 当闭包需要修改外部变量时，必须使用mut声明闭包|D. 闭包无法捕获环境中的所有权类型', 'C', '解析：A：默认优先通过不可变引用捕获；B：move强制获取所有权；D：可通过move捕获所有权类型。'),
	(214, 16, '选择题', '在Rust中，以下哪种函数定义方式语法正确且能成功返回闭包？
选项：A. fn make_adder() -> dyn Fn(i32) -> i32 { |x| x + 1 }|B. fn make_adder() -> impl Fn(i32) -> i32 { |x| x + 1 }|C. fn make_adder() -> Fn(i32) -> i32 { |x| x + 1 }|D. fn make_adder() -> Box<Fn(i32) -> i32> { |x| x + 1 }', 'B', '解析：A：dyn Fn(...)是动态大小类型，必须用Box包装，如Box<dyn Fn(...)>；C：Fn(i32) -> i32 是trait名称，不能直接作为返回类型，需配合impl或dyn；D：返回类型应为Box<dyn Fn(...)>，且闭包需要用Box::new包装。'),
	(215, 16, '简答题', '闭包是什么？和普通函数的区别是什么？', '闭包是一种可以捕获其所在环境变量的匿名函数，它能够访问定义时作用域内的变量，这是它与普通函数最本质的区别。普通函数只能通过参数显式接收输入，而闭包除了参数外，还能隐式捕获外部变量，这种捕获可以是不可变引用（Fn）、可变引用（FnMut）或所有权转移（FnOnce）。此外，闭包的类型是唯一的、无法显式命名的，每个闭包都有自己独特的类型，而普通函数则具有固定的函数指针类型，这也是它们在Rust类型系统中的一个重要差异。', '无'),
	(217, 16, '阅读题', '读以下程序，分析闭包行为并给出输出结果。
fn main() {
    let vals = vec![10, 20, 30];
    let multiplier = 2;
    let result: Vec<_> = vals.iter()
        .map(|x| x * multiplier)
        .collect();
    println!("{:?}", result);
}', '[20, 40, 60]', '解析：闭包|x| x * multiplier捕获了外部变量multiplier，这里采用的是不可变引用的捕获方式，所以只读取multiplier的值而没有修改它。Rust编译器会自动为这个闭包实现Fn trait，map方法对向量中的每个元素应用这个闭包，将每个元素乘以2。'),
	(218, 16, '编程题', '创建生成不同运算闭包的函数，实现加减乘除功能，并进行验证。', 'fn make_math(op: char) -> impl Fn(i32,i32)->i32{ 
    match op {
        ''+'' => |a, b| a + b,
        ''-'' => |a, b| a - b,
        ''*'' => |a, b| a * b,
        ''/'' => |a, b| a / b,
        _ => panic!("Unsupported operation"),
    }
}
fn main() {
    let adder = make_math(''+'');
    assert_eq!(adder(3, 5), 8);
    let subtractor = make_math(''-'');
    assert_eq!(subtractor(10, 4), 6);
    let multiplier = make_math(''*'');
    assert_eq!(multiplier(6, 7), 42);
    let divider = make_math(''/'');
    assert_eq!(divider(20, 4), 5);
}', '无'),
	(219, 16, '选择题', '关于闭包捕获变量，以下说法正确的是（）
选项：A.闭包捕获变量时默认使用引用捕获|B.move 关键字会强制闭包复制所有捕获变量|C.闭包若修改外部变量，必须通过所有权转移实现|D.闭包无法同时捕获可变引用和不可变引用', 'A', '解析：默认按引用捕获变量；move 强制转移所有权（不一定是复制）；修改变量只需可变引用捕获；闭包无法同时存在可变和不可变引用（违反借用规则）。'),
	(220, 16, '选择题', '以下代码的输出是（）
 fn main() {
       let x = 10;
       let c = || x * 2;
       println!("{}", c());
   }
选项：A.20|B.编译错误（未使用move）|C.运行时错误|D.10', 'A', '解析：闭包通过不可变引用捕获 x，计算 x*2 后输出 20。未修改变量，无需 move。'),
	(221, 16, '选择题', '关于闭包捕获变量方式，以下说法错误的是（）
let a = 1;
let move_closure = move || println!("{}", a);
let ref_closure = || println!("{}", a);
move_closure();
ref_closure();
选项：A. move_closure会转移a的所有权到闭包中|B. ref_closure通过不可变引用捕获a|C. 修改a的值会影响ref_closure的输出|D. 执行move_closure后，外部的a仍然可用', 'D', '解析：move关键字会将变量所有权转移到闭包中，执行move_closure后外部的a不可再用。C正确因为ref_closure持有a的不可变引用，修改a会影响输出。'),
	(222, 16, '选择题', '关于闭包作为返回值，以下正确的是（）
fn factory() -> impl Fn(i32) -> i32 {
    let num = 5;
    |x| x + num
}
选项：A. 闭包通过不可变引用捕获num|B. 闭包通过可变引用捕获num|C. 闭包转移num的所有权|D. 编译错误', 'A', '解析：工厂函数返回的闭包会持有num的不可变引用，因为num的生命周期与闭包一致。'),
	(223, 16, '简答题', '解释 move 关键字在闭包中的作用，并举例说明其必要性。', 'move 强制闭包获取捕获变量的所有权。必要场景：闭包生命周期长于捕获变量（如跨线程）
示例：
 let s = String::from("hello");
 std::thread::spawn(move || println!("{}", s)); // 所有权转移至新线程', '无'),
	(224, 16, '简答题', '闭包实现 Fn、FnMut、FnOnce 的区别是什么？', 'Fn：不可变借用捕获，可多次调用；FnMut：可变借用捕获，可多次调用；FnOnce：所有权捕获，只能调用一次。', '无'),
	(225, 16, '填空题', '填空完成代码。
fn main() {
let mut count = 0;
let inc = ____（1）____; // 填空使闭包能修改count
(0..5).for_each(inc);
assert_eq!(count, 5);
}', '|_| count += 1', '解析：需要使用可变引用捕获count，通过模式匹配忽略迭代项。'),
	(226, 16, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let mut s = String::new();
    let c = {
        let s = String::from("hello");
        move || {
            s.push_str(" world");
            println!("{}", s);
        }
    };
    c();
    println!("{:?}", s);
}
问题：分析以下程序输出', '"hello world"\n""', '解析：move闭包转移了内部s的所有权，外部的s被移动后变为空字符串。'),
	(227, 16, '阅读题', '阅读以下程序，回答问题。
fn main() {
let a = 1;
let mut b = 2;
let c1 = || {
     let _ = &a;
     b += 1;
};
let c2 = move || println!("{} {}", a, b);
}
问题：分析闭包捕获方式', 'c1通过不可变引用捕获a，通过可变引用捕获b；c2通过所有权转移捕获a和b', '解析：默认捕获规则遵循最少权限原则，move强制转移所有权。'),
	(228, 16, '编程题', '编程题目：实现一个命令处理器，接收闭包作为命令执行
要求：
（1）定义枚举Command表示不同操作
（2）实现执行器结构体CommandExecutor
（3）使用闭包存储命令的具体操作
（4）添加move关键字确保闭包拥有数据所有权
部分代码：
enum Command {
    Print(String),
    Increment(i32),
}
struct CommandExecutor {
    commands: Vec<Box<dyn Fn()>>, // 使用 trait 对象存储闭包
}
impl CommandExecutor {
    fn new() -> Self {
        CommandExecutor { commands: Vec::new() }
    }
    fn add_command(&mut self, cmd: Command) {
        let executor: Box<dyn Fn()> = match cmd {
            // 两个分支都返回 Box<dyn Fn()> 类型
    // ①字符串所有权转移
              // ②数值拷贝（i32实现Copy trait）
        };
        self.commands.push(executor);
    }
    fn run_all(&self) {
        for cmd in &self.commands {
            //执行闭包
        }
    }
}
fn main() {
    let mut executor = CommandExecutor::new();
    executor.add_command(Command::Print(String::from("test")));
    executor.add_command(Command::Increment(5));
    executor.run_all();
}', 'enum Command {
    Print(String),
    Increment(i32),
}
struct CommandExecutor {
    commands: Vec<Box<dyn Fn()>>, // 使用 trait 对象存储闭包
}
impl CommandExecutor {
    fn new() -> Self {
        CommandExecutor { commands: Vec::new() }
    }
    fn add_command(&mut self, cmd: Command) {
        let executor: Box<dyn Fn()> = match cmd {
            // 两个分支都返回 Box<dyn Fn()> 类型
    // 字符串所有权转移
            Command::Print(s) => Box::new(move || println!("{}", s)),
    // 数值拷贝（i32实现Copy trait）
            Command::Increment(n) => Box::new(move || {
                let mut num = n;
                num += 1;
                println!("{}", num);
            }),
        };
        self.commands.push(executor);
    }
    fn run_all(&self) {
        for cmd in &self.commands {
            cmd();
        }
    }
}
fn main() {
    let mut executor = CommandExecutor::new();
    executor.add_command(Command::Print(String::from("test")));
    executor.add_command(Command::Increment(5));
    executor.run_all();
}', '最后输出：test\n6'),
	(229, 16, '选择题', '下列哪项最能描述为什么Rust会推断闭包参数/返回值类型，但不会推断顶层函数的参数/返回值类型（）
选项：A.由于向后兼容性需要与旧版Rust兼容|B.顶层函数可以是库外部接口的一部分，而闭包不能直接暴露|C.由于停机问题，从数学上讲，Rust推断顶层函数类型是不可能的|D.任何可分配给变量的东西都可以推断类型，而顶层函数不能分配给变量', 'B', '解析：A：Rust类型推断规则与版本无关；B：类型推断是编译时行为，不涉及运行时不可判定问题；C：Rust强调显式接口，而闭包属于实现细节；D：Rust函数可绑定到变量，此说法错误。'),
	(230, 16, '简答题', '简述闭包的三种Fn特征，并分别说明每种特征适用于什么情况。', 'FnOnce闭包会获取变量的所有权，只能调用一次，当闭包需要转移所有权时适用；FnMut闭包通过可变引用捕获变量，可以修改环境，可以多次调用，但调用时要求闭包本身是mut的，需要多次调用且可能修改外部状态时适用；Fn闭包通过不可变引用捕获变量，不会修改环境，可以多次调用，且不要求闭包本身是mut的，无副作用的闭包，如纯计算或只读访问外部变量时适用。', '无'),
	(231, 16, '填空题', 'pub fn sort_by_key<K, F>(&mut self, f: F)
where 
F:（1）,//补全闭包trait约束
K: Ord,
{…}
#[derive(Debug)]
struct Person {
    name: String,
    age: u32,
}
fn main() {
    let mut people = [
        Person { name: "Alice".to_string(), age: 30 },
        Person { name: "Bob".to_string(), age: 25 },
        Person { name: "Charlie".to_string(), age: 35 },
    ];
    people.sort_by_key(（2）);//根据年龄排序，使用闭包提取字段
    println!("{:?}", people);
}', '（1）FnMut(&T) -> K；（2）|p|p.age', '解析：(1) 处约束补全：sort_by_key方法需要一个闭包参数F ，这个闭包接受一个对元素的引用并返回一个可排序的键K，正确的约束是FnMut(&T) -> K ，表示F是一个可变闭包，接受&T类型参数并返回K，使用FnMut而不是Fn是因为排序过程中可能需要多次调用闭包；(2) 处参数补全：需要提供一个闭包来提取排序用的键，题目要求根据年龄排序，所以闭包应该返回Person的age字段，正确的闭包是|p| p.age，它会提取每个人的年龄作为排序键。'),
	(232, 16, '阅读题', '阅读以下程序，回答问题。
fn factory() -> Fn(i32) -> i32 {
    let num = 5;
    |x| x + num
}
let f = factory();
let answer = f(1);
assert_eq!(6, answer);
问题：这段代码能否通过编译，如果不能，请说明原因，并给出解决方法。', '不能。Rust 要求函数的参数和返回类型，必须有固定的内存大小，无法知道闭包的具体类型，所以无法确定大小。', '解决方法：用Box的方式，如fn factory() -> Box<dyn Fn(i32) -> i32> { Box::new(|x| x + 5) }。'),
	(233, 16, '编程题', '编写一个Rust函数，使用闭包对整数数组中的元素求和。', 'fn accumulate_array<F>(array: &[i32], initial: i32, accumulator: F) -> i32
where
    F: Fn(i32, i32) -> i32,
{
    let mut result = initial;
    for &item in array {
        result = accumulator(result, item);
    }
    result
}
fn main() {
    let numbers = [1, 2, 3, 4, 5];
    let sum = accumulate_array(&numbers, 0, |acc, x| acc + x);
    println!("数组总和: {}", sum); // 输出：15
}', '无'),
	(234, 17, '选择题', '关于Rust中嵌套函数与变量遮蔽的特性，以下说法正确的是？（）
选项：A.嵌套函数可以在其外部函数的作用域之外被调用|B.嵌套函数中定义的变量不能与外部函数的变量同名|C.嵌套函数中若定义了与外部变量同名的变量，会遮蔽外部变量，且外部变量在嵌套函数内不可见|D.变量遮蔽会修改外部变量的值', 'C', '解析：A：嵌套函数只能在其外部函数的作用域内被调用，外部不可见；B：嵌套函数中可以定义与外部变量同名的变量，这正是遮蔽机制的体现；C：嵌套函数中的同名变量会遮蔽外部变量，在嵌套函数内部只能访问内部变量（外部变量被暂时"隐藏"）；D：遮蔽是创建了新的同名变量，不会修改外部变量的值，外部变量在遮蔽范围外仍保持原值。'),
	(235, 17, '简答题', '简述你对函数签名中的生命周期参数的理解', 'Rust编译器通过分析变量的生命周期来实现安全的内存管理，避免悬垂指针的产生。借用的出现让生命周期的分析变得复杂。Rust编译器中的借用检查器专门来检查借用相关的变量生命周期。为控制借用检查的设计和分析的复杂度，Rust的借用检查器不进行跨函数的借用检查，而以函数为粒度进行借用检查。当程序中出现跨函数的借用时，在一些情况下需要显示标注生命周期参数来帮助Rust借用检查器获得上下文借用信息。', '无'),
	(236, 17, '填空题', '填空完成代码
enum Shape {
    Circle(f64),  //半径
    Rectangle(f64,f64),  //长、宽
}
fn calculate_area(shape:Shape) -> f64 {
    match shape {
        （1） => 3.14 * r * r,  //补全空白部分
        （2） => length * width,  //补全空白部分
    }
}
fn main() {
    let circle = Shape::Circle(5.0);
    let rectangle = Shape::Rectangle(4.0,6.0);
    println!("圆形面积:{:.2}",calculate_area(circle));  //输出：78.50
    println!("矩形面积:{:.2}",calculate_area(rectangle));  //输出：24.00
}', '（1）Shape::Circle(r)；（2）Shape::Rectangle(length,width)', '解析：函数参数接收Shape枚举类型，通过match表达式对枚举变体进行模式匹配，函数传入了一个枚举类型的参数，第一空解构出半径r并计算圆形面积，第二空解构出长和宽并计算矩形面积。'),
	(237, 17, '阅读题', '阅读以下程序，回答问题。
fn calculate_total(price:i32,quantity:i32) -> i32 {
    if quantity <= 0 {
        return 0
    }
    price * quantity;
}
fn main() {
    let total = calculate_total(10,5);
    println!("总价:{}",total);
}
问题：(1)上述代码能否正常编译运行？
(2)如果不能，错误出现在哪个语句？原因是什么？', '（1）不能正常编译运行。（2）错误出现在price * quantity;语句。原因是该表达式后加了分号，被当作语句处理，导致函数在该分支没有返回值，违反了函数签名中返回i32类型的要求。', '解析：Rust中函数返回值有两种方式：return语句显式返回和最后一个表达式隐式返回。当表达式后添加分号时，它会变成语句，不再返回值（默认返回()）。在上述代码中，price * quantity;是一个语句，导致函数在quantity > 0的分支没有有效返回值，与函数声明的返回类型i32冲突。解决方法：去掉price * quantity;后的分号，使其作为表达式成为函数的返回值。'),
	(238, 17, '编程题', '编写一个Rust函数，实现以下功能：
（1）函数名为array_stats，接收一个整数数组的不可变引用作为参数。
（2）函数内部定义一个嵌套函数get_first，用于返回数组的第一个元素（若数组为空则返回None）。
（3）计算数组所有元素的总和，并通过嵌套函数获取第一个元素。
（4）最终返回一个元组，包含总和和第一个元素（Option<i32>类型）。', 'fn array_stats(arr:&[i32]) -> (i32,Option<i32>) {
    //嵌套函数：获取第一个元素
    fn get_first(arr:&[i32]) -> Option<i32> {
        if arr.is_empty() {
            None //数组为空时返回None
        } else {
            Some(arr[0]) //否则返回第一个元素
        }
    }
    // 计算总和（空数组总和为0）
    let mut sum = 0;
    for &num in arr {
        sum += num;
    }
    //调用嵌套函数获取第一个元素
    let first = get_first(arr);
    (sum,first) //返回总和与第一个元素组成的元组
}
fn main() {
    let numbers = [2,4,6,8];
    let (total, first) = array_stats(&numbers);
    println!("总和:{},第一个元素:{:?}",total,first);
    //输出：总和:20,第一个元素:Some(2)
    let empty_arr:[i32;0] = [];
    let (empty_total,empty_first) = array_stats(&empty_arr);
    println!("空数组总和:{},空数组第一个元素:{:?}",empty_total,empty_first);
    // 输出：空数组总和:0,空数组第一个元素:None
}', '无'),
	(239, 17, '选择题', '以下关于rust说法正确的是（）
选项：A.函数的函数名、参数列表和返回值类型构成了该函数的函数签名|B.Rust中的函数需要独立的函数声明才可以被调用|C.嵌套函数可以访问外层函数的局部变量|D.函数中对按值传递参数值的修改会影响调用者位置实参的值', 'A', '解析：A：正确；B：Rust不支持函数的声明，Rust中的函数可以在其定义所属模块的任意位置被调用。开发者也可以通过设置模块的可见性，以及对模块的引用，控制函数在其他模块中的可见性。这样，Rust可以避免函数定义和声明不一致的情况，从而提高了代码的可读性和可维护性；C：Rust的嵌套函数不能捕获外层环境，不可以访问外层函数的局部变量；D：函数中对按值传递参数值的修改不会影响调用者位置实参的值。若类型实现 Copy trait，实参值被浅拷贝，函数内修改不影响原值。若类型未实现 Copy trait，所有权被移动，但函数内修改仍不影响原值，因为原变量已不可用。'),
	(240, 17, '选择题', '关于函数返回语句，以下说法错误的是（）
选项：A.函数体以没有尾随着分号的表达式结尾，那么这个表达式就是函数的返回值|B.若函数声明返回 i32，则 用return;可以提前返回|C.使用return语句，return x; 会立即退出函数并返回 x|D.函数签名中省略返回值类型，默认返回值类型是 ()', 'B', '解析：return; 实际返回 ()（单元类型），与声明的 i32 类型冲突，会导致编译错误。'),
	(241, 17, '填空题', '填空完成代码。
//统计字符串中字符在 a-e 范围内的个数
fn count_chars(s: &str) -> i32 {
    let mut sum = 0;//计数
    fn counter(c: char, count: （1）) {
        match c {
            ''a'' | ''b'' | ''c'' | ''d'' | ''e'' => （2）,
            _ => (),
        }
    }
    for c in s.to_lowercase().chars() {
        //调用嵌套函数
 （3）
    }
    sum
}
fn main() {
    println!("{}", count_chars("hancbdieljhbtg"));
}', '(1)&mut i32；(2)*count += 1；（3）counter(c, &mut sum)', '解析：(1)需要可变引用参数来修改外部变量；(2)解引用操作（*）访问引用指向的值,当匹配到 a-e 字符时，增加计数器；（3）创建 sum 的可变引用,将当前字符和计数器引用传递给嵌套函数。'),
	(242, 17, '阅读题', '阅读以下程序，回答问题。
fn function(x: &i32, y: &mut i32) -> i32 {
    fn calculate(n: i32) -> i32 {
        n * 2  //将数翻倍
    }
    
    {
        fn calculate(m: i32) -> i32 {
            m * m  // 计算平方
        }
        
        let result = calculate(*x); 
        *y = result;
        result
    }
}
fn main() {
    let num = 3;
    let mut output = 0;
    let result = function(&num, &mut output);
    
    println!("num: {}  output: {}  result: {}", num, output, result);     
}
问题：阅读以上程序，回答输出结果，并简要分析。', 'num: 3  output: 9  result: 9', '简要分析：x是不可变引用&i32，因此num为3。内层块作用域{ ... }中的calculate函数遮蔽了外层作用域的同名函数，当调用calculate(*x)时，使用的是内层块作用域中的平方计算函数m * m,返回9赋值给result。*y = result将解引用后的可变引用指向的值修改为 9，因此output被修改为 9。'),
	(243, 17, '编程题', '根据以下要求设计一个rust程序：
（1）实现一个函数 calculate，接收一个整数数组切片 &[i32]，返回新的 Vec<i32>。
（2）定义嵌套函数 transform（按值接收单个整数参数）：使用模式匹配判断整数奇偶性，若为奇数，当前值加2；若为偶数，当前值减1。
（3）对数组每个元素应用转换函数，返回新数组（不修改原数组）', 'fn calculate(data: &[i32]) -> Vec<i32> {
    // 嵌套函数定义：按值接收单个整数参数
    fn transform(x: i32) -> i32 {
        // 使用模式匹配判断整数奇偶性
        match x % 2 {
            0 => {
                // 偶数：当前值减1
                x - 1
            }
            _ => {
                // 奇数：当前值加2
                x + 2
            }
        }
    }
    // 对每个元素应用转换函数，返回新数组
    // 使用迭代器map方法避免修改原数组
    data.iter().map(|&x| transform(x)).collect()
}
fn main() {
    // 测试示例
    let input = [1, 2, 3, 4, 5];
    println!("输入数组: {:?}", input);
    let output = calculate(&input);
    println!("处理结果: {:?}", output);
    // 验证输出
    assert_eq!(output, vec![3, 1, 5, 3, 7]); 
    // 验证原数组未被修改
    assert_eq!(input, [1, 2, 3, 4, 5]);
}', '无'),
	(244, 17, '选择题', '在Rust中，以下哪项描述是正确的？（）
选项：A Rust支持独立的函数声明。|B 函数签名必须显式包含return关键字。|C 函数定义由函数签名和函数体组成，且不支持单独的函数声明。|D 函数名必须使用驼峰命名法。', 'C', '解析：根据表格，Rust不支持函数声明，只有函数定义（包含函数签名和函数体）。函数名需使用蛇形命名法（snake_case），而非驼峰命名法。'),
	(245, 17, '选择题', '当Rust函数按值传递参数时，会发生什么？（）
选项：A 始终创建实参的深拷贝。|B 对实参进行浅拷贝或移动所有权。|C 自动生成实参的不可变引用。|D 要求实参必须实现Copy trait。', 'B', '解析：按值传递时，Rust根据类型决定是浅拷贝（如实现Copy trait的类型）还是移动所有权（如String类型）。'),
	(246, 17, '阅读题', '以下Rust代码中，是否编译通过，若通过给出结果，若不通过，给出原因和解决方法。
fn process(n: i32) {
    if n > 10 {
        return n * 2;
    }
    n + 5
}
fn main() {
    let result = process(8);
    println!("{:?}", result);
}', '无法编译通过', '原因是函数process的签名未指定返回值类型，默认返回单元类型()，但函数体中却返回了i32类型的值，导致类型不匹配。应当明确返回i32类型，修复为fn process(n: i32) -> i32，则函数能正常工作：本程序会输出13。'),
	(247, 17, '填空题', '填空
fn main() {
    let s1 = String::from("hello");
    take_ownership(s1);   
    // 不可变引用
    let s2 = "rust";
    let len = calculate_length(（1）);
    println!("''{}'' 长度: {}", s2, len); 
    // 可变引用
    let mut s3 = String::from("hello");
    modify_string(（2）);
println!("修改后: {}", s3); }
fn take_ownership(s: String) { 
    println!("获取所有权: {}", s);
}
fn calculate_length(s: &str) -> usize {
    s.len() 
}
fn modify_string(s: &mut String) { 
    s.push_str(" world!");
}
问：s1后续能够使用吗（3）（是/否）。', '（1）&s2；（2）&mut s3；（3）否', '解析：（1）处应填&s2，因为calculate_length函数需要&str类型的不可变引用参数，&s2能正确传递s2的不可变引用；（2）处应填&mut s3，由于modify_string函数要求&mut String类型的可变引用参数，&mut s3可提供s3的可变引用以允许修改；（3）的答案为否，因为s1的所有权已通过take_ownership(s1)转移，后续无法再使用s1。'),
	(300, 20, '阅读题', '阅读下面代码，回答问题。
#[derive(Copy, Clone, Debug)]
struct Point<T> {
x: T,
y: T,
}
fn main() {
let p1 = Point { x: 1, y: 2 };
let p2 = p1; 
println!("p1: {:?}, p2: {:?}", p1, p2);
}
问题：程序输出什么？若移除#[derive(Copy)]，会发生什么？', '输出：p1:Point{x:1,y:2},p2:Point{x:1,y:2}', '移除后，p1所有权移动到p2，后续使用p1报错。泛型T允许字段类型原因：derive(Copy,Clone)使结构体实现Copy，赋值时复制而非移动所有权。'),
	(248, 17, '编程题', '设计一个 Rust 程序，要求：
1.定义一个枚举 Shape，包含三个变体：Circle(f64)（半径）、Rectangle(f64, f64)（长和宽）、Triangle(f64, f64, f64)（三条边长）
2.实现一个函数 print_shape_info，接收 Shape 类型参数，使用模式匹配：
对于圆形，打印半径值
对于矩形，打印长和宽
对于三角形，只打印 "这是一个三角形"（忽略具体边长，使用通配符）
4.在 main 函数中创建三个不同的形状实例并调用 print_shape_info 函数', '// 定义形状枚举
enum Shape {
    Circle(f64),
    Rectangle(f64, f64), 
    Triangle(f64, f64, f64), 
}
fn print_shape_info(shape: Shape) {
    match shape {
        Shape::Circle(radius) => {
            println!("圆形：半径 = {:.2}", radius);
        }
        Shape::Rectangle(length, width) => {
            println!("矩形：长 = {:.2}, 宽 = {:.2}", length, width);
        }
        Shape::Triangle(_, _, _) => {
            println!("这是一个三角形");
        }
    }
}
fn main() {
    let circle = Shape::Circle(5.0);
    let rectangle = Shape::Rectangle(10.0, 6.0);
    let triangle = Shape::Triangle(3.0, 4.0, 5.0);
    print_shape_info(circle);
    print_shape_info(rectangle);
    print_shape_info(triangle);
}', '无'),
	(249, 17, '选择题', '关于 Rust 函数签名，以下描述正确的是？（ ）
选项：A) 函数签名可以省略参数类型声明|B) 必须显式声明返回值类型，若无返回值需写 -> ()|C) 函数签名由 fn关键字、函数名、参数列表和返回类型组成|D) 参数列表中的参数必须用 mut显式标记可变性', 'C', '解析：Rust 函数签名必须包含参数类型，无返回值时可省略 -> ()。参数可变性由调用方决定，无需在签名中声明 mut（函数内可变性由 mut关键字控制）。'),
	(250, 17, '选择题', '当 Rust 函数接收可变引用 &mut T时，意味着：（ ）
选项：A) 调用方保留所有权且允许函数修改数据|B) 函数获得该值的所有权|C) 函数内可克隆该值|D) 要求调用方放弃所有权', 'A', '解析：可变引用允许函数修改原始数据而不获取所有权，遵循「借用规则」。'),
	(251, 17, '阅读题', '以下代码能否编译？若不能，请说明原因：
fn main() {
    let s = String::from("test");
    print_length(s);
    println!("{}", s); // 此行是否有效？
}
fn print_length(s: String) {
    println!("Length: {}", s.len());
}', '无法编译', '原因：s所有权在 print_length(s)时转移至函数内，后续 println!("{}", s)尝试使用已移动的值，违反所有权规则。修复方案：改用引用传递 &s或克隆数据。'),
	(252, 17, '填空题', '填空
fn main() {
    let mut count = 0;
    // (1) 填空：传递可变引用使函数能修改 count
    increment(_____);
    println!("Count: {}", count); // 应输出 5
    let data = vec![1, 2, 3, 4, 5];
    // (2) 填空：传递不可变引用读取数据
    let sum = calculate_sum(_____);
    println!("Sum: {}", sum);
}
fn increment(n: &mut i32) {
    *n += 5;
}
fn calculate_sum(v: &[i32]) -> i32 {
    v.iter().sum()
}', '(1) &mut count；(2) &data', 'increment需可变引用才能修改外部变量，故填 &mut count；calculate_sum只需读取数据，故填 &data（自动强制转换为切片 &[i32]）。'),
	(253, 17, '编程题', '设计程序
要求：
定义结构体 User，包含字段：name: String（不可变）, email: String（不可变）, login_count: u32（可变）
实现函数 update_login_count：接收 User的可变引用，增加登录次数
实现函数 print_user：接收 User的不可变引用，打印所有字段
在 main中创建 User实例，调用上述函数', '// 定义结构体
struct User {
    name: String,
    email: String,
    login_count: u32,
}
// 更新登录次数
fn update_login_count(user: &mut User) {
    user.login_count += 1;
}
// 打印用户信息
fn print_user(user: &User) {
    println!(
        "Name: {}\nEmail: {}\nLogins: {}",
        user.name, user.email, user.login_count
    );
}
fn main() {
    // 创建可变的 User 实例
    let mut user = User {
        name: String::from("Alice"),
        email: String::from("alice@example.com"),
        login_count: 0,
    };
    print_user(&user);          // 不可变引用读取
    update_login_count(&mut user); // 可变引用修改
    update_login_count(&mut user);
    println!("After updates:");
    print_user(&user);          // 最终登录次数应为 2
}', '无'),
	(254, 17, '选择题', '以下哪种情况不会发生所有权转移？
选项：A 函数按值传递String类型参数|B 函数返回String类型变量|C 函数通过不可变引用传递String|D 函数将参数赋值给另一个变量', 'C', '解析：不可变引用不会发生所有权转移，其他选项均可能导致转移或移动。'),
	(255, 17, '简答题', '简述 Rust 中的函数参数传递方式有哪几种？它们对所有权的影响分别是什么？', 'Rust 有三种常见参数传递方式：按值传递（发生所有权转移）、不可变引用传递（借用，不发生所有权转移）、可变引用传递（可修改原值，仍不发生所有权转移）。', '无'),
	(256, 17, '填空题', '补全以下代码，使嵌套函数inner打印外部函数参数x的两倍，并遮蔽外部变量y。
fn outer(x:i32){
let y=10;
{
_____//遮蔽外部y
println!("Innery:{},x*2:{}",y,_____);
}
}
fn main(){
outer(5);//应打印:Innery:20,x*2:10
}', 'let y=20;、x*2', '解析：嵌套函数可以访问外部函数的x，计算x*2并打印。y被内部作用域遮蔽为20。'),
	(257, 17, '阅读题', '程序输出什么？取消注释的println!("{}",s);会报错吗？为什么？
fn process(s:String)->String{
    s+"world"
}
fn main(){
    let s=String::from("hello");
    let result=process(s);
    println!("{}",result);
    //println!("{}",s);
}', '输出：helloworld', '原因：process函数按值传递参数s，String类型是非Copy的，所有权从main的s转移到process函数的s。process返回一个新的String，其所有权转移给result。取消注释的println!("{}",s);会报错，因为s的所有权已移动到process，在main中不再有效。'),
	(258, 17, '编程题', '设计一个函数，使用生命周期参数返回两个引用中较短的一个，并处理所有权.', 'fn short <''a> (s1:&''a str,s2:&''a str)->&''a str{
    if s1.len()<s2.len(){s1}
    else {s2}
}
fn main(){
    let s1=String::from("hi");
    let s2=String::from("hello");
    let result=short (&s1,&s2);
    println!("Shortest string:{}",result);//应打印:hi
}', '无'),
	(259, 18, '选择题', '在Rust中，关于函数指针的说法，正确的是
选项：A. 函数指针不能指向任何函数|B. 函数指针可以像普通函数一样被调用|C. 函数指针无法作为函数参数传递|D. 函数指针的类型与它所指向的函数的参数和返回值类型无关', 'B', '解析：A：函数指针可以指向特定签名的函数，并非不能指向任何函数，因此A错误；B：函数指针存储了函数的地址，可以像普通函数一样通过指针调用该函数，该说法正确；C：函数指针可以作为函数参数传递，这在很多场景下很有用，比如回调函数，因此C错误；D：函数指针的类型由它所指向的函数的参数类型和返回值类型共同决定，不同签名的函数对应不同的函数指针类型，因此D错误。'),
	(260, 18, '简答题', '简述在Rust中函数指针和普通函数的联系与区别。', '联系：函数指针可以指向普通函数，并且通过函数指针可以调用对应的普通函数，它们在调用方式上有相似之处。区别：普通函数是具体的函数实现，有固定的函数名和功能；而函数指针是一种指针类型，它存储的是函数的地址，本身不包含函数实现，它可以指向不同的但签名相同的普通函数，具有动态指向的特性。例如，对于函数fn add(a: i32, b: i32) -> i32 { a + b }，add是普通函数，而let ptr: fn(i32, i32) -> i32 = add;中ptr是指向add函数的函数指针。', '无'),
	(261, 18, '填空题', '填空完成代码。
fn add (a: i32, b: i32) -> i32 {
a + b
}
fn main () {
let func_ptr: (1) = add;
let result = func_ptr (3, 5);
assert_eq!(result, (2));
}', '(1) fn(i32, i32) -> i32；(2) 8', '解析：函数指针的类型需要与它所指向的函数的签名一致，add函数的参数是两个i32类型，返回值是i32类型，所以函数指针类型应为fn(i32, i32) -> i32，故 (1) 处填此类型。调用func_ptr(3, 5)实际是调用add函数，3 + 5 = 8，断言要求结果为8，所以(2)处填8。'),
	(262, 18, '阅读题', '阅读以下程序，回答问题。
fn add(a: i32, b: i32) -> i32 {
    a + b
}
fn multiply(a: i32, b: i32) -> i32 {
    a * b
}
struct Calculator {
    op: fn(i32, i32) -> i32,
    factor: i32,
}
impl Calculator {
    fn compute(&self, x: i32, y: i32) -> i32 {
        (self.op)(x, y) * self.factor
    }
}
fn main() {
    let calc1 = Calculator { op: add, factor: 2 };
    let calc2 = Calculator { op: multiply, factor: 3 };
    let res1 = calc1.compute(4, 5);
    let res2 = calc2.compute(2, 3);
    println!("res1: {:?}, res2: {:?}", res1, res2);
}
问题：(1) 程序运行后，变量res1和res2的值分别是多少？(2) 结构体Calculator中字段op的类型是什么？其作用是什么？', '(1) res1: 18；res2: 18；(2) 字段op的类型是fn(i32, i32) -> i32（函数指针类型），作用是存储一个接收两个i32参数并返回i32的函数的地址，使结构体可以动态绑定不同的运算逻辑（如加法、乘法），实现 “行为参数化”。', '解析：calc1绑定了add函数，compute方法先执行4 + 5 = 9，再乘以factor（2），结果为 18。calc2 绑定了 multiply 函数，先执行 2 * 3 = 6，再乘以 factor（3），结果为18。函数指针op允许结构体在不修改自身代码的情况下切换运算逻辑，体现了函数指针作为 “行为载体” 的灵活性。'),
	(263, 18, '编程题', '编写一个Rust函数，要求如下：①定义两个函数inc（接收 i32 并返回 i32 + 1）和dec（接收 i32 并返回 i32 - 1）。②定义一个高阶函数 get_operation，该函数接收一个bool类型参数is_increment，若is_increment为true，返回inc函数的指针，若为false，返回dec函数的指针。③在主函数中调用get_operation分别获取两个函数指针，用它们处理同一个输入值（如 5），并通过断言验证结果（inc(5) 应返回 6，dec(5) 应返回 4）。', '// 定义基础函数
fn inc(n: i32) -> i32 {
    n + 1
}
fn dec(n: i32) -> i32 {
    n - 1
}
// 高阶函数：根据条件返回不同函数指针
fn get_operation(is_increment: bool) -> fn(i32) -> i32 {
    if is_increment {
        inc  // 返回inc函数的指针
    } else {
        dec  // 返回dec函数的指针
    }
}
fn main() {
let num = 5;
    // 获取函数指针并调用
    let op1 = get_operation(true);
    let result1 = op1(num);
    let op2 = get_operation(false);
    let result2 = op2(num);
    // 验证结果
    assert_eq!(result1, 6, "递增运算错误");
    assert_eq!(result2, 4, "递减运算错误");
    println!("验证通过：inc(5)={}, dec(5)={}", result1, result2);
}', '无'),
	(264, 19, '选择题', '在Rust中，模块的主要作用是什么？
选项：A.用于实现多线程编程|B.用于组织代码和封装实现细节|C.用于自动内存管理|D.用于定义宏', 'B', '解析：A：错误，多线程编程使用std::thread等工具；B：正确，模块的核心作用是组织代码、控制作用域和封装实现；C：错误，内存管理由所有权系统处理；D：错误，宏使用macro_rules!定义。'),
	(265, 19, '选择题', 'Rust中内联模块的声明方式是？
选项：A.file_module.rs|B.#[path="mod.rs"] mod my_mod;|C.mod my_mod { ... }|D.use crate::my_mod;', 'C', '解析：A.错误，文件模块通过文件名定义；B.错误，这是自定义路径的文件模块；C.正确，花括号{}包裹的是内联模块；D.错误，use用于导入而非定义。'),
	(266, 19, '简答题', '比较内联模块和文件模块的区别，各给出一个声明示例。', 'Rust支持两种模块形式：文件模块和内联模块。文件模块通过单独的.rs文件或目录中的mod.rs定义，适合组织大型功能单元。内联模块则直接在当前文件用mod关键字和花括号声明，适用于小型辅助功能或临时分组，无需创建额外文件。
内联模块示例：
mod math {
    pub fn add(a: i32, b: i32) -> i32 {
        a + b
    }
}
文件模块示例：创建文件math.rs，内部定义：
pub fn add(a: i32, b: i32) -> i32 {
    a + b
}
在主文件中声明：mod math;', '无'),
	(267, 19, '填空题', '填空完成代码。
// 导入标准库模块
___(1)___ std::collections::HashMap;
___(2)___ my_module::utils; 
fn main() {
    // 使用导入项
    let map = ___(3)___::new(); 
    utils::print_status();
}', '(1) use；(2) use；(3) HashMap', '解析：(1) use导入标准库项；(2) use导入自定义模块；(3) 直接使用导入类型名。'),
	(268, 19, '填空题', '填空完成代码。
pub ___(1)___ User {
    pub id: u64,
    ___(2)___ name: String,
}
___(3)___ User {
    pub fn new(id: u64, name: &str) -> Self {
        Self { id, name: name.to_string() }
    }
}', '(1) struct；(2) pub；(3) impl', '解析：(1) struct定义结构体；(2) pub公开字段；(3) impl实现关联方法。'),
	(269, 19, '阅读题', '阅读以下程序，回答问题。
use std::fmt::Display;
struct Point {
    x: i32,
    y: i32,
}
// 实现外部特型
impl Display for Point {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "({}, {})", self.x, self.y)
    }
}
问题：此特型实现是否合法？为什么？', '合法', '因为首先该特型满足孤儿规则：Point类型定义在当前crate，虽然Display是外部特型，但类型是本地定义，而且此处如果Point是外部类型，则会违反孤儿规则。'),
	(270, 19, '编程题', '编写一段代码，实现以下要求。
要求：创建深层嵌套模块，通过重导出提供简洁的公共API，隐藏内部结构。', '// 深层嵌套的内部模块
mod framework {
    pub mod graphics {
        pub mod rendering {
            // 核心渲染函数
            pub fn render(object: &str) {
                println!("渲染对象: {}", object);
            }
            // 内部辅助函数
            fn prepare_scene() {
                println!("准备场景...");
            }
        }
    }
    // 重导出关键接口到顶层
    pub use graphics::rendering::render; // 简化公共API路径
}
// 用户接口模块
pub mod api {
    // 导入并重导出框架接口
    pub use crate::framework::render; // 再次重导出
}
fn main() {
    // 通过简洁路径访问功能
    api::render("房屋模型");
}', '解析：该程序展示了多层重导出的应用。首先在framework模块内重导出深层嵌套的render函数到顶层，然后在api模块中再次重导出。这样用户只需通过简洁的api::render()调用功能，完全隐藏了graphics::rendering等内部模块结构，提供了简洁的公共接口。'),
	(271, 20, '选择题', '关于Rust结构体的可见性，下列说法正确的是（）
选项：A.结构体字段默认是公共（pub）的，可直接被外部模块访问|B.若结构体被标记为pub，则其所有字段自动变为公共|C.元组结构体的字段无法通过pub标记为公共|D.结构体的可见性与字段的可见性独立：结构体需pub才能被外部访问，字段需单独pub才能被外部访问', 'D', '解析：Rust结构体遵循“双重私有默认”：①结构体本身默认私有（需pub才能被外部模块访问）；②结构体字段默认私有（即使结构体是pub，字段也需单独pub才能被外部访问）。A错误（字段默认私有）；B错误（字段需单独pub）；C错误（元组结构体字段可通过pub标记，如pub struct Point(pub i32,pub i32)）。'),
	(272, 20, '简答题', '请详细说明结构体方法中self、&self、&mut self的区别，包括各自的所有权语义、适用场景，并举例说明。', '结构体方法的第一个参数必须是self相关类型，用于绑定实例，不同类型对应不同的所有权语义：
（1）self：获取实例的所有权（调用后原实例失效）。
适用场景：方法需消耗实例（如将实例转换为其他类型）。
示例：
struct MyString(String);
impl MyString {
    // 消耗self，返回内部String
    fn into_inner(self) -> String {
        self.0
    }
}
let s = MyString("hello".to_string());
let inner = s.into_inner(); // s失效，inner获取所有权

（2）&self：获取实例的不可变引用（调用后原实例仍可使用，且不可修改）。
适用场景：方法仅读取实例数据（无修改需求），如获取字段、计算值等。
示例：
impl MyString {
    // 仅读取self，返回字符串长度
    fn len(&self) -> usize {
        self.0.len()
    }
}
let s = MyString("hello".to_string());
println!("{}", s.len()); // s仍可继续使用 

（3）&mut self：获取实例的可变引用（调用后原实例仍可使用，但可修改内部数据）。
适用场景：方法需修改实例数据（如更新字段、追加内容等）。
示例：
impl MyString {
    // 修改self，追加字符串
    fn push(&mut self, suffix: &str) {
        self.0.push_str(suffix);
    }
}
let mut s = MyString("hello".to_string());
s.push(" world"); // s被修改，变为"hello world"', '无'),
	(273, 20, '填空题', '补全以下代码，使用“结构体更新语法”基于已有实例user1创建user2，要求user2的name为“Charlie”，age和email与user1相同。
struct User {
    name: String,
    age: u32,
    email: String,
}
fn main() {
    let user1 = User {
        name: "Alice".to_string(),
        age: 30,
        email: "alice@example.com".to_string(),
    };
    // 补充代码：用更新语法创建user2
    let user2 = User {
        name: "Charlie".to_string(),
        __(1)__  // 复用user1的age和email
    };
    println!("{}: {}", user2.name, user2.email); // 输出"Charlie: alice@example.com"
}', '..user1', '解析：Rust 的 “结构体更新语法” 通过..已有实例复用已有实例的剩余字段，仅需显式修改需要变更的字段（本题仅修改name，复用age和email）。'),
	(274, 20, '阅读题', '分析以下代码的输出结果，并说明Copy特型对结构体实例赋值行为的影响。
//派生Copy和Clone特型
#[derive(Debug, Copy, Clone)]
struct Point {
    x: i32,
    y: i32,
}
fn main() {
    let p1 = Point { x: 1, y: 2 };
    let p2 = p1; // 赋值操作
    println!("p1: {:?}, p2: {:?}", p1, p2); // 打印p1和p2
}', 'p1: Point{x:1,y:2}, p2: Point{x:1,y:2}', '解析：若结构体未派生Copy特型（如String类型的结构体），赋值操作会发生“移动”（p1失效）。本题中Point通过#[derive(Copy,Clone)]自动实现了Copy特型（Copy要求结构体所有字段均实现Copy，i32满足），赋值时会发生“浅拷贝”——p2复制p1的值，p1仍可正常使用，因此能同时打印p1和p2。'),
	(275, 20, '编程题', '设计一个ShoppingCart结构体，实现以下功能：
字段：items（存储商品名称和价格的向量，类型为Vec<(String,f64)>）、discount（折扣比例，类型为f64，默认0.0，即无折扣）；
关联函数：new()（创建空购物车，折扣默认为0.0）；
实例方法：
①add_item(&mut self,name:String,price:f64)：添加商品到购物车；
②set_discount(&mut self,discount:f64)：设置折扣（折扣范围为0.0~1.0，若超出范围则不修改）；
③total_price(&self)->f64：计算购物车总价（所有商品价格总和×(1-折扣比例)，保留2位小数）；
要求：使用结构体方法、可变引用、条件判断等特性，确保代码健壮性（如折扣范围校验）。', 'struct ShoppingCart {
    items: Vec<(String, f64)>,
    discount: f64, // 0.0 ~ 1.0
}
impl ShoppingCart {
    // 关联函数：创建空购物车
    pub fn new() -> Self {
        ShoppingCart {
            items: Vec::new(),
            discount: 0.0, // 默认无折扣
        }
    }
    // 实例方法：添加商品（可变引用self）
    pub fn add_item(&mut self, name: String, price: f64) {
        // 简单校验：价格不能为负
        if price >= 0.0 {
            self.items.push((name, price));
        } else {
            eprintln!("错误：商品价格不能为负数");
        }
    }
    // 实例方法：设置折扣（校验范围）
    pub fn set_discount(&mut self, discount: f64) {
        if discount >= 0.0 && discount <= 1.0 {
            self.discount = discount;
        } else {
            eprintln!("错误：折扣需在0.0~1.0之间");
        }
    }
    // 实例方法：计算总价（不可变引用self）
    pub fn total_price(&self) -> f64 {
        // 计算商品总价
        let sum: f64 = self.items.iter().map(|(_, price)| price).sum();
        // 应用折扣并保留2位小数（四舍五入）
        (sum * (1.0 - self.discount) * 100.0).round() / 100.0
    }
}
// 测试代码
fn main() {
    let mut cart = ShoppingCart::new();
    cart.add_item("苹果".to_string(), 5.99);
    cart.add_item("香蕉".to_string(), 3.49);
    cart.set_discount(0.1); // 设置10%折扣
    println!("购物车总价：{:.2}元", cart.total_price()); // 输出：(5.99+3.49)×0.9=8.53元
}', '解析：结构体字段items存储商品数据，discount存储折扣比例，通过关联函数new()初始化空购物车；add_item用&mut self修改购物车，添加商品前校验价格合法性；set_discount校验折扣范围，确保数据合理；total_price用&self读取数据，通过迭代器求和并应用折扣，最后保留2位小数（确保金额格式正确）。'),
	(276, 20, '选择题', '关于结构体的方法定义，以下说法错误的是（）
选项：A.方法的第一个参数可以是self、&self或&mut self|B.使用&self的方法不能修改结构体的字段|C.关联函数（没有self参数）必须通过结构体实例调用|D.一个结构体可以有多个impl块', 'C', '解析：关联函数（没有self参数）是通过结构体名直接调用的，而不是通过实例调用。例如String::new()就是一个关联函数。'),
	(277, 20, '简答题', '为什么在结构体包含引用字段时需要标注生命周期？请简要说明。', '标注生命周期是为了确保引用的有效性，防止悬垂引用。编译器需要知道结构体实例的引用不会超过其引用的数据的生命周期。', '无'),
	(278, 20, '填空题', '以下代码试图实现一个泛型结构体Point，请补充完整代码：
struct Point<T> {
    x: T,
    y: T,
}
impl<T> Point<T> {
    fn new(x: T, y: T) -> Self {
        __________
    }
}
fn main() {
    let p = Point::new(5, 10);
    println!("({}, {})", p.x, p.y);
}', 'Point { x, y }', '解析：在Rust中，当函数参数名与结构体字段名相同时，可以使用字段初始化简写语法。这里需要返回一个Point结构体实例，使用{x,y}语法即可。'),
	(279, 20, '阅读题', '以下代码的输出结果是什么？解释原因。
use std::cell::Cell;
struct Counter {
    count: Cell<i32>,
}
impl Counter {
    fn new() -> Self {
        Counter { count: Cell::new(0) }
    }
    fn increment(&self) {
        self.count.set(self.count.get() + 1);
    }
    fn get_count(&self) -> i32 {
        self.count.get()
    }
}
fn main() {
    let counter = Counter::new();
    counter.increment();
    counter.increment();
    println!("Count: {}", counter.get_count());
}', 'Count: 2', '解析：Cell<T>提供内部可变性，允许通过不可变引用修改数据。每次调用increment方法都会通过set方法增加计数器的值，即使increment方法接收的是&self（不可变引用）也能修改数据。'),
	(280, 20, '阅读题', '以下代码的输出结果是什么？解释原因。
#[derive(Debug, PartialEq)]
struct Point {
    x: i32,
    y: i32,
}
fn main() {
    let p1 = Point { x: 1, y: 2 };
    let p2 = Point { x: 1, y: 2 };
    let p3 = Point { x: 3, y: 4 };
    println!("p1 == p2: {}", p1 == p2);
    println!("p1 == p3: {}", p1 == p3);
}', 'p1 == p2: true；p1 == p3: false', '解析：#[derive(PartialEq)]自动为Point结构体实现了相等比较trait，使得相同字段值的实例被认为是相等的。p1和p2的字段值相同，所以相等；p1和p3的字段值不同，所以不相等。'),
	(281, 20, '编程题', '设计一个结构体Student，包含字段name（字符串）和scores（哈希映射，科目到分数的映射）。实现以下方法：
new:创建新的学生实例；
add_score:添加科目和分数；
get_average:计算平均分；
要求在main函数中创建实例并测试这些方法。', 'use std::collections::HashMap;
struct Student {
    name: String,
    scores: HashMap<String, f64>,
}
impl Student {
    fn new(name: String) -> Self {
        Student {
            name,
            scores: HashMap::new(),
        }
    }
    fn add_score(&mut self, subject: String, score: f64) {
        self.scores.insert(subject, score);
    }
    fn get_average(&self) -> f64 {
        if self.scores.is_empty() {
            return 0.0;
        }
        let total: f64 = self.scores.values().sum();
        total / self.scores.len() as f64
    }
}
fn main() {
    let mut student = Student::new("Alice".to_string());
    student.add_score("Math".to_string(), 90.0);
    student.add_score("Science".to_string(), 85.0);
    student.add_score("History".to_string(), 92.0);
    println!("{}''s average score: {:.2}", student.name, student.get_average());
}', '无'),
	(282, 20, '选择题', '以下关于Rust结构体定义与实例创建的代码中，错误的一项是（）
选项：A.struct Person { name: String, age: i32, } let p = Person { name: String::from("Bob"), age: 28, };|B.struct Point(i32, i32); let p = Point { 0: 10, 1: 20 };|C.struct Car { brand: String, year: u32, } let brand = String::from("Toyota"); let car = Car { brand, year: 2023 };|D.struct Empty; let e = Empty;', 'B', '解析：A：正确，定义了命名结构体Person，并使用标准语法创建实例，字段赋值完整，无错误；B：错误，Point是元组结构体，实例创建应使用Point(10,20)的元组语法，而非命名结构体的{}语法；C：正确，使用了字段初始化简写（brand变量名与字段名相同）；D：正确，定义并创建了单元结构体Empty，单元结构体实例化无需括号。'),
	(283, 20, '选择题', '以下哪项是正确的（）
选项：A.使用#[derive(Copy)]可以为任何结构体自动实现Copy特型，无论其字段类型如何|B.Cell<T>和RefCell<T>都提供了内部可变性，但RefCell<T>在编译时检查借用规则，而Cell<T>在运行时检查|C.如果一个结构体包含RefCell<String>字段，即使结构体实例是不可变的，也可以修改这个字符串内容|D.使用#[derive(Clone)]会自动为结构体实现深拷贝，即使结构体包含引用类型字段', 'C', '解析：A.错误，Copy特型只能用于所有字段都实现Copy的结构体，不能用于包含非Copy类型（如String或Vec）的结构体；B.错误，实际情况相反：Cell<T>在编译时检查，而RefCell<T>在运行时检查借用规则；C.正确，RefCell<T>提供了内部可变性，允许即使外部结构体不可变时也能修改其内部值；D.错误，#[derive(Clone)]对于包含引用类型的结构体只会进行浅拷贝，可能会导致意外行为，需要手动实现Clone特型来处理引用。'),
	(284, 20, '简答题', '请简要说明单元结构体的用途。', '单元结构体用于在类型系统中表示特定概念但无需存储数据的场景，例如作为标记类型（区分类型标识）或实现特型时不携带额外数据。', '无'),
	(285, 20, '填空题', '补全以下代码。
struct Container<T> {
    value: T,
}
impl<T> Container<T> {
    // 用函数new创建一个新的 Container 实例
    （1）   
    // 用方法get_value获取存储的值
    （2）   
}
fn main() {
    let int_container = Container::new(42);
    println!("整数值: {}", int_container.get_value());
    let str_container = Container::new("Hello, Generics!");
    println!("字符串值: {}", str_container.get_value());
}', '（1）fn new(value: T) -> Self { Container { value } }；（2）fn get_value(&self) -> &T { &self.value }', '解析：在泛型结构体Container<T>的实现中，new函数接收类型为T的值并返回实例，而get_value方法通过引用返回存储的值，体现了泛型编程的灵活性和代码重用性，编译器会为不同具体类型生成特定代码。'),
	(286, 20, '编程题', '请实现一个矩形结构体及其相关方法。
（1）在shapes模块中定义一个Rectangle结构体，包含：私有字段width和height（均为f64类型），公有字段color（String类型）；
（2）为Rectangle实现以下方法：
关联函数new：用于创建矩形实例；
方法area：计算矩形面积（使用&self）；
方法scale：按比例缩放矩形的宽和高（使用&mut self）；
（3）在main函数中演示如何使用这个矩形结构体。
提示：
mod shapes {
    // 在这里定义 Rectangle 结构体和实现
}
use shapes::Rectangle;
fn main() {
    //在这里演示 Rectangle 的使用，包括获取矩形颜色，计算面积，缩放矩形
}', 'mod shapes {
    pub struct Rectangle {
        width: f64,
        height: f64,
        pub color: String,
    }
    impl Rectangle {
        pub fn new(width: f64, height: f64, color: String) -> Self {
            Rectangle { width, height, color }
        }
        pub fn area(&self) -> f64 {
            self.width * self.height
        }
        pub fn scale(&mut self, factor: f64) {
            self.width *= factor;
            self.height *= factor;
        }
    }
}
use shapes::Rectangle;
fn main() {
    let mut rect = Rectangle::new(10.0, 5.0, String::from("blue"));
    println!("矩形颜色: {}", rect.color);
    println!("矩形面积: {:.2}", rect.area());
    rect.scale(1.5);
    println!("缩放后的面积: {:.2}", rect.area());
}', '无'),
	(287, 20, '选择题', '关于Rust中结构体可见性的描述，以下错误的是（）
选项：A.结构体本身默认是公有的（在其定义模块外不可见）|B.结构体的字段默认是私有的（在其定义模块外不可访问）|C.使用pub关键字可以声明结构体为公有的|D.使用pub关键字修饰字段可以使其在结构体可见的范围内公有', 'A', '解析：结构体本身默认是私有的（在其定义模块外不可见），需用pub声明为公有。'),
	(288, 20, '简答题', '结构体、元组结构体、单元结构体的主要区别是什么？', '结构体：拥有命名字段，用于组织具有明确含义的相关数据（如struct Point{x:f64,y:f64}）。元组结构体：拥有匿名字段，通过位置索引访问（如struct Color(u8,u8,u8);let red=Color(255,0,0);red.0）。它像一个有名字的元组。单元结构体：没有任何字段（如struct Marker;）。常用于实现trait来标记类型或在泛型中作为“类型标记”。', '无'),
	(289, 20, '填空题', '补全以下泛型结构体Container<T>的定义和方法，使其有一个pub字段value和一个私有字段id(类型为u32)。在impl块中定义一个关联函数new和一个方法get_id。
struct Container<T> {
  (1)  ,
  (2)  ,
}
impl<T> Container<T> {
// 创建一个新的 Container，id 初始化为 0
pub fn new(value: T) -> Self {
     (3)  
}
// 获取私有字段 id 的只读引用
pub fn get_id(&self) -> &u32 {
     (4)  
}
}
fn main() {
    let c = Container::new("Hello");
println!("Value: {}, ID: {}", c.value, c.get_id()); 
//可访问value和通过get_id访问id
//c.id=1;//此行应导致编译错误，因为id是私有的
}', '（1）pub value: T；（2）id: u32；（3）Container { value, id: 0 }；（4）&self.id', '解析：（1）pub 公有字段；（2）私有字段；（3）初始化 id 为 0；（4）返回 id 的引用。'),
	(290, 20, '阅读题', '分析以下代码：
#[derive(Debug)]struct Wrapper<T>(T);fn main() {
    let w1 = Wrapper(42);
    let w2 = w1;
    println!("w1: {:?}, w2: {:?}", w1, w2);
}
问题：
a)如果Wrapper没有实现Copytrait，程序输出是什么？为什么？
b)如果给Wrapper添加#[derive(Copy,Clone)]，程序输出是什么？为什么？
c)对于泛型T，Wrapper<T>能自动派生Copy的前提是什么？', 'a)编译错误。因为Wrapper(42)是i32类型，它实现了Copy。但Wrapper<T>本身没有实现Copytrait。赋值let w2=w1;会导致w1的所有权被移动到w2。后续在println!中使用w1会引发编译错误（使用了移动后的值）。
b)输出：w1:Wrapper(42),w2:Wrapper(42)。添加#[derive(Copy,Clone)]使得Wrapper<T>实现了Copytrait（前提是T实现了Copy，见c）。赋值let w2=w1;执行的是按位复制（copy semantics），而不是移动所有权（move semantics）。因此w1和w2都是有效的，可以打印。
c)Wrapper<T>能通过#[derive(Copy)]自动实现Copytrait的前提是：泛型类型T必须本身实现了Copytrait。编译器需要确保Wrapper<T>的所有字段（这里只有T）都是Copy的，才能安全地进行按位复制。', '无'),
	(291, 20, '编程题', '定义一个结构体Rectangle，包含字段width和height(类型均为f64)。为其实现以下功能：
一个关联函数new用于创建实例；一个方法area计算并返回矩形的面积（width*height）；一个方法scale(&mut self,factor:f64)按比例缩放矩形的宽和高（width*=factor;height*=factor;）。为Rectangle实现std::fmt::Displaytrait，使其能按"Rectangle(w:{width},h:{height})"的格式打印。', 'use std::fmt;
struct Rectangle {
    width: f64,
    height: f64,
}
impl Rectangle {
    // 关联函数 new
    pub fn new(width: f64, height: f64) -> Self {
        Rectangle { width, height }
    }
    // 方法 area
    pub fn area(&self) -> f64 {
        self.width * self.height
    }
    // 方法 scale
    pub fn scale(&mut self, factor: f64) {
        self.width *= factor;
        self.height *= factor;
    }
}
// 实现 Display trait
impl fmt::Display for Rectangle {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "Rectangle(w: {}, h: {})", self.width, self.height)
    }
}
fn main() {
    let mut rect = Rectangle::new(3.0, 4.0);
    println!("{}", rect); // 输出: Rectangle(w: 3, h: 4)
    println!("Area: {}", rect.area()); // 输出: Area: 12
    rect.scale(2.0);
    println!("{}", rect); // 输出: Rectangle(w: 6, h: 8)
    println!("Area: {}", rect.area()); // 输出: Area: 48
}', '无'),
	(292, 20, '选择题', '下列关于Rust结构体的说法中，哪一项是正确的（）
选项：A.结构体定义时，可以省略字段的类型，由编译器自动推断|B.当初始化完一个结构体并将其绑定到一个变量后，可以通过“变量名.字段名称”的方式访问结构体中的字段|C.结构体创建实例后，其字段值不可修改，除非在结构体定义时使用mut关键字绑定|D.在创建结构体实例时，所有字段都必须按定义时的顺序初始化', 'B', '解析：A：错误，在 Rust 中，结构体的定义必须显式地声明每一个字段的类型。编译器不会在定义结构体时自动推断其字段的类型。B：正确。C：错误，在Rust中，结构体实例的字段值是否可修改取决于实例本身是否被声明为可变，而不是在结构体定义时使用mut关键字。结构体定义只负责声明字段的类型和名称，并不涉及可变性修饰符。D：错误，结构体字段的初始化不需要按定义顺序，只需指定所有字段名和值即可。'),
	(293, 20, '简答题', '解释self、&self和&mut self在结构体方法定义中的作用。', '（1）self：方法获取了结构体实例的所有权，方法调用后，原来的实例将失效，不能再被使用。（2）&self：方法不可变借用了结构体实例，方法可以读取实例中的任何数据，但不能修改它们。方法调用后，原始实例的所有权保持不变，仍然有效并可继续使用。（3）&mut self：方法可变的借用了结构体实例。方法不仅可以读取数据，还可以修改实例的字段。方法调用后，原始实例的所有权也保持不变，仍然有效。', '无'),
	(294, 20, '填空题', '填空完成代码。
use std::cell::RefCell;
struct Counter {
    count: RefCell<i32>,
}
impl Counter {
    fn new() -> Self {
        Counter {
            count: RefCell::new(0), // 创建RefCell，初始值为0
        }
    }
    //计数
    fn counting(&self) {
        let mut count_ref = self.count. （1）(); 
        *count_ref += 1;
    }
    //获取计数器数据
    fn get_count(&self) -> i32 {
        *self.count. （2）() 
    }
}
fn main() {
    let counter = Counter::new();
    for _ in 0..5 {
        counter.counting();
    }
    println!("count: {}", counter.get_count());
    // 修改计数器的值
*counter. （3）() = 10; 
    println!("count: {}", counter.get_count());
}', '（1）borrow_mut；（2）borrow；（3）count.borrow_mut', '解析：（1）这里需要获取RefCell的可变借用，以便修改其内部值。borrow_mut()方法返回一个RefMut智能指针，允许我们在运行时检查可变借用规则。（2）这里只需要读取RefCell的值，不需要修改它，所以使用borrow()方法获取不可变借用。borrow()方法返回一个Ref智能指针。（3）这里需要直接修改值，所以使用borrow_mut()方法获取可变借用。'),
	(295, 20, '阅读题', '阅读以下程序，回答问题。
struct Person {
    name: & str,
    age: i32,
}
impl Person {
    fn new( name: & str,age: i32) -> Self {
        Person { name, age}
    }
}
fn main() {
    let s = Person::new("Tony",18);
    println!("{}年龄为{}岁", s.name,s.age);
}
问题：阅读以上程序，判断是否能成功编译，若不能请说明原因并修正代码。', '不能编译', '原因：在 Rust 中，当结构体包含引用字段时，必须指定生命周期参数，以确保引用的有效性，避免悬垂引用。
修正后的代码：
struct Person<''a> {
    name: &''a str,
    age: i32,
}
impl<''a> Person<''a> {
    fn new( name: &''a str,age: i32) -> Self {
        Person { name, age}
    }
}
fn main() {
    let s = Person::new("Tony",18);
    println!("{}年龄为{}岁", s.name,s.age);
}'),
	(296, 20, '编程题', '请设计实现一个泛型栈数据结构，具体要求如下：
（1）定义一个名为Stack的泛型结构体，使用Vec<T>作为内部存储容器
（2）实现new()方法：创建一个新的空栈
（3）实现push()方法：将元素压入栈顶
（4）实现pop()方法：从栈顶弹出元素并返回
（5）实现get()方法：查看栈顶元素但不移除', 'struct Stack<T> {
    elements: Vec<T>,
}
impl<T> Stack<T> {
    // 创建一个新的空栈
    fn new() -> Self {
        Stack { elements: Vec::new() }
    }
    // 入栈
    fn push(&mut self, item: T) {
        self.elements.push(item);
    }
    // 出栈，返回 Option<T>
    fn pop(&mut self) -> Option<T> {
        self.elements.pop()
    }
    // 查看栈顶元素（不移除），返回 Option<&T>
    fn get(&self) -> Option<&T> {
        self.elements.last()
    }
}
fn main() {
    let mut stack = Stack::new();
    // 入栈操作
    stack.push(1);
    stack.push(2);
    stack.push(3);
    // 查看栈顶元素
    println!("栈顶元素为: {:?}", stack.get());
    // 出栈操作
    println!("出栈元素: {:?}", stack.pop());
}', '无'),
	(297, 20, '选择题', '关于Rust中结构体的描述，以下错误的是（）
选项：A.结构体的字段默认是私有的|B.结构体可以定义方法和关联函数|C.元组结构体的字段不能通过点号访问|D.单元结构体不能实现trait', 'D', '解析：单元结构体依然可以实现trait，例如常用于标记。'),
	(301, 20, '编程题', '定义一个结构体Book，包含字段name、price、author为其实现方法discount(&mut self,percent:f64)，用于实现打折功能，修改价格。', 'struct Book<''a> {
    name: &''a str,
    price: u32,
    author: &''a str,
}
impl<''a> Book<''a> {
    fn discount(&mut self, percent: f64) {
        if percent >= 0.0 && percent <= 100.0 {
            let discount_amount = (self.price as f64) * (percent / 100.0);
            self.price = (self.price as f64 - discount_amount) as u32;
        }
    }
}
fn main() {
    let mut book = Book {
        name: "Rust Programming",
        price: 100,
        author: "Author",
    };
    book.discount(20.0); // 20%折扣
    println!("Book: {}, Price after discount: {}", book.name, book.price);
}', '无'),
	(302, 21, '选择题', '下列关于Rust语言中枚举（enum）的说法，正确的是哪一项()
选项：A.枚举成员的可见性默认与枚举本身不同，若要让外部模块访问枚举成员，需通过pub关键字单独为每个成员设置可见性|B.要创建Option<T>枚举的实例以表示“包含非空值”的情况时，需使用Option::None(T)的语法访问枚举成员并完成实例化|C.枚举成员支持关联元组型（如EnumName::Var(i32,String)）或结构体型（如EnumName::Var{x:i32,y:String}）数据，其内存布局通常采用“标签+数据”形式，仅占用所有成员中最大内存需求的空间（含标签）|D.与结构体相比，枚举更适合用于组织“多个具有相同字段结构的数据集合”，而结构体无法表达“多个互斥的可能数据类型”', 'C', 'A错误：枚举成员的可见性默认与枚举本身完全一致（如pub enum A{B}中，A和A::B均为pub），无需单独为成员设置可见性；B错误：Option<T>中表示“非空值”的成员是Some(T)，实例化语法应为Option::Some(具体值)（如Option::Some(5)），None无关联数据，仅用于表示“空值”；D错误：结构体适合组织“相同结构的多组数据”（如struct User{name:String,age:u32}可表示多个用户），而枚举的核心用途是表达“多个互斥的可能类型”（如enum Shape{Circle(f64),Square(f64)}表示“要么是圆形，要么是正方形”），该选项颠倒了两者的核心用途。'),
	(303, 21, '简答题', '请简述在Rust中，枚举（enum）与结构体（struct）在数据组织方式、核心用途及典型使用场景上的主要区别。', '(1)数据组织方式：结构体用于组织相同结构的关联数据，每个实例具有相同的字段集合（如struct Point{x:i32,y:i32}的所有实例都包含x和y字段）。枚举用于组织互斥的可能数据类型，其成员可关联不同结构的数据（元组型、结构体型等），每个实例只能是枚举成员中的一种（如enum Shape{Circle(f64),Rectangle(f64,f64)}的实例要么是圆形，要么是矩形）。
(2)核心用途：结构体的核心是聚合数据，用于表示“具有多个属性的单一实体”。枚举的核心是枚举可能性，用于表示“多个互斥的选项或状态”。
(3)典型使用场景：结构体适合表示实体的属性集合（如用户信息、坐标点等）。枚举适合表示有限的状态集合（如错误类型、操作结果、不同形状等），或处理“可能有值/可能为空”（如Option<T>）、“成功/失败”（如Result<T,E>）等场景。', '无'),
	(304, 21, '填空题', '补全程序,
//定义一个处理计算结果的泛型枚举
enum CalculationResult<T, E> {
    Success(T),
    Error(E),
}
impl<T:Clone, E> CalculationResult<T, E> {
    // 获取计算成功时的值，失败则返回默认值
    fn unwrap_or(&self, default: T) -> T {
        match self {
            CalculationResult::Success(value) =>  (1)  ,
            CalculationResult::Error(_) =>  (2)  ,
        }
    }
}', '（1）value.clone()；（2）default', '无'),
	(305, 21, '阅读题', '读下面程序,判断程序是否能正常运行，如果能则写出输出结果，否则解释原因。
enum Shape {
    Circle(f64),
    Rectangle { width: f64, height: f64 },
}
impl Shape {
    fn area(&self) -> f64 {
        match self {
            Shape::Circle(radius) => 3.14159 * radius * radius,
            Shape::Rectangle { width, height } => width * height,
        }
    }
}
fn main() {
    let circle = Shape::Circle(2.0);
    let rect = Shape::Rectangle { width: 3.0, height: 4.0 };
    println!("圆的面积: {:.2}", circle.area());
    println!("矩形的面积: {:.2}", rect.area());
}', '圆的面积: 12.57\n矩形的面积: 12.00', '无'),
	(306, 21, '编程题', '请设计一个 Rust 程序，实现一个简单的几何图形计算工具，具体要求如下：
定义一个枚举 Shape，包含三个成员：Circle（圆形）、Rectangle（矩形）、Triangle（三角形），其中：
Circle 关联一个表示半径的 f64 类型数据（元组型）；
Rectangle 关联两个表示宽和高的 f64 类型数据（元组型）；
Triangle 关联一个包含底和高的结构体 TriangleParams（结构体型）；
为 Shape 枚举实现一个 area(&self) -> f64 方法，用于计算不同图形的面积（圆形面积 =π×r²，矩形面积 = 宽 × 高，三角形面积 = 底 × 高 ÷2）。
编写一个函数 get_shape_area(shape: Option<Shape>) -> f64，该函数接收一个 Option<Shape> 类型参数：
若为 Some(shape)，则返回该图形的面积
若为 None，则返回 0.0', '// 定义三角形参数结构体（用于演示枚举与结构体的结合使用）
struct TriangleParams {
    base: f64,
    height: f64,
}
// 定义图形枚举（覆盖枚举定义、成员关联数据）
enum Shape {
    Circle(f64),                  // 元组型关联数据（半径）
    Rectangle(f64, f64),          // 元组型关联数据（宽、高）
    Triangle(TriangleParams),     // 结构体型关联数据
}
// 为枚举实现方法（覆盖枚举方法）
impl Shape {
    fn area(&self) -> f64 {
        match self {
            Shape::Circle(radius) => std::f64::consts::PI * radius * radius,
            Shape::Rectangle(width, height) => width * height,
            Shape::Triangle(params) => params.base * params.height / 2.0,
        }
    }
}
// 使用Option枚举处理可能的空值（覆盖常见枚举类型Option）
fn get_shape_area(shape: Option<Shape>) -> f64 {
    match shape {
        Some(s) => s.area(),
        None => 0.0,
    }
}
// 测试代码
fn main() {
    let circle = Shape::Circle(2.0);
    let rectangle = Shape::Rectangle(3.0, 4.0);
    let triangle = Shape::Triangle(TriangleParams { base: 5.0, height: 6.0 });
    println!("圆形面积: {:.2}", circle.area());       // 约12.57
    println!("矩形面积: {:.2}", rectangle.area());   // 12.00
    println!("三角形面积: {:.2}", triangle.area()); // 15.00
    let none_shape: Option<Shape> = None;
    println!("空图形面积: {:.2}", get_shape_area(none_shape)); // 0.00
}', '无'),
	(307, 21, '选择题', '关于以下枚举的内存布局，哪个描述是正确的（）
#[repr(u8)]
enum Status{
Active(u32),
Inactive,
Pending(bool),
}
选项：A.内存大小为4字节|B.Inactive变体占用1字节|C.Active变体存储为u32类型|D.整个枚举占用8字节', 'B', '解析：#repr(u8)强制标签为u8（1字节）；Active变体包含u32（4字节）+标签（1字节）=5字节；Inactive变体仅需标签（1字节）；最大变体为Active（5字节），实际内存布局为5字节（受内存对齐影响可能为8字节：|标签(1字节)|填充(3字节)|u32(4字节)|）。'),
	(308, 21, '选择题', '以下哪种Option使用场景会导致运行时开销？（）
// 场景1
fn get_value(opt: Option<i32>) -> i32 {
    opt.unwrap_or(0)
}
// 场景2
fn get_ref(opt: Option<&str>) -> &str {
    opt.unwrap_or("default")
}
选项：A.场景1有开销，场景2无开销|B.场景1无开销，场景2有开销|C.两者都有开销|D.两者都无开销', 'B', '解析：场景1：Option的None变体通过特殊位模式存储，unwrap_or直接返回注册表值，无运行时检查；场景2：Option<&str>的None变体需要构造新字符串，导致堆分配开销。'),
	(309, 21, '简答题', '解释Rust如何通过枚举实现Option的零开销抽象，并说明None变体的存储方式。', '零开销实现：
Option枚举在编译时通过模式匹配消除空检查；
None变体使用特殊位模式（如空指针）表示，不占用额外内存；
Some变体直接存储值，与普通变量内存布局一致。
存储方式示例：
//Option<&str>的None变体实际存储为0x00000000（空指针）；
//Some("hello")存储为指针地址+标签位。', '无'),
	(310, 21, '阅读题', '分析以下代码中的模式匹配陷阱，并说明如何修复。
enum Response {
    Data(String),
    Error(u16),
}
fn process(res: Response) {
    match res {
        Response::Data(s) => println!("Data: {}", s),
        Response::Error(code) if code == 404 => println!("Not Found"),
    }
}', '陷阱：未处理所有Error变体（如500错误）；匹配顺序错误：Error变体未被完全覆盖。', '修复方案：
match res {
    Response::Data(s) => println!("Data: {}", s),
    Response::Error(code) => {
        match code {
            404 => println!("Not Found"),
            _ => println!("Error code: {}", code), // 处理所有错误码
        }
    }
}'),
	(311, 21, '填空题', '填空完成代码， 补全枚举定义使其支持安全解包。
// 定义枚举
enum SafeOption<T> {
    Some(T),
    None,
}
// 实现安全解包方法
impl<T> SafeOption<T> {
    fn unwrap_or_default(self, default: T) -> T {
        match self {
              (1)   => default,  // 处理None变体
              (2)   => val,     // 处理Some变体
        }
    }
}', '（1）SafeOption::None；（2）SafeOption::Some(val)', '解析：必须显式匹配所有变体，避免未处理情况。'),
	(312, 21, '填空题', '补全生命周期参数使Option引用有效
fn get_element<''a>(vec: &''a [i32], index: usize) ->   (1)   {
    if index < vec.len() {
          (2)  
    } else {
          (3)  
    }
}', '（1）Option<&''a i32>；(2)Some(&vec[index])；(3)None', '解析：返回类型需指定生命周期参数''a，确保引用与输入切片同生命周期。'),
	(313, 21, '阅读题', '分析以下枚举的内存布局并计算实际大小（需考虑字节填充）。
#[repr(C)]
enum Mixed {
    A(u8),
    B(u64),
    C { x: u16, y: u32 },
}', '内存布局：标签（u8）+最大变体对齐；实际大小：16字节', '解析：u64需要8字节对齐，因此标签后需填充7字节，故B变体内存布局：|标签(1字节)|填充(7字节)|u64(8字节)|，为16字节；C变体在y：u32下决定需要4字节对齐，标签后需要填充3字节，使数据从4字节对齐的地址开始，结构体内部布局：|x:u16(2字节)|填充(2字节)|y:u32(4字节)|，变体总大小：1（标签）+3（填充）+8（数据）=12字节。最终大小受B变体对齐影响，为16字节。
代码验证：
use std::mem::{size_of, align_of};
#[repr(C)]
enum Mixed {
    A(u8),
    B(u64),
    C { x: u16, y: u32 },
}
fn main() {
    println!("Size of Mixed: {}", size_of::<Mixed>());  // 输出 16
    println!("Alignment of Mixed: {}", align_of::<Mixed>());  // 输出 8
}'),
	(314, 21, '阅读题', '解释以下代码中的类型推断问题。
enum Result<T, E> {
    Ok(T),
    Err(E),
}
fn parse(s: &str) -> Result<i32, String> {
    if let Ok(num) = s.parse::<i32>() {
        Result::Ok(num)
    } else {
        Result::Err("error".to_string())
    }
}', '问题：返回类型需显式标注，否则编译器无法推断E的具体类型（String）；正确写法：fn parse(s: &str) -> Result<i32, String>。', '解析：枚举作为泛型返回类型时，必须显式指定所有类型参数或通过上下文推断。'),
	(315, 21, '编程题', '程序编写题：HTTP 请求状态机。
题目要求：
实现一个简化的 HTTP 请求状态管理枚举，要求：
（1）定义枚举 RequestState 包含三种状态：
发送中（携带请求 URL）
成功（携带响应数据）
失败（携带错误信息）
（2）实现两个核心方法：
完成请求（转换到成功状态）
标记失败（转换到失败状态）
（3）实现到 Option 的类型转换
代码框架：
// 定义枚举（需要补充变体和关联数据）
enum RequestState {
    // 补充三个变体
}
impl RequestState {
    // 创建发送中的请求
    fn new(url: &str) -> Self {
        // 补充实现
    }
    // 请求成功时调用（需要类型转换）
    fn complete(self, response: String) -> Self {
        // 补充实现
    }
    // 请求失败时调用
    fn fail(self, error: &str) -> Self {
        // 补充实现
    }
    // 安全获取响应数据
    fn get_response(&self) -> Option<&String> {
        // 补充实现
    }
}
// 实现到 Option 的转换
impl From<RequestState> for Option<String> {
    fn from(state: RequestState) -> Self {
        // 补充实现
    }
}
// 测试用例
fn main() {
    // 测试成功流程
    let req = RequestState::new("https://api.example.com");
    let req = req.complete("200 OK".to_string());
    assert_eq!(req.get_response(), Some(&"200 OK".to_string()));
    // 测试失败流程
    let req = RequestState::new("https://api.example.com");
    let req = req.fail("Timeout");
    assert_eq!(Option::<String>::from(req), None);
}', 'enum RequestState {
    Sending(String),
    Success(String),
    Failure(String),
}
impl RequestState {
    fn new(url: &str) -> Self {
        RequestState::Sending(url.to_string())
    }
    fn complete(self, response: String) -> Self {
        match self {
            RequestState::Sending(_) => RequestState::Success(response),
            _ => panic!("Invalid state transition"),
        }
    }
    fn fail(self, error: &str) -> Self {
        match self {
            RequestState::Sending(_) => RequestState::Failure(error.to_string()),
            _ => panic!("Invalid state transition"),
        }
    }
    fn get_response(&self) -> Option<&String> {
        match self {
            RequestState::Success(data) => Some(data),
            _ => None,
        }
    }
}
impl From<RequestState> for Option<String> {
    fn from(state: RequestState) -> Self {
        match state {
            RequestState::Success(data) => Some(data),
            _ => None,
        }
    }
}
fn main() {
    // 测试成功流程
    let req = RequestState::new("https://api.example.com");
    let req = req.complete("200 OK".to_string());
    assert_eq!(req.get_response(), Some(&"200 OK".to_string()));
    // 测试失败流程
    let req = RequestState::new("https://api.example.com");
    let req = req.fail("Timeout");
    assert_eq!(Option::<String>::from(req), None);
}', '无'),
	(316, 21, '选择题', '以下关于Rust枚举的说法中，哪一项是错误的（）
选项：A. Rust枚举可以包含关联数据，且不同变体可以携带不同类型的数据|B. 枚举变体可以直接使用"=="运算符进行比较而无需实现任何trait|C. "Option<T>"和"Result<T, E>"是Rust标准库中两个重要的枚举类型|D. 可以使用"match"表达式来匹配枚举的不同变体并处理关联数据', 'B', '解析：A：正确。Rust枚举的强大之处在于可以携带不同类型和数量的数据，例如"enum Message { Quit, Move { x: i32, y: i32 }, Write(String) }"就展示了不同变体携带不同数据的能力。B：错误。Rust中的枚举变体不能直接使用"=="进行比较，必须为枚举派生"PartialEq" trait或手动实现比较逻辑后才能进行比较。这是Rust类型安全设计的一部分。C：正确。"Option<T>"用于表示可能有或没有的值(Some/None)，"Result<T, E>"用于表示可能成功或失败的操作(Ok/Err)，它们是Rust标准库中最重要的两个枚举类型。D：正确。"match"是处理枚举的主要方式，可以穷尽匹配所有变体并处理关联数据，编译器会检查是否覆盖了所有可能性。'),
	(317, 21, '简答题', '从数据组织、用途、访问方式、使用场景等方面简述结构体与枚举的区别。', '结构体用于将多个可能不同类型的数据组合为一个整体，表示一个具体的事物及其属性。它通过字段名称访问数据，适用于需要创建明确数据结构且包含多个相关属性的场景。枚举定义一个可以有多个不同“形式”的类型，表示多种可能性中的一种。它通常通过模式匹配访问变体和数据，适用于数据有不同形式且每种形式可能有不同数据和类型的场景。', '无'),
	(339, 22, '填空题', '填空完成代码。
struct Point {
    x: i32,
    y: i32,
    z: i32,
}
fn process_point(p: Point) {
let Point { x, ___(1)___, .. } = p;
    println!("x坐标: {}", x);
}', '（1）y:_', '解析：结构体解构模式中，`字段名: _`用于“忽略特定字段的值”，`..`用于“忽略剩余所有未显式指定的字段”。本题需忽略y字段，同时用`..`忽略z字段，因此空白处填`y:_`，解构后仅绑定x字段，符合`println!("x坐标: {}", x)`的使用要求。'),
	(318, 21, '填空题', '填空完成代码。
enum Message {
    Move (（1）),
    Echo(String),
    ChangeColor(u8, u8, u8),
    Quit
}
struct Point {
    x: u8,
    y: u8,
}
struct State {
    color: (u8, u8, u8),
    position: Point,
    quit: bool,
    message: String
}
impl State {
    fn change_color(&mut self, color: (u8, u8, u8)) { self.color = color; }
    fn quit(&mut self) { self.quit = true; }
    fn echo(&mut self, s: String) { self.message = s }
    fn move_position(&mut self, p: Point) { self.position = p; }
    fn process(&mut self, message: Message) {
        match message {
            Message::Move(Point) => self.move_position(Point),
            Message::ChangeColor(r, g, b) => self.change_color((r, g, b)),
            Message::Echo(s) => self.echo(（2）),
            Message::Quit => self.quit()
        }
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn test_match_message_call() {
        let mut state = State {
            quit: false,
            position: Point { x: 0, y: 0 },
            color: (0, 0, 0),
            message: "hello world".to_string(),
        };
        state.process(Message::ChangeColor(255, 0, 255));
        state.process(Message::Echo(String::from("hello world")));
        state.process(Message::Move(（3）));
        state.process(Message::Quit);
        assert_eq!(state.color, (255, 0, 255));
        assert_eq!(state.position.x, 10);
        assert_eq!(state.position.y, 15);
        assert_eq!(state.quit, true);
        assert_eq!(state.message, "hello world");
    }
}', '（1）Point；（2）s；（3）Point { x: 10, y: 15 }', '解析：（1）从Message枚举的定义和后续process方法的实现可以看出，Move变体需要关联一个Point结构体作为参数。在State结构体的move_position方法中也明确接收Point类型参数，因此这里应该填写Point。（2）在process方法的匹配分支中，Message::Echo(s)已经将字符串解构到变量s中，而echo方法接收一个String类型参数。由于s已经是String类型（由Echo(String)定义），直接传入即可。（3）根据测试断言assert_eq!(state.position.x,10)和assert_eq!(state.position.y,15)，这里需要创建一个Point实例，其x值为10，y值为15。同时结合Message::Move变体的定义，它需要接收一个Point类型的参数。'),
	(319, 21, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let opt:Option<String> = Some(String::from("hello"));
    match opt {
        Some(s) => println!("{}", s),
        None => {}
    };
    println!("{:?}",opt);
}
这段代码能否通过编译，如果能，输出什么，如果不能，简述原因并给出解决方法。', '不能编译', '原因：Some(s)会尝试将opt中的String所有权转移到变量s中。由于String未实现Copy trait，所有权转移后，opt将变为未初始化状态，后续的println!("{:?}",opt)会尝试访问已移动的值，违反了所有权规则。
解决方法：通过匹配&opt，将s变为&String类型：
fn main() {
    let opt:Option<String> = Some(String::from("hello"));
    match &opt {
        Some(s) => println!("{}", s),
        None => {}
    };
    println!("{:?}",opt);
}'),
	(320, 21, '编程题', '设计一个FileType枚举，包含Text（携带字符串内容）、Image（携带宽高像素和格式字符串）两种文件类型。实现方法info返回文件摘要（如"Text(42 chars)"或"Image(800x600,PNG)"）。用match或if let实现逻辑。', '#[derive(Debug)]
enum FileType {
    Text(String),
    Image(u32, u32, String), 
}
impl FileType {
    fn info(&self) -> String {
        match self {
            FileType::Text(content) => format!("Text({} chars)", content.len()),
            FileType::Image(width, height, format) => {
                format!("Image({}x{}, {})", width, height, format)
            }
        }
    }
}
fn main() {
    let file1 = FileType::Text("Hello, Rust!".to_string());
    let file2 = FileType::Image(800, 600, "PNG".to_string());
    println!("{:?}: {}", file1, file1.info());
    println!("{:?}: {}", file2, file2.info());
}', '无'),
	(321, 22, '选择题', '以下哪个说法是错误的？
选项：A.每个分支必须返回相同类型|B..=运算符用于匹配开区间|C.可以使用_通配符匹配所有情况|D.分支必须使用=>分隔符', 'B', '解析：..=运算符用于匹配闭区间，例如1..=5匹配1、2、3、4、5这五个值。'),
	(322, 22, '简答题', '解释Rust中match表达式的穷尽性要求，并举例说明。', 'Rust要求match表达式必须覆盖所有可能的情况，这就是穷尽性要求。如果编译器发现有遗漏的情况，会报错。
示例：
enum Status {
    Active,
    Inactive,
    Pending,
}
fn main() {
    let status = Status::Active;
    match status {
        Status::Active => println!("Active"),
        Status::Inactive => println!("Inactive"),
        // 缺少 Status::Pending 分支，编译器会报错
    }
}
解析：穷尽性要求确保代码的完整性和安全性，防止运行时出现未处理的情况。', '无'),
	(323, 22, '填空题', '请补全下列 Rust 代码的空白处，实现指定的功能。
#[derive(Debug)]
enum Message {
    Quit,
    Move { x: i32, y: i32 },
    Write(String),
    ChangeColor(i32, i32, i32),
}
fn main() {
    let msg = Message::Move { x: 10, y: 20 };
    match &msg {
        Message::Quit => println!("Quit"),
        // 填空1：使用结构体解构模式，从 Move 变体中提取 x 和 y 字段
        Message::Move {   (1)   } => println!("Move to ({}, {})", x, y),
        Message::Write(text) => println!("Text: {}", text),
        Message::ChangeColor(r, g, b) => println!("Color: RGB({}, {}, {})", r, g, b),
    }
    // 填空2：使用 if let 和结构体解构，只处理 Move 消息并提取坐标
    if let Message::Move {   (2)   } = msg {
        println!("Moving to ({}, {})", x, y);
    }
    // 填空3：使用 while let 和枚举解构，从迭代器中提取 Some 值
    let mut numbers = vec![1, 2, 3, 4, 5].into_iter();
    while   (3)   {
        println!("Number: {}", num);
    }
}', '（1）x, y；（2）x, y；（3）let Some(num) = numbers.next()', '无'),
	(324, 22, '阅读题', '阅读下面代码，回答问题。
fn main() {
    let tuple = (1, "hello", 3.14);
    match tuple {
        (1, s, f) => println!("First is 1, string: {}, float: {}", s, f),
        (x, _, _) if x > 5 => println!("First number is greater than 5: {}", x),
        (_, _, f) if f < 0.0 => println!("Float is negative: {}", f),
        _ => println!("Default case"),
    }
    let array = [1, 2, 3, 4, 5];
    match array {
        [first, second, ..] => println!("First: {}, Second: {}", first, second),
        [..] => println!("Empty array"),
    }
}
1）当 tuple 为 (1, "hello", 3.14) 时，程序输出什么？
2）当 tuple 为 (10, "world", -2.5) 时，程序输出什么？
3）解释 [first, second, ..] 模式的含义。', '1）First is 1, string: hello, float: 3.14；2）First number is greater than 5: 10；3）这个模式匹配数组的前两个元素，并将它们分别绑定到 first 和 second 变量，.. 忽略剩余的所有元素。', '无'),
	(325, 22, '编程题', '设计一个 Rust 程序，实现以下功能。
定义一个枚举 Shape，包含 Circle(f64)、Rectangle(f64, f64)、Triangle(f64, f64, f64) 三个变体；
实现一个函数 calculate_area(shape: &Shape) -> f64，使用 match 表达式计算不同图形的面积；
在主函数中创建不同的图形实例，并计算它们的面积；
使用 if let 语句检查特定类型的图形并输出其属性。
要求：
使用模式匹配处理不同情况；
实现正确的面积计算公式；
展示 match、if let 和模式绑定的使用。', '#[derive(Debug)]
enum Shape {
    Circle(f64),
    Rectangle(f64, f64),
    Triangle(f64, f64, f64),
}

fn calculate_area(shape: &Shape) -> f64 {
    match shape {
        // 圆形面积：πr²
        Shape::Circle(radius) => std::f64::consts::PI * radius * radius,
        // 矩形面积：长×宽
        Shape::Rectangle(width, height) => width * height,
        // 三角形面积：海伦公式
        Shape::Triangle(a, b, c) => {
            let s = (a + b + c) / 2.0;
            // 海伦公式：√[s(s-a)(s-b)(s-c)]，添加微小值避免浮点误差导致的负数开方
            (s * (s - a) * (s - b) * (s - c)).max(0.0).sqrt()
        }
    }
}

fn main() {
    // 创建不同图形实例
    let shapes = vec![
        Shape::Circle(3.0),          // 半径3的圆
        Shape::Rectangle(4.0, 5.0),  // 长4宽5的矩形
        Shape::Triangle(3.0, 4.0, 5.0), // 3-4-5直角三角形
        Shape::Triangle(2.0, 2.0, 2.0), // 边长2的等边三角形
    ];

    // 遍历计算面积并输出
    for (idx, shape) in shapes.iter().enumerate() {
        let area = calculate_area(shape);
        println!("图形{}: {:?} - 面积: {:.2}", idx + 1, shape, area);

        // 使用if let检查特定类型图形并输出属性
        if let Shape::Circle(r) = shape {
            println!("  → 该图形是圆形，半径: {:.1}", r);
        }
        if let Shape::Rectangle(w, h) = shape {
            println!("  → 该图形是矩形，尺寸: {:.1} × {:.1}", w, h);
        }
        if let Shape::Triangle(a, b, c) = shape {
            println!("  → 该图形是三角形，三边长: {:.1}, {:.1}, {:.1}", a, b, c);
        }
    }
}', '解析：
1. 枚举定义：Shape枚举包含三种图形变体，分别关联计算面积所需的核心数据（圆形存半径、矩形存长宽、三角形存三边长），并派生Debug trait用于打印。
2. 面积计算函数：
   - 圆形：使用std::f64::consts::PI获取高精度π，按公式πr²计算；
   - 矩形：直接用长宽乘积，模式匹配中通过width、height绑定变体中的两个值；
   - 三角形：实现海伦公式，先算半周长s，再通过开方计算面积，添加.max(0.0)避免浮点误差导致的负数开方问题。
3. 主函数逻辑：
   - 创建图形实例集合，覆盖不同场景；
   - 遍历集合时，通过match表达式的模式绑定提取各图形的属性，计算并打印面积；
   - 用if let语句针对性检查每种图形类型，提取属性并输出，体现“单分支模式匹配”的简洁性，避免冗余的match全分支覆盖。
4. 核心知识点体现：match穷尽性匹配（覆盖所有枚举变体）、模式绑定（提取变体关联数据）、if let简化匹配（仅关注特定变体）。'),
	(326, 22, '选择题', '以下关于Rust中模式匹配的说法，正确的是（）
选项：A.match表达式无需覆盖枚举所有成员，未匹配的成员会被自动忽略|B.使用|运算符可以在单个match分支中匹配多个不同的模式|C..=运算符只能用于匹配整数类型的闭区间范围|D.if let表达式可以替代所有match表达式的使用场景', 'B', '解析：A：错误，Rust中的match表达式要求必须穷尽所有可能的情况，否则会编译错误，不能自动忽略未匹配的成员；B：正确，|运算符允许在单个match分支中指定多个模式，只要匹配其中一个模式，该分支就会执行（如match num {1|3|5 => println!("奇数"), ...}）；C：错误，..=运算符不仅可以匹配整数类型，还可以匹配字符等实现了Ord trait的类型（如''a''..=''z''匹配所有小写字母）；D：错误，if let适用于只需要处理一种情况的场景（如仅关心Option的Some变体），而match适用于需要处理多种情况的场景（如穷尽枚举所有变体），两者不能完全替代。'),
	(327, 22, '简答题', '简述Rust中匹配守卫（match guard）的作用，并举例说明。', '匹配守卫是位于match分支模式之后的额外if条件，用于对模式匹配进行进一步的约束——当模式本身匹配成功后，还需满足if条件，该分支才会执行。它能让模式匹配更灵活，处理模式无法直接表达的复杂逻辑（如范围判断、值运算等）。
示例：
enum Number {
    Int(i32),
    Float(f64),
}
fn main() {
    let num = Number::Int(5);
    match num {
        // 模式匹配Int变体，守卫条件筛选正整数
        Number::Int(n) if n > 0 => println!("正整数: {}", n),
        // 匹配所有其他Int变体
        Number::Int(n) => println!("非正整数: {}", n),
        // 匹配Float变体
        Number::Float(f) => println!("浮点数: {}", f),
    }
}
解析：上述代码中，`if n > 0` 即为匹配守卫。当num是Number::Int(n)时，模式先匹配成功，再判断n是否大于0：若满足则执行第一个分支，否则执行第二个分支，实现了“匹配Int变体且值为正”的精准筛选。', '无'),
	(328, 22, '填空题', '填空完成代码。
enum Device<''a> {
    Phone {brand: String, price: u32}, // 手机品牌 价格
    Laptop (&''a str), // 笔记本品牌
}
fn main () {
    let device = Device::Phone { brand: String::from ("Huawei"), price: 5999 };
    // 填空 (1)，匹配 Device::Phone 且 price 在 5000..=8000 的情况
    match device {
        Device::Phone { brand, price:  (1)  } => println!("高端手机：{}，价格 {} 元", brand, price), 
        Device::Phone { brand, price } => println!("普通手机：{}，价格 {} 元", brand, price),
        _=>println!("笔记本"),
    }
    let device=Device::Laptop("Apple");
    // 填空 (2)，利用 matches! 判断 device 的笔记本品牌是否为 "Apple"
    assert!(matches!(  (2)  ));
}', '（1）price@5000..=8000；（2）device, Device::Laptop("Apple")', '解析：（1）使用@运算符实现“模式绑定+范围筛选”：既通过5000..=8000限定价格范围，又将匹配到的价格值绑定到price变量，方便后续打印；若仅用5000..=8000，虽能筛选范围，但无法获取具体价格值。（2）matches!宏接收“表达式+模式”两个参数，判断表达式是否匹配指定模式；此处需检查device是否为Device::Laptop且品牌为"Apple"，故填入device和对应的模式，宏返回true时断言成立。'),
	(329, 22, '阅读题', '阅读以下程序，回答问题。
enum Shape {
    Circle(f64), // 半径
    Rectangle(f64, f64), // 长、宽
    Triangle(f64, f64, f64), // 三条边长
}
fn main() {
    let shape = Shape::Triangle(3.0, 4.0, 5.0);
    let min_length = 2.0;
    match shape {
        Shape::Circle(r) if r > min_length => println!("大圆形，半径：{}", r),
        Shape::Rectangle(l, w) => {
            if l == w {
                println!("正方形，边长：{}", l);
            }
        }
    }
}
问题：(1)这段代码存在哪些错误？(2)如何修正这些错误？', '(1)代码存在两个核心错误：①match表达式未满足“穷尽性要求”——缺少对“Shape::Circle中半径≤min_length”和“Shape::Triangle”的匹配分支，编译器会因未覆盖所有枚举变体报错；②Shape::Rectangle分支中，若l≠w（如长4、宽5），分支内无任何逻辑（既不打印也无返回），虽不报错但存在逻辑漏洞。
(2)修正方案：补充所有未匹配分支，完善Rectangle分支逻辑：
enum Shape {
    Circle(f64),
    Rectangle(f64, f64),
    Triangle(f64, f64, f64),
}
fn main() {
    let shape = Shape::Triangle(3.0, 4.0, 5.0);
    let min_length = 2.0;
    match shape {
        // 补充Circle小半径分支
        Shape::Circle(r) if r > min_length => println!("大圆形，半径：{}", r),
        Shape::Circle(r) => println!("小圆形，半径：{}", r),
        // 完善Rectangle分支，处理l≠w情况
        Shape::Rectangle(l, w) => {
            if l == w {
                println!("正方形，边长：{}", l);
            } else {
                println!("长方形，长：{}，宽：{}", l, w);
            }
        }
        // 补充Triangle分支
        Shape::Triangle(a, b, c) => println!("三角形，三边长：{}, {}, {}", a, b, c),
    }
}', '无'),
	(330, 22, '编程题', '编写一个Rust函数，实现以下功能：
接收一个Data枚举类型的参数，该枚举定义如下：
enum Data {
Int (i32),
Str (String),
Pair (i32, i32), // (a, b)
}
函数需要：若为Data::Int(n)，判断n是否是3..=7范围内的奇数，是则返回"int:odd in range"，否则返回"int:other"；若为Data::Str(s)，判断s是否以"rust"开头（不区分大小写），是则返回"str:starts with rust"，否则返回"str:other"；若为Data::Pair(a,b)，使用if let提取a和b，若a+b>10且a<b，返回"pair:valid"，否则返回"pair:invalid"。
要求：使用模式匹配中的范围模式、匹配守卫、if let等知识点。', 'enum Data {
    Int(i32),
    Str(String),
    Pair(i32, i32),
}
fn check_data(data: Data) -> &''static str {
    match data {
        // 处理Int：范围模式（3..=7）+匹配守卫（奇数）
        Data::Int(n @ 3..=7) if n % 2 != 0 => "int: odd in range",
        // 处理所有其他Int情况
        Data::Int(_) => "int: other",

        // 处理Str：匹配守卫（不区分大小写判断前缀）
        Data::Str(s) if s.to_lowercase().starts_with("rust") => "str: starts with rust",
        Data::Str(_) => "str: other",

        // 处理Pair：用if let提取a和b，再判断条件
        Data::Pair(a, b) => {
            if let (a_val, b_val) = (a, b) {
                if a_val + b_val > 10 && a_val < b_val {
                    "pair: valid"
                } else {
                    "pair: invalid"
                }
            } else {
                "pair: invalid"
            }
        }
    }
}
// 测试用例验证
fn main() {
    assert_eq!(check_data(Data::Int(5)), "int: odd in range"); // 3..=7且奇数
    assert_eq!(check_data(Data::Int(6)), "int: other"); // 3..=7但偶数
    assert_eq!(check_data(Data::Str(String::from("RustLang"))), "str: starts with rust"); // 首字母大写仍匹配
    assert_eq!(check_data(Data::Str(String::from("Python"))), "str: other"); // 不匹配前缀
    assert_eq!(check_data(Data::Pair(3, 8)), "pair: valid"); // 3+8=11>10且3<8
    assert_eq!(check_data(Data::Pair(5, 5)), "pair: invalid"); // 5=5不满足a<b
}', '解析：1. Int处理：用`n @ 3..=7`将范围匹配的值绑定到n，再通过`n%2!=0`守卫筛选奇数，实现“范围+奇偶”双重判断；2. Str处理：通过`to_lowercase()`统一大小写后，用`starts_with`判断前缀，匹配守卫处理字符串复杂逻辑；3. Pair处理：用if let解构a和b（虽直接用a、b也可，此处为演示if let用法），再判断“和>10且a<b”，符合题目对if let的使用要求；4. 所有分支覆盖完整，无遗漏情况，符合match穷尽性要求。'),
	(331, 22, '选择题', '在Rust的match表达式中，若要确保覆盖所有可能的模式（即满足"穷尽性"要求），通常需要使用哪种模式处理剩余未匹配的情况？
选项：A:|运算符|B:_通配符|C:ref引用模式|D:..忽略符', 'B', '解析：A：|运算符用于“单分支匹配多个模式”（如`1|2|3 => ...`），无法覆盖所有剩余情况；B：_通配符是Rust中专门用于“匹配所有未被其他分支覆盖的情况”的模式，如`match num {1=>..., 2=>..., _=>...}`，是保证match穷尽性的常用方式，且不会绑定任何值；C：ref用于“在模式中创建引用绑定”（如`Point {x: ref x_ref, ..}`），与穷尽性处理无关；D：..用于“忽略结构体/元组的剩余字段”（如`(first, ..)`忽略元组后续字段），不用于覆盖所有剩余模式。'),
	(332, 22, '简答题', '列举Rust中模式匹配的至少5种使用场景，并简要说明其作用。', '1. **match表达式**：最核心的模式匹配场景，用于穷尽处理所有可能情况（如枚举变体、值范围等），编译器会检查穷尽性，确保无遗漏。例如`match opt {Some(x)=>x, None=>0}`处理Option类型。
2. **if let表达式**：简化“仅关心一种模式”的场景，避免冗余的match分支。例如`if let Some(x) = opt {println!("值：{}",x)}`仅处理Option的Some变体。
3. **while let循环**：当模式匹配成功时持续执行循环，适用于“处理迭代器直到特定条件”的场景。例如`while let Some(x) = iter.next() {println!("{}",x)}`遍历迭代器直到None。
4. **let语句解构**：通过模式绑定变量，支持元组、结构体、枚举等类型的解构。例如`let (x,y) = (1,2)`解构元组，`let Point {x,y} = Point {x:3,y:4}`解构结构体。
5. **函数参数解构**：在函数定义时直接解构输入参数，简化函数内代码。例如`fn print_point((x,y): (i32,i32)) {println!("({}, {})",x,y)}`接收元组参数并直接解构。
6. **for循环遍历**：遍历集合时绑定元素（或索引+元素），本质是模式匹配。例如`for (idx, val) in vec.iter().enumerate() {println!("索引{}：{}",idx,val)}`解构迭代器的枚举结果。', '无'),
	(333, 22, '填空题', '填空完成代码。
let tup = (10,20,30);
let (a,_,  (1)  ) = tup;
println!("a={},c={}",a,c); // 输出：a=10,c=30', '（1）c', '解析：元组解构模式中，`_`用于“忽略单个位置的 value”，变量名用于“绑定对应位置的 value”。本题需将元组第三个元素（30）绑定到变量c，因此空白处填c，解构后a=10、c=30，符合输出要求。'),
	(334, 22, '阅读题', '阅读以下程序，回答问题。
fn main() {
    let data = (Some(10),"hello",3);
    // 解构元组并匹配内部值
    match data {
        (Some(n),s,3) if n > 5 => {
            println!("n={},s={}",n,s);
        }
        (None,_,_) => println!("第一元素是None"),
        (_,_,x) => println!("第三元素是{}",x),
    }
    // 单分支多模式匹配
    let num = 5;
    match num {
       1|3|5|7 => println!("奇数"),
       2|4|6|8 => println!("偶数"),
        _ => println!("其他数字"),
}
}
问题：（1）n与s的值是什么？（2）最后打印出的是奇数、偶数还是其他数字？', '（1）n=10，s="hello"；（2）奇数。
解析：（1）data是元组(Some(10),"hello",3)，match第一个分支的模式为(Some(n),s,3)：元组第三元素为3（匹配）、第一个元素是Some(n)（绑定n=10），且守卫条件n>5（10>5成立），因此分支匹配成功，输出n=10、s="hello"；后续分支因已匹配成功不再执行。（2）num=5，match第一个分支用|运算符匹配“1、3、5、7”四个模式，5命中该模式，因此打印“奇数”。', '无'),
	(335, 22, '编程题', '定义一个枚举Number，包含Int(i32)、Float(f64)、Text(String)三个变体。编写一个Rust函数，通过模式匹配完成以下操作：
（1）若为Int(x)：若x是偶数，返回"偶数整数:x"；若为奇数，返回"奇数整数:x"；
（2）若为Float(y)：若y大于等于0，返回"非负浮点数:y"；否则返回"负浮点数:y"；
（3）若为Text(s)：若s可解析为整数（i32），返回"可转为整数:s"；否则返回"纯文本:s"。', 'enum Number {
    Int(i32),
    Float(f64),
    Text(String),
}
fn process_number(n: Number) -> String {
    match n {
        // 处理Int变体：用匹配守卫判断奇偶
        Number::Int(x) => {
            if x % 2 == 0 {
                format!("偶数整数:{}", x)
            } else {
                format!("奇数整数:{}", x)
            }
        }
        // 处理Float变体：用匹配守卫判断正负
        Number::Float(y) => {
            if y >= 0.0 {
                format!("非负浮点数:{}", y)
            } else {
                format!("负浮点数:{}", y)
            }
        }
        // 处理Text变体：嵌套match解析整数
        Number::Text(s) => {
            match s.parse::<i32>() {
                Ok(_) => format!("可转为整数:{}", s),
                Err(_) => format!("纯文本:{}", s),
            }
        }
    }
}
// 测试用例验证功能
fn main() {
    let n1 = Number::Int(7);
    let n2 = Number::Float(-3.14);
    let n3 = Number::Text("123".to_string());
    let n4 = Number::Text("hello".to_string());

    println!("{}", process_number(n1)); // 输出：奇数整数:7
    println!("{}", process_number(n2)); // 输出：负浮点数:-3.14
    println!("{}", process_number(n3)); // 输出：可转为整数:123
    println!("{}", process_number(n4)); // 输出：纯文本:hello
}', '解析：1. Int处理：通过`x%2==0`判断奇偶，用format!生成带变量的返回字符串；2. Float处理：通过`y>=0.0`判断正负，覆盖所有浮点数情况；3. Text处理：嵌套match调用`s.parse::<i32>()`，根据Result的Ok/Err变体判断是否可解析为整数，符合“模式匹配处理嵌套类型”的场景；4. 所有枚举变体均被覆盖，满足match穷尽性要求，无编译错误风险。'),
	(336, 22, '选择题', '关于match的穷尽性要求，以下说法正确的是（）
选项：A.编译器允许忽略部分枚举变体|B.必须覆盖所有可能值，否则编译错误|C.使用if let可绕过穷尽性检查|D.仅当匹配整数时需穷尽所有值', 'B', '解析：A：错误，Rust编译器对match表达式的穷尽性要求严格，若枚举存在未匹配的变体，会直接编译报错，不允许忽略；B：正确，无论是枚举、整数、字符等类型，match都需覆盖所有可能的情况（如整数可用_通配符覆盖剩余值，枚举需覆盖所有变体），否则编译错误；C：错误，if let是“单分支模式匹配”，本身不涉及“穷尽性”概念（仅处理一种情况），并非“绕过”match的穷尽性检查；D：错误，穷尽性要求适用于所有可匹配的类型，如枚举（必须覆盖所有变体）、字符（可用_覆盖剩余字符）等，并非仅整数。'),
	(337, 22, '选择题', '如何从Option<i32>中提取值并绑定到变量（）
选项：A.match opt { Some => x }|B.match opt { Some(x) => ... }|C.match opt { x if Some => ... }|D.match opt { _ => x }', 'B', '解析：A：错误，缺少“模式绑定”，Some变体后未指定变量名，无法提取内部值；B：正确，`Some(x)`是Option类型的标准解构模式，可将Some内部的i32值绑定到变量x，后续可在分支中使用x；C：错误，“x if Some”语法无效，守卫条件需是布尔表达式（如`Some(x) if x>5`），且无法直接用Some作为条件；D：错误，_是通配符模式，匹配所有情况但不绑定任何值，无法提取Option内部的x。'),
	(338, 22, '简答题', '比较&和ref在模式中的使用场景。', '&和ref均用于处理“引用”，但核心场景和作用方向不同：
1. **&在模式中**：用于“解构已有的引用类型”，即当匹配的表达式本身是引用时，用&提取引用指向的值。例如：
   let opt: Option<&i32> = Some(&5);
   match opt {
       Some(&x) => println!("x: {}", x), // &解构引用，x绑定为5（i32类型）
       None => (),
   }
   此处opt的Some变体关联&i32类型，用&x解构后，x获取的是引用指向的具体值（5），而非引用本身。

2. **ref在模式中**：用于“在匹配时创建新的引用”，即当表达式是值类型时，用ref避免所有权转移，同时创建引用绑定。例如：
   let point = Point { x: 3, y: 4 };
   match point {
       Point { x: ref x_ref, .. } => println!("x_ref: {}", x_ref), // x_ref是&i32类型
   }
   此处point是值类型，用ref x_ref创建x字段的不可变引用，避免point的所有权被转移（若直接写x，则point所有权会移动到x）。

核心区别：&是“解构已有引用”，输入是引用、输出是值；ref是“创建新引用”，输入是值、输出是引用。两者可组合使用（如&ref），处理嵌套引用场景。', '无'),
	(340, 22, '填空题', '填空完成代码。
fn check_value(n: u32) -> &''static str {
    match n {
        ___(1)___ => "个位数", 
        10..=99 => "两位数",
        100..=999 => "三位数",
        ___(2)___ => "超大数", 
    }
}
fn main() {
    println!("{}", check_value(5));   // 输出"个位数"
    println!("{}", check_value(1000)); // 输出"超大数"
}', '（1）0..=9；（2）_', '解析：（1）“个位数”对应0~9的整数范围，用闭区间模式`0..=9`匹配，覆盖所有个位数情况；（2）`_`是通配符模式，匹配所有未被其他分支覆盖的情况（如1000及以上的整数），确保match满足穷尽性要求，避免编译错误。'),
	(341, 22, '阅读题', '阅读以下程序，回答问题。
enum Message {
    Quit,
    Move { x: i32, y: i32 },
    Write(String),
}
fn process_message(msg: Message) {
    match msg {
        Message::Quit => println!("退出程序"),
        Message::Move { x, y } if x == y => println!("对角移动"),
        Message::Move { x, y } => println!("移动到 ({}, {})", x, y),
        Message::Write(text) => println!("文本: {}", text),
    }
}
fn main() {
    process_message(Message::Move { x: 5, y: 5 });
    process_message(Message::Write("Hello".into()));
}
问题：程序的输出是什么。', '输出：对角移动\n文本: Hello
解析：1. 第一个process_message调用传入`Message::Move {x:5,y:5}`：match先匹配`Message::Move {x,y} if x==y`分支——模式匹配成功且x==y（5==5），因此打印“对角移动”；2. 第二个调用传入`Message::Write("Hello".into())`：匹配`Message::Write(text)`分支，解构text为"Hello"并打印“文本: Hello”；两个分支均匹配成功，无未处理情况。', '无'),
	(342, 22, '编程题', '编写一段代码，实现以下要求。
实现文件读取函数，处理不同错误情况：文件不存在、权限不足、读取失败、空文件。
要求：
1.返回Result<String, FileError>枚举；
2.使用模式守卫区分错误类型；
3.空文件返回特殊错误变体。', '// 定义自定义错误枚举，覆盖所有错误情况
enum FileError {
    NotFound,       // 文件不存在
    PermissionDenied, // 权限不足
    ReadFailed,     // 读取失败
    EmptyFile,      // 空文件
}
// 模拟文件读取函数，返回Result<String, FileError>
fn read_file(path: &str) -> Result<String, FileError> {
    // 模拟不同路径对应的读取结果（实际场景需调用std::fs::read_to_string）
    match path {
        "missing.txt" => Err(FileError::NotFound),          // 模拟文件不存在
        "restricted.txt" => Err(FileError::PermissionDenied),// 模拟权限不足
        "corrupt.txt" => Err(FileError::ReadFailed),        // 模拟读取失败
        "empty.txt" => Ok("".to_string()),                 // 模拟空文件（先返回Ok空字符串）
        _ => Ok("Rust 模式匹配示例内容".to_string()),       // 模拟正常读取
    }
}
// 处理读取结果，用模式守卫区分空文件
fn handle_file_result(path: &str) {
    match read_file(path) {
        // 模式守卫：若Ok的内容为空，转为EmptyFile错误
        Ok(content) if content.is_empty() => {
            println!("处理结果：{:?}", FileError::EmptyFile);
        }
        // 正常读取成功
        Ok(content) => {
            println!("读取成功，内容长度：{}字节", content.len());
        }
        // 匹配所有错误变体
        Err(FileError::NotFound) => println!("处理结果：文件不存在"),
        Err(FileError::PermissionDenied) => println!("处理结果：权限不足"),
        Err(FileError::ReadFailed) => println!("处理结果：读取失败"),
        Err(FileError::EmptyFile) => println!("处理结果：空文件"),
    }
}
// 测试不同场景
fn main() {
    handle_file_result("missing.txt");    // 输出：处理结果：文件不存在
    handle_file_result("empty.txt");      // 输出：处理结果：EmptyFile
    handle_file_result("normal.txt");     // 输出：读取成功，内容长度：18字节
}
', '解析：1. 定义FileError枚举覆盖四种错误情况，read_file函数模拟不同路径的读取结果；2. 核心逻辑在handle_file_result：通过`Ok(content) if content.is_empty()`的模式守卫，将“读取到空字符串”的Ok结果转为EmptyFile错误，实现“空文件返回特殊错误”的要求；3. 所有错误变体均被匹配，满足match穷尽性，同时用模式守卫处理了“空文件”这一特殊成功场景，符合题目对模式守卫的使用要求。');


--
-- TOC entry 4954 (class 0 OID 0)
-- Dependencies: 230
-- Name: questions_id_seq; Type: SEQUENCE SET; Schema: rust_memory_agent; Owner: postgres
--

SELECT pg_catalog.setval('rust_memory_agent.questions_id_seq', 535, true);


--
-- TOC entry 4799 (class 2606 OID 65625)
-- Name: questions questions_pkey; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.questions
    ADD CONSTRAINT questions_pkey PRIMARY KEY (id);


--
-- TOC entry 4796 (class 1259 OID 65631)
-- Name: idx_q_knowledge; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_q_knowledge ON rust_memory_agent.questions USING btree (knowledge_id);


--
-- TOC entry 4797 (class 1259 OID 65632)
-- Name: idx_question_type; Type: INDEX; Schema: rust_memory_agent; Owner: postgres
--

CREATE INDEX idx_question_type ON rust_memory_agent.questions USING btree (question_type);


--
-- TOC entry 4800 (class 2606 OID 65626)
-- Name: questions fk_question_knowledge; Type: FK CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.questions
    ADD CONSTRAINT fk_question_knowledge FOREIGN KEY (knowledge_id) REFERENCES rust_memory_agent.knowledge_points_for_practice(id) ON DELETE RESTRICT;


-- Completed on 2025-12-14 16:34:18

--
-- PostgreSQL database dump complete
--


