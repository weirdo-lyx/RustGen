-- 创建用户表的SQL脚本
-- 执行前请确保已连接到正确的数据库

-- 创建schema（如果不存在）
CREATE SCHEMA IF NOT EXISTS rust_memory_agent;

-- 创建用户表
CREATE TABLE IF NOT EXISTS rust_memory_agent.users (
    phone VARCHAR(20) PRIMARY KEY,
    password_hash VARCHAR(255) NOT NULL,
    nickname VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    last_login TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT TRUE NOT NULL
);

-- 添加表注释
COMMENT ON TABLE rust_memory_agent.users IS '用户表：存储用户基本信息和认证数据';
COMMENT ON COLUMN rust_memory_agent.users.phone IS '手机号（用户唯一标识，作为主键）';
COMMENT ON COLUMN rust_memory_agent.users.password_hash IS '密码哈希值（使用SHA-256+Base64加密）';
COMMENT ON COLUMN rust_memory_agent.users.nickname IS '用户昵称（可选）';
COMMENT ON COLUMN rust_memory_agent.users.created_at IS '注册时间（自动记录用户创建时间）';
COMMENT ON COLUMN rust_memory_agent.users.last_login IS '最后登录时间（记录用户最近一次登录时间）';
COMMENT ON COLUMN rust_memory_agent.users.is_active IS '账户状态（True：启用，False：禁用）';

-- 创建索引（如果需要）
CREATE INDEX IF NOT EXISTS idx_users_phone ON rust_memory_agent.users(phone);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON rust_memory_agent.users(created_at);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON rust_memory_agent.users(is_active);

-- 提示：执行完成后，可以运行以下查询验证表是否创建成功
-- SELECT * FROM rust_memory_agent.users LIMIT 0;