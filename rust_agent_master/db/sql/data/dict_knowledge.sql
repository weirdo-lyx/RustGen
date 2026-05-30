--
-- PostgreSQL database dump
--



-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-12-14 16:33:00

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
-- TOC entry 223 (class 1259 OID 57388)
-- Name: dict_knowledge; Type: TABLE; Schema: rust_memory_agent; Owner: postgres
--

CREATE TABLE rust_memory_agent.dict_knowledge (
    knowledge_id integer NOT NULL,
    knowledge_name character varying(100) NOT NULL,
    knowledge_description character varying(500)
);


ALTER TABLE rust_memory_agent.dict_knowledge OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 57387)
-- Name: dict_knowledge_knowledge_id_seq; Type: SEQUENCE; Schema: rust_memory_agent; Owner: postgres
--

CREATE SEQUENCE rust_memory_agent.dict_knowledge_knowledge_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE rust_memory_agent.dict_knowledge_knowledge_id_seq OWNER TO postgres;

--
-- TOC entry 4952 (class 0 OID 0)
-- Dependencies: 222
-- Name: dict_knowledge_knowledge_id_seq; Type: SEQUENCE OWNED BY; Schema: rust_memory_agent; Owner: postgres
--

ALTER SEQUENCE rust_memory_agent.dict_knowledge_knowledge_id_seq OWNED BY rust_memory_agent.dict_knowledge.knowledge_id;


--
-- TOC entry 4795 (class 2604 OID 57391)
-- Name: dict_knowledge knowledge_id; Type: DEFAULT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.dict_knowledge ALTER COLUMN knowledge_id SET DEFAULT nextval('rust_memory_agent.dict_knowledge_knowledge_id_seq'::regclass);


--
-- TOC entry 4946 (class 0 OID 57388)
-- Dependencies: 223
-- Data for Name: dict_knowledge; Type: TABLE DATA; Schema: rust_memory_agent; Owner: postgres
--

INSERT INTO rust_memory_agent.dict_knowledge (knowledge_id, knowledge_name, knowledge_description) VALUES
	(1, 'let声明不可变变量', '使用let关键字声明默认不可变的变量，支持类型推导或显式指定类型'),
	(2, 'const声明编译期常量', '使用const关键字声明编译期确定值的常量，必须指定类型，生命周期默认为''static'''),
	(3, 'i32类型的范围与使用场景', '32位有符号整数类型，范围-2³¹~2³¹-1，适用于常规整数计算'),
	(4, 'u64类型的范围与使用场景', '64位无符号整数类型，范围0~2⁶⁴-1，适用于非负数值（如计数、ID）'),
	(5, 'f32/f64浮点类型差异', '单精度（f32）与双精度（f64）浮点类型，f64精度更高，默认浮点类型为f64'),
	(6, 'bool类型与布尔运算', '仅含true/false两个值的类型，支持&&（与）、||（或）、!（非）运算'),
	(7, 'char类型与Unicode支持', '表示单个Unicode字符（4字节），用单引号包裹，支持非ASCII字符（如中文、emoji）'),
	(8, '元组的定义与解构', '固定长度的异构数据集合，支持通过let (a, b) = tuple解构访问元素'),
	(9, '数组的定义与索引访问', '固定长度的同构数据集合（如[i32; 5]），通过下标arr[index]访问，索引从0开始'),
	(10, '切片（&[T]）的不可变性', '对数组/ Vec的引用片段，无所有权，长度动态但不可修改，通过&arr[1..3]创建'),
	(11, 'if-else条件表达式', '基于布尔值分支执行，if条件为true执行对应块，可作为表达式返回值'),
	(12, 'loop循环的无限执行与中断', '无条件无限循环，需通过break中断，支持break表达式返回值'),
	(13, 'while循环的条件执行', '先判断条件，为true时执行循环体，条件为false时退出'),
	(14, 'for循环遍历迭代器', '通过for item in iterator遍历迭代器（如数组、Vec、Range），无需手动管理索引'),
	(15, 'Range范围类型的使用', '通过a..b（左闭右开）或a..=b（闭区间）创建范围，常用于for循环遍历'),
	(16, 'match匹配的穷尽性', '模式匹配语法，需覆盖所有可能的变体（如枚举），支持_通配符匹配剩余情况'),
	(17, 'match守卫的条件过滤', '在match分支后添加if条件，进一步过滤该分支的执行场景'),
	(18, 'if let简化单一变体匹配', '仅关注某一个模式的匹配（如Option的Some），避免完整match的冗余'),
	(19, 'while let循环的持续匹配', '持续执行循环体直到模式匹配失败（如持续接收通道消息）'),
	(20, '函数的定义与调用', '通过fn 函数名(参数: 类型) -> 返回类型 { 体 }定义，调用时需传入匹配类型的参数'),
	(21, '函数参数的默认值', '通过 Option 类型模拟默认参数，如fn func(x: Option<i32>)，调用时可传None使用默认值'),
	(22, '函数返回多个值', '通过元组返回多个值，如fn get_values() -> (i32, String)，调用时通过解构获取'),
	(23, '模式匹配的@绑定', '通过@运算符绑定匹配值并验证模式（如范围、结构体字段），兼顾绑定与校验'),
	(24, '结构体更新语法', '用..复用已有结构体字段值，仅显式修改需变更字段，简化新实例创建'),
	(25, '下划线忽略未使用变量', '用_表示忽略未使用的变量或值，避免编译器警告，如let _ = unused_value;'),
	(26, '所有权规则1：唯一所有者', '每个Rust值在某一时刻有且仅有一个所有者（变量）'),
	(27, '所有权规则2：作用域失效释放', '当所有者离开其作用域（如代码块结束），对应的值会被自动释放'),
	(28, '所有权规则3：移动（Move）语义', '赋值或传参时，值的所有权从原变量转移到新变量，原变量不可再使用'),
	(29, 'Copy特质与Copy语义', '实现Copy特质的类型（如基本类型）赋值时会复制值，原变量仍可使用，不转移所有权'),
	(30, 'Clone特质与深拷贝', '实现Clone特质的类型可通过clone()方法深拷贝值，适用于非Copy类型（如String）'),
	(31, '不可变借用（&T）的规则', '通过&创建值的不可变引用，所有者仍保留所有权，多个不可变引用可共存'),
	(32, '可变借用（&mut T）的规则', '通过&mut创建值的可变引用，所有者保留所有权，同一时间仅允许一个可变引用'),
	(33, '借用冲突：可变与不可变互斥', '存在可变引用时，禁止同时存在其他引用（可变/不可变），防止数据竞争'),
	(34, '生命周期标注的基本语法', '通过''a等标识符标注引用的生命周期，如fn func<''a>(x: &''a i32) -> &''a i32'),
	(35, '生命周期省略规则1：参数省略', '函数参数中的引用生命周期会被自动标注（如单参数引用的生命周期默认与返回值关联）'),
	(36, '生命周期省略规则2：返回值省略', '若函数有多个参数引用，返回值引用需显式标注生命周期，无法自动推导'),
	(37, '生命周期省略规则3（方法接收者）', '在结构体/枚举的方法中，&self或&mut self的生命周期会自动关联到返回值的生命周期'),
	(38, '''static生命周期的含义', '表示引用的生命周期贯穿整个程序运行时，常用于字符串字面量（如"hello"）'),
	(39, '字符串切片&str的所有权', '&str是对字符串数据的不可变引用，无所有权，数据存储在静态区或堆区（由String生成）'),
	(40, 'String类型的堆内存管理', 'String是可变的字符串类型，数据存储在堆区，支持动态增删，所有权可转移'),
	(41, 'String与&str的转换', '通过String::as_str()或&string将String转为&str，通过String::from()将&str转为String'),
	(42, 'Box<T>智能指针的作用', '用于在堆内存存储单个值，栈上仅存储指向堆的指针，所有权规则与普通类型一致'),
	(43, 'Box<T>的解引用（Deref）', 'Box<T>实现Deref特质，可通过*自动解引用，无需手动处理指针'),
	(44, 'Rc<T>引用计数智能指针', '单线程下的引用计数指针，通过Rc::clone()增加引用计数，计数为0时释放值'),
	(45, 'Rc<T>的不可变性限制', 'Rc<T>仅支持不可变访问，即使克隆多个引用，也无法直接修改内部值'),
	(46, 'RefCell<T>内部可变性', '在不可变引用下提供内部可变能力，通过borrow()/borrow_mut()动态检查借用规则，线程不安全'),
	(47, 'Rc<T> + RefCell<T>组合使用', '单线程下实现"多所有者+内部可变"，如Rc<RefCell<i32>>'),
	(48, 'Arc<T>原子引用计数', '多线程安全的引用计数指针，通过原子操作保证计数修改的线程安全，性能略低于Rc<T>'),
	(49, 'Cow（Clone-on-Write）智能指针', '写时克隆优化：读数据用不可变引用（&T），修改时才克隆为自有值（T），减少冗余复制'),
	(50, '生命周期约束（T: ''a）', 'T: ''a表示类型T中所有引用的生命周期至少与''a一致，确保T内引用不提前失效'),
	(51, '结构体的定义与实例化', '通过struct 名称 { 字段: 类型 }定义自定义复合类型，实例化时需指定所有字段值'),
	(52, '结构体的元组式定义', '无字段名的结构体（如struct Point(i32, i32)），通过索引访问字段，适用于简单场景'),
	(53, '结构体的单元式定义', '无字段的结构体（如struct Unit），适用于标记类型或实现Trait的空载体'),
	(54, '结构体方法的定义（&self）', '为结构体实现不可变方法，参数为&self，不获取所有权，仅读取数据'),
	(55, '结构体方法的定义（&mut self）', '为结构体实现可变方法，参数为&mut self，不获取所有权，可修改数据'),
	(56, '结构体方法的定义（self）', '为结构体实现获取所有权的方法，参数为self，调用后原结构体不可再使用'),
	(57, '结构体关联函数（无self）', '为结构体实现无需实例的函数（如构造函数），通过Struct::func()调用，用fn func() -> Self定义'),
	(58, '枚举的定义与变体', '通过enum 名称 { 变体1, 变体2(类型), 变体3 { 字段: 类型 } }定义，包含多个可能的取值'),
	(59, 'Option<T>枚举的作用', '标准库枚举，用于表示"有值（Some(T)）"或"无值（None）"，避免空指针问题'),
	(60, 'Option<T>的unwrap()方法', '提取Option<T>中的Some(T)值，若为None则触发panic，适用于确定有值的场景'),
	(61, 'Option<T>的map()方法', '对Option<T>中的Some(T)值执行映射操作（如opt.map(|x| x*2)），None则返回None'),
	(62, 'Result<T, E>枚举的作用', '标准库枚举，用于表示"成功（Ok(T)）"或"失败（Err(E)）"，用于错误处理'),
	(63, 'Result<T, E>的unwrap()/expect()方法', '提取Ok(T)值，Err(E)时unwrap()触发panic，expect()可自定义错误提示'),
	(64, 'Result<T, E>的map()/and_then()方法', 'map()映射Ok(T)值，and_then()链式处理Result（避免嵌套）'),
	(65, 'Trait的定义与方法', '通过trait 名称 { fn 方法(&self); }定义行为接口，包含方法签名（可默认实现）'),
	(66, '为类型实现Trait', '通过impl Trait for Type { fn 方法(&self) { 实现 } }为自定义/标准库类型实现Trait'),
	(67, 'Trait约束的基本语法', '限制泛型参数必须实现某Trait，如fn func<T: Trait>(x: T) { ... }'),
	(68, 'Trait约束的where子句', '复杂Trait约束的简化语法，如fn func<T>(x: T) where T: Trait1 + Trait2 { ... }'),
	(69, 'Trait作为函数参数（隐式推导）', '函数参数为实现某Trait的类型，如fn print(item: impl Display) { println!("{}", item); }'),
	(70, 'Trait作为函数参数（显式标注）', '通过Trait对象（&dyn Trait）传递参数，支持动态分派，如fn print(item: &dyn Display) { ... }'),
	(71, 'Trait作为函数返回值', '返回实现某Trait的类型，需显式标注（如fn new() -> impl Trait { ... }），仅支持单一具体类型'),
	(72, '关联类型（Associated Types）', '在Trait中用type定义内部占位类型，由实现者指定具体类型，简化Trait定义（如Iterator的Item）'),
	(73, '默认泛型类型参数', '为Trait泛型指定默认值（如Add<Rhs=Self>），常见场景自动复用默认值，复杂场景手动指定'),
	(74, '完全限定语法', '用<Type as Trait>::method()明确调用目标实现，解决多Trait/类型同名方法的歧义'),
	(75, '父Trait（Supertraits）', '通过trait Sub: Super声明子Trait依赖父Trait，实现Sub需先实现Super，确保方法调用安全'),
	(76, 'Result<T, E>的?操作符', '简化Result错误传播，?会自动将Err(E)返回，Ok(T)则提取值，仅用于返回Result的函数'),
	(77, 'match处理Result的完整分支', '通过match匹配Ok(T)和Err(E)，需显式处理错误场景，适用于复杂错误逻辑'),
	(78, '自定义错误类型（实现Error Trait）', '通过结构体/枚举定义自定义错误，实现std::error::Error及其依赖Trait（Display、Debug）'),
	(79, 'thiserror crate简化自定义错误', '使用thiserror::Error宏自动生成Error Trait实现，减少样板代码（如#[derive(Error, Debug)]）'),
	(80, 'anyhow crate简化错误处理', '提供anyhow::Result和anyhow::Error，支持快速包装任意错误类型，适用于应用层错误处理'),
	(81, 'panic!宏的使用场景', '触发程序恐慌（终止运行），适用于不可恢复的错误（如逻辑错误、非法状态），避免在库代码中滥用'),
	(82, 'panic与unwrap的区别', 'panic!是直接触发恐慌的宏，unwrap()是Option/Result的方法，内部调用panic!处理None/Err'),
	(83, '错误链的构建与打印', '通过thiserror的#[from]属性构建错误链，使用{:?}打印完整错误栈，便于定位问题'),
	(84, '从标准库错误转换为自定义错误', '通过From Trait实现标准库错误（如std::io::Error）到自定义错误的转换，支持?自动转换'),
	(85, 'Option与Result的相互转换', '通过opt.ok_or(err)将Option转为Result，通过res.ok()将Result转为Option，适用于错误场景切换'),
	(86, 'Error Trait的source()方法', '返回底层错误，构建错误链（如"解析错→IO错→文件不存在"），便于追踪错误根源'),
	(87, '恐慌钩子（Panic Hook）', '用std::panic::set_hook设置自定义恐慌处理函数，可记录日志或执行清理，无法阻止程序终止'),
	(88, '自定义panic信息', '在panic!或unwrap_err()中添加上下文信息，如panic!("无效索引: {}", index)，便于调试'),
	(89, '错误处理策略选择', '库代码应返回Result，应用层可根据场景选择处理或panic，关键操作需显式处理错误'),
	(90, '验证输入避免恐慌', '在调用unwrap()前先验证Option/Result状态（如if let Some(x) = opt { ... }），避免不必要的panic'),
	(91, 'std::thread::spawn创建新线程', '通过thread::spawn(|| { 任务 })创建新线程，返回JoinHandle用于等待线程结束'),
	(92, 'JoinHandle的join()方法', '调用join()等待线程执行完成，获取线程返回值（Result类型，捕获panic）'),
	(93, '线程间通过通道传递消息', '使用std::sync::mpsc::channel()创建单向通道，通过send()发送消息、recv()接收消息'),
	(94, 'mpsc通道的多发送者', '通过mpsc::Sender::clone()创建多个发送者，支持多线程向同一接收者发送消息'),
	(95, 'mpsc通道的接收超时', '使用recv_timeout(Duration)设置接收消息的超时时间，避免线程永久阻塞'),
	(96, 'Mutex<T>的锁定与RAII释放', '通过mutex.lock()获取锁（返回MutexGuard），离开作用域时自动释放，防止死锁'),
	(97, 'RwLock<T>的读写分离', '读写锁，支持多个读锁或一个写锁，读多写少场景下性能优于Mutex<T>'),
	(98, '原子类型（AtomicI32/AtomicBool）', '无需锁即可实现线程安全的基本类型，通过原子操作（如fetch_add()）修改值，性能高'),
	(99, 'async/await的基本语法', '异步编程模型，async fn定义异步函数（返回Future），await等待Future完成，不阻塞线程'),
	(100, 'Future特质的核心方法', 'Future特质的poll(&mut self, cx: &mut Context<''_>) -> Poll<T>方法，决定异步任务是否完成'),
	(101, 'Tokio runtime的使用', '异步运行时，用于执行async任务，通过tokio::main宏初始化，如#[tokio::main] async fn main() { ... }'),
	(102, 'async函数的调用限制', 'async函数必须在异步上下文（如另一个async函数、Tokio runtime）中调用，需配合await使用'),
	(103, '异步通道（tokio::sync::mpsc）', 'Tokio提供的异步通道，支持在async任务间传递消息，send().await和recv().await非阻塞'),
	(104, '异步互斥锁（tokio::sync::Mutex）', 'Tokio提供的异步互斥锁，lock().await获取锁，不阻塞线程，适用于异步任务'),
	(105, 'Send和Sync Trait的深入理解', 'Send标记类型可安全跨线程移动，Sync标记类型可安全跨线程共享引用，多数类型自动实现'),
	(106, '条件变量（Condvar）', '配合Mutex实现线程条件等待：线程等待条件成立（非忙等），另一线程更新后唤醒，减少CPU消耗'),
	(107, '线程局部存储（Thread Local Storage）', '用thread_local!定义线程私有变量，各线程实例独立，适用于存储线程上下文（如计数器）'),
	(108, '多线程并发安全规则', 'Rust通过Send/Sync Trait保证线程安全，自定义类型需确保内部字段满足Send/Sync'),
	(109, '线程池的基本使用', '通过rayon等crate创建线程池，并行处理迭代器任务，如rayon::scope创建作用域线程池'),
	(110, '避免死锁的最佳实践', '按固定顺序获取多个锁、使用try_lock避免永久阻塞、限制锁的持有时间'),
	(111, 'Vec<T>的增删改查', '动态数组类型，支持push()（添加）、pop()（删除末尾）、insert()（插入）、remove()（删除指定索引）'),
	(112, 'HashMap<K,V>的使用', '哈希表类型，存储键值对，通过insert()添加、get()查询、remove()删除，键需实现Hash和Eq Trait'),
	(113, 'BTreeMap<K,V>的排序特性', '基于B树的有序映射，键按自然顺序排列，支持范围查询（如range(a..b)），性能低于HashMap'),
	(114, 'HashSet<T>的去重功能', '基于HashMap的集合类型，存储唯一值，支持insert()（添加，已存在则返回false）、contains()（判断存在）'),
	(115, 'Iterator特质的核心方法', '迭代器的next()方法（返回Option<Item>），遍历到末尾返回None，是所有迭代器操作的基础'),
	(116, '迭代器适配器（map/filter）', '修改迭代器输出的操作，map()映射元素，filter()过滤元素，返回新迭代器（惰性求值）'),
	(117, '消费迭代器（collect/count）', '触发迭代器求值的操作，collect()将元素收集到集合（如iter.collect::<Vec<_>>()），count()统计元素数量'),
	(118, 'String的常用操作', 'push()（添加字符）、push_str()（添加字符串）、replace()（替换子串）、split()（分割字符串）'),
	(119, 'std::fs的文件读取', 'fs::read_to_string(path)读取文件内容为String，fs::read(path)读取为字节数组（Vec<u8>）'),
	(120, 'std::fs的文件写入', 'fs::write(path, content)向文件写入内容（覆盖），fs::OpenOptions支持追加、创建等复杂模式'),
	(121, 'std::io的标准输入输出', 'io::stdin().read_line(&mut s)读取标准输入，io::stdout().write_all(b"hello")写入标准输出'),
	(122, 'Cargo new创建项目', 'cargo new project_name创建新的Rust项目（默认二进制项目），--lib参数创建库项目'),
	(123, 'Cargo build编译项目', 'cargo build编译项目（debug模式），--release参数编译优化的release模式，输出在target目录'),
	(124, 'Cargo run运行项目', 'cargo run编译并运行二进制项目，支持传递命令行参数（如cargo run -- arg1 arg2）'),
	(125, 'Cargo test运行测试', 'cargo test运行项目中的测试用例（标记#[test]的函数），支持过滤测试名（如cargo test test_name）'),
	(126, '声明宏（macro_rules!）', '基于模式匹配的宏，用于生成重复代码，语法如macro_rules! macro_name { ($x:expr) => { $x * 2 }; }'),
	(127, '过程宏（derive宏）', '编译期处理的宏，用于自动为结构体/枚举实现Trait（如#[derive(Debug)]），需单独创建proc-macro库'),
	(128, 'unsafe块的使用场景', '禁用Rust的安全检查，用于操作原始指针、调用unsafe函数、访问联合体等，需手动保证安全性'),
	(129, '原始指针（*const T/*mut T）', '无安全保障的指针类型，需在unsafe块中解引用，不支持自动解引用或生命周期检查'),
	(130, 'FFI（外部函数接口）基础', '通过extern "C" { fn func(); }声明C语言函数，在unsafe块中调用，实现Rust与其他语言交互'),
	(131, '模块系统（mod与use）', '通过mod module_name定义模块，use module_name::item导入模块内容，控制代码组织与可见性'),
	(132, 'pub可见性控制', '通过pub关键字控制模块、结构体、方法的可见性，pub(crate)表示仅当前crate可见'),
	(133, '条件编译（cfg宏）', '根据编译条件选择性编译代码，如#[cfg(debug_assertions)]在debug模式下编译'),
	(134, 'Deref特质与自动解引用', '实现Deref特质的类型（如Box<T>）可自动解引用，如*box_val等价于*(box_val.deref())'),
	(135, 'Drop特质（析构函数）', '实现Drop特质的类型在值离开作用域时自动执行drop()方法，用于释放资源，无需手动调用'),
	(136, '无界生命周期（Unsafe代码中的''static）', '在unsafe代码中可能手动创建生命周期为''static的引用，需确保数据确实长期有效'),
	(137, '联合体（Union）的使用', '不同类型共享同一块内存，需在unsafe块中访问，适用于内存紧凑存储或与C交互，需手动保证类型安全'),
	(138, '函数指针与闭包Trait的区别', '函数指针不捕获环境，实现Fn/FnMut/FnOnce；闭包可捕获环境，按捕获方式实现对应Trait'),
	(139, 'From/Into Trait的自动实现', 'Rust自动为T: From<U>实现U: Into<T>，避免重复编写转换逻辑，From强调来源，Into强调目标'),
	(140, '零成本抽象的理解', 'Rust高级抽象（迭代器、Trait）编译时优化为等效底层代码，无运行时开销，兼顾安全与性能');


--
-- TOC entry 4953 (class 0 OID 0)
-- Dependencies: 222
-- Name: dict_knowledge_knowledge_id_seq; Type: SEQUENCE SET; Schema: rust_memory_agent; Owner: postgres
--

SELECT pg_catalog.setval('rust_memory_agent.dict_knowledge_knowledge_id_seq', 140, true);


--
-- TOC entry 4797 (class 2606 OID 57395)
-- Name: dict_knowledge pk_dict_knowledge; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.dict_knowledge
    ADD CONSTRAINT pk_dict_knowledge PRIMARY KEY (knowledge_id);


--
-- TOC entry 4799 (class 2606 OID 57397)
-- Name: dict_knowledge uq_dict_knowledge_knowledge_name; Type: CONSTRAINT; Schema: rust_memory_agent; Owner: postgres
--

ALTER TABLE ONLY rust_memory_agent.dict_knowledge
    ADD CONSTRAINT uq_dict_knowledge_knowledge_name UNIQUE (knowledge_name);


-- Completed on 2025-12-14 16:33:01

--
-- PostgreSQL database dump complete
--



