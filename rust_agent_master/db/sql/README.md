# SQL Layout

项目需要的 PostgreSQL SQL 文件统一放在这里：

- `db/sql/schema/`
  放纯表结构、索引、约束等建表 SQL
- `db/sql/data/`
  放基础字典数据、题库初始化数据

当前分类：

## schema

- `course_classes.sql`
- `student_ask_questions.sql`
- `student_code_analysis.sql`
- `student_comprehensive_guidance_report.sql`
- `student_course_class_relations.sql`
- `student_knowledge_count.sql`
- `student_practice_attempts.sql`
- `student_timestamp.sql`
- `teacher_course_class_relations.sql`
- `teachers.sql`
- `users.sql`

## data

- `dict_knowledge.sql`
- `knowledge_points_for_practice.sql`
- `questions.sql`

推荐导入顺序：

1. 先创建 schema：

```sql
CREATE SCHEMA IF NOT EXISTS rust_memory_agent;
```

2. 再导入 `schema/` 里的表结构 SQL
3. 最后导入 `data/` 里的初始化数据 SQL

如果需要重新初始化数据库，建议优先使用这里的文件，不要再依赖旧的压缩包目录结构。
