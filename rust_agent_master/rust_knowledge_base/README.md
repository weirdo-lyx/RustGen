# Rust Knowledge Base Schema

当前知识库主文件为 `rust_docs_sample.json`，面向“检索可靠性门控 + 三路生成”方案设计，推荐每条知识至少包含以下字段：

- `id`: 文档唯一标识
- `title`: 知识标题
- `content`: 核心解释文本
- `code`: 对应 Rust 示例代码
- `tags`: 主题标签列表
- `category`: 问题类型，如 `definition`、`usage`、`error_debug`、`comparison`
- `difficulty`: 难度，如 `beginner`、`intermediate`、`advanced`
- `source`: 知识来源，如官方文档、Rust Book、课程资料
- `chapter`: 所属知识章节，用于过滤和统计
- `keywords`: 显式检索关键词，优先用于门控评分
- `related_topics`: 相关知识点列表
- `error_types`: 错误类型标签，主要用于调试类知识

示例：

```json
{
  "id": "k501",
  "title": "Result 与 ? 操作符的配合",
  "content": "Result<T, E> 表示可能失败的操作。? 操作符会在遇到 Err 时提前返回。",
  "code": "fn read_file(path: &str) -> Result<String, io::Error> { ... }",
  "tags": ["Result", "?操作符", "错误传播"],
  "category": "usage",
  "difficulty": "intermediate",
  "source": "The Rust Programming Language / Rust By Example",
  "chapter": "error_handling",
  "keywords": ["Result", "?", "错误传播", "io::Error"],
  "related_topics": ["Option", "match", "unwrap"],
  "error_types": []
}
```

建议：

- `content` 保持短而准，单条聚焦一个核心概念
- `code` 尽量可运行，避免伪代码
- `keywords` 尽量覆盖用户常见提问表达
- `source` 尽量可追溯，便于论文中描述知识来源
