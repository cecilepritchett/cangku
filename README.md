# 学生信息管理系统（SSM 课程设计）

基于 Spring + SpringMVC + MyBatis 的学生 / 课程 / 选课管理系统，JSP + jQuery 前端。
本课程设计模板经整理后入库：补充运行文档、SQL 脚本，jQuery 本地化，清理 IDE 残留文件。

## 功能

- 学生登录 / 退出（Session 会话；演示默认密码为学号）
- 学生管理：列表、搜索（姓名 / 专业）、新增、编辑、删除、批量删除
- 课程管理：列表、新增、编辑、删除
- 选课管理：学生选课、退课、批量退课、查看已选课程（含成绩字段）

## 技术栈

Spring 5.3 · SpringMVC · MyBatis 3.5 · MySQL 8 · JSP / JSTL · jQuery 3.6（本地引用）· Maven（war 包）

## 本地运行

1. **建库导表**：MySQL 中执行 `sql/student_db.sql`（含建表与示例数据）
2. **改数据库账号**：编辑 `src/main/resources/jdbc.properties` 中的 `jdbc.username` / `jdbc.password`
3. **部署运行**（二选一）：
   - IDEA：配置 Tomcat 9（Server → Deployment 添加 `ssm:war exploded`），启动
   - 命令行：`mvn clean package` 生成 `target/ssm.war`，放入 Tomcat `webapps/` 后启动
4. 浏览器访问 `http://localhost:8080/<context>/`（context 为部署上下文路径），默认账号 `2024001 / 2024001`

## 目录结构

```
├── sql/student_db.sql                  # 建表 + 示例数据（student / course / student_course）
├── src/main/java/org/example/
│   ├── controller/                     # 接收请求、返回视图或 JSON
│   ├── service/ + service/impl/        # 业务逻辑、参数校验、声明式事务
│   ├── mapper/                         # MyBatis 接口
│   └── entity/                         # 实体类
├── src/main/resources/
│   ├── mapper/*.xml                    # SQL 语句（预编译参数）
│   ├── spring-context.xml              # 数据源 / MyBatis / 事务配置
│   ├── spring-mvc.xml                  # MVC 配置（视图解析、静态资源）
│   └── jdbc.properties                 # 数据库连接信息
└── src/main/webapp/
    ├── WEB-INF/views/*.jsp             # 页面（不可被直接 URL 访问）
    └── static/js/jquery-3.6.0.min.js   # 本地化 jQuery
```

## 一次请求的旅程（以"新增学生"为例）

`add.jsp` 表单 → jQuery `$.post('/student/add')` → `StudentController.addStudent()`
→ `StudentServiceImpl.addStudent()`（校验学号非空、查重）→ `StudentMapper.insertStudent()`
→ `StudentMapper.xml` 的 INSERT（`#{}` 预编译）→ MySQL → 逐层返回 `{code, msg}` → JSP 提示并刷新列表

## 已知简化与改进思路

课程设计模板为聚焦 MVC 主线做了以下简化，已识别并给出改进方向：

| 现状 | 风险 | 改进思路 |
|---|---|---|
| 密码即学号，无密码字段 | 任何人可登录他人账号 | student 表加 password 列，存加盐哈希（如 BCrypt） |
| 登录校验散落在 JSP / 个别接口 | 管理类接口未登录也可调用 | 自定义 HandlerInterceptor 统一拦截鉴权 |
| 退课只验登录、不验记录归属 | 可退他人课程 | 删除条件附加 `student_id = 当前学生` |
| 列表全量查询 | 数据量大时性能差 | `LIMIT + COUNT` 分页，返回 `{list, total}` |
| DriverManagerDataSource | 无连接池，每请求新建连接 | 换 Druid / HikariCP |
| 查重为先查后插 | 并发下可能穿透 | 依赖唯一索引兜底，捕获 DuplicateKeyException 转友好提示 |

## 数据库设计要点

- 三表：`student`、`course`、`student_course`（中间表维护多对多）
- `student_course` 联合唯一索引 `(student_id, course_id)` 防重复选课
- 外键级联删除；`create_time / update_time` 自动维护