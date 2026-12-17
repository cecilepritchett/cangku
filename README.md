# 仓储进销存管理系统

基于 Spring + SpringMVC + MyBatis 的 **商品 / 供应商 / 出入库** 管理系统，JSP + jQuery 前端。
项目采用标准 MVC 分层，业务覆盖商品档案、供应商、出入库记录与库存统计，并包含出入库事务一致性、删除单据反向冲销库存、BCrypt 密码存储、低库存预警、登录鉴权与库存仪表盘。

## 功能

- **登录 / 退出**：独立用户表 + BCrypt 哈希存密码（自带随机盐），`HandlerInterceptor` 统一拦截鉴权
- **商品管理**：列表、多条件搜索（名称 / 编码 / 分类 / 规格）、新增、编辑、删除、批量删除、低库存标红
- **供应商管理**：列表、搜索、新增、编辑、删除、批量删除
- **出入库管理**：新建入库 / 出库单（事务调整库存 + 写记录）、多条件筛选记录、删除 / 批量删除（同一事务反向冲销库存，入库单库存不足时拒绝删除）
- **库存仪表盘**：商品总数 / 库存总量 / 出入库金额、分类库存分布图、低库存预警 Top5

## 技术栈

Spring 5.3 · SpringMVC · MyBatis 3.5 · MySQL 8 · JSP / JSTL · jQuery 3.6（本地引用）· jBCrypt 0.4 · Maven（war 包）

## 本地运行

1. **建库导表**：MySQL 中执行 `sql/wms_db.sql`（自动建库 `wms_db` + 建表 + 演示数据）
2. **改数据库账号**：编辑 `src/main/resources/jdbc.properties` 中的 `jdbc.username` / `jdbc.password`
3. **运行测试（可选）**：`mvn test`（`StockRecordServiceDeleteTest` 3 个单元测试，不依赖数据库）
4. **部署运行**（二选一）：
   - IDEA：配置 Tomcat 9（Server → Deployment 添加 `ssm:war exploded`），启动
   - 命令行：`mvn clean package` 生成 `target/ssm.war`，放入 Tomcat `webapps/` 后启动
5. 浏览器访问 `http://localhost:8080/<context>/`，演示账号 **admin / admin123**（另有 keeper / keeper123）

## 目录结构

```
├── sql/wms_db.sql                      # 建库 + 建表 + 演示数据（product / supplier / stock_record / sys_user）
├── src/main/java/org/example/
│   ├── controller/                     # 接收请求、返回视图或 JSON
│   ├── service/ + service/impl/        # 业务逻辑、参数校验、声明式事务
│   ├── mapper/                         # MyBatis 接口
│   ├── entity/                         # 实体类
│   └── interceptor/LoginInterceptor    # 登录拦截器
├── src/main/resources/
│   ├── mapper/*.xml                    # SQL（预编译参数 + 动态 SQL）
│   ├── spring-context.xml              # 数据源 / MyBatis / 事务配置
│   ├── spring-mvc.xml                  # MVC + 拦截器配置
│   └── jdbc.properties                 # 数据库连接信息
├── src/test/java/org/example/service/StockRecordServiceDeleteTest.java  # 删除冲销单元测试
└── src/main/webapp/
    ├── WEB-INF/views/*.jsp             # 页面（不可被直接 URL 访问）
    └── static/                         # 本地 jQuery + 公共样式 app.css
```

## 核心亮点（面试可讲）

### 1. 出入库与删除的事务一致性

`StockRecordServiceImpl` 整个类标注 `@Transactional(rollbackFor = Exception.class)`。

**新增出入库**：`addRecord()` 把**调整库存**和**写入出入库记录**放在同一事务，二者同生共死。
出库用带条件的 UPDATE 防超卖：

```sql
UPDATE product SET stock = stock - #{quantity}
WHERE id = #{id} AND stock >= #{quantity}
```

影响行数为 0 即库存不足 → 抛 `IllegalArgumentException` → 事务回滚，Controller 转成友好提示。

**删除出入库单 = 反向调账，不是简单删流水**：`deleteRecord(id)` 先 `selectStockRecordById(id)` 查记录，
在同一事务里按类型冲销库存，再删除记录：

- 删入库单（当时加过库存）→ `decreaseStock(productId, quantity)` 冲减库存；影响行数为 0 说明货已经出掉一部分、库存不足 → 抛
  `IllegalArgumentException("库存不足，无法删除该入库单")`，事务回滚；
- 删出库单（当时减过库存）→ `increaseStock(productId, quantity)` 回补库存；
- 删除记录影响行数为 0 → 抛异常回滚；
- `deleteRecords(ids)` **不直接批量 DELETE**：循环逐条复用单条删除逻辑（各自冲销库存），全部成功才提交，
  任意一条失败抛异常 → 整批回滚（前面已经删掉的也随事务还原）。

Controller 的 `delete` / `deleteBatch` 捕获 `IllegalArgumentException`（与 `add` 一致），把
“库存不足，无法删除该入库单”等原因返回前端；前端删除确认文案为“删除记录将同时冲销对应库存，确定继续吗？”。

面试口径：**删除不是简单删流水，而是在同一事务里反向调账；入库单对应的货如果已经出库，库存不足就拒绝删除，批量删除也是“全成全败”。**

### 2. 金额用 BigDecimal

单价 / 金额用 `DECIMAL` 对应 `BigDecimal`，`amount = unitPrice.multiply(quantity)`，避免 `double` 浮点精度丢失。

### 3. 动态 SQL 多条件查询

`StockRecordMapper.xml` 用 `<where>` + `<if>` 按 商品关键字 / 类型 / 供应商 动态拼接，三表 `LEFT JOIN` 带出商品名与供应商名。

### 4. 登录鉴权与 BCrypt 密码存储

- 密码用 **BCrypt** 存储（`org.mindrot:jbcrypt:0.4`）：`BCrypt.hashpw(raw, BCrypt.gensalt(10))` 生成 60 字符哈希，
  盐随机生成并包含在哈希里，每个账号、每次生成的哈希都不同；`sys_user.password` 为 `VARCHAR(100)`。
- 登录用 `BCrypt.checkpw(rawPassword, user.getPassword())` 校验：从库中哈希里取出盐和成本因子，再计算比对；
  密码错误 / 用户不存在都只提示“用户名或密码错误”。
- 为什么换掉 MD5：MD5 计算太快，且固定盐 `wms2026` 一旦泄露可用彩虹表 / 暴力破解；BCrypt 自带随机盐且计算成本可调。
- `LoginInterceptor` 统一校验会话：页面请求重定向到登录页，AJAX 请求返回 JSON。`MD5Util` 已删除，不再引用。

## 一次请求的旅程（以“出库”为例）

`stock/create.jsp` 表单 → jQuery `$.post('/stock/add')` → `StockRecordController.add()`
→ `StockRecordServiceImpl.addRecord()`（校验参数 → 出库扣库存 → 写记录，同事务）
→ `ProductMapper.decreaseStock()` + `StockRecordMapper.insertStockRecord()`（`#{}` 预编译）
→ MySQL → 逐层返回 `{code, msg}` → JSP 提示并跳转记录列表

## 已知简化与改进思路

> 已修复的两项（不再列为简化）：
> - **MD5 固定盐 → BCrypt**：见“核心亮点 4”，库中与初始化脚本均已换成 BCrypt 哈希，`MD5Util` 已删除。
> - **删除出入库单不回滚库存 → 同事务反向调账**：见“核心亮点 1”，入库单库存不足时拒绝删除，批量删除整批回滚。

为聚焦主线仍保留以下简化，已识别并给出改进方向：

| 现状 | 风险 | 改进思路 |
|---|---|---|
| 列表全量查询 | 数据量大时性能差 | `LIMIT + COUNT` 分页，返回 `{list, total}` |
| DriverManagerDataSource | 无连接池 | 换 Druid / HikariCP |
| 查重为先查后插 | 并发下可能穿透 | 依赖唯一索引兜底，捕获 DuplicateKeyException |
| 出库并发依赖单条 UPDATE | 高并发需进一步保障 | 乐观锁版本号 / 分布式锁 |

## 数据库设计要点

- 四表：`product`、`supplier`、`stock_record`（中间表关联 商品 × 供应商）、`sys_user`
- `stock_record` 外键级联删除；`(type, create_time)` 联合索引加速按类型 / 时间统计
- `product.sku_no`、`supplier.supplier_no` 唯一索引防重复编码
- `create_time / update_time` 自动维护

## 演示自测清单

1. 登录 admin / admin123 → 仪表盘显示统计与分类库存图（另有 keeper / keeper123）
2. 商品管理：搜索“鼠标”，可见 SKU0002 库存 8 < 阈值 20 标红预警
3. 新建出库单：选 SKU0008（库存 3），数量填 10 → 提示“库存不足”，库存不变
4. 新建入库单：选任意商品，数量 5 → 成功后库存 +5，记录列表出现该单
5. 记录列表：按“出库 + 某供应商”筛选，验证动态 SQL
6. **删除入库单冲销库存**：新建入库单（商品数量 5，记下原库存 S）→ 删除该入库单 → 提示“删除成功（已同时冲销库存）”，商品库存回到 S
7. **库存不足时删除入库单被拒绝**：新建入库单（数量 5）→ 再把同一商品出库到剩余库存 < 5 → 删除该入库单 → 提示“库存不足，无法删除该入库单”，记录仍在、库存不变
8. **批量删除整批回滚**：勾选一条可冲销的入库单 + 一条库存不足的入库单 → 批量删除提示“库存不足，无法删除该入库单” → 两条记录都还在，库存不变
9. **密码存储**：`SELECT username, LENGTH(password), LEFT(password,7) FROM sys_user` 应为 60 位 `$2a$10$...`；admin/admin123、keeper/keeper123 均可登录，错误密码提示“用户名或密码错误”

## 验证记录

### JUnit 单元测试（2026-12-18，`mvn test`）

`StockRecordServiceDeleteTest`（不连数据库，用 JDK 动态代理伪造 `StockRecordMapper` / `ProductMapper`）3 个用例全部通过：

- `deleteInboundShouldReverseStock`：删除入库单（入库 5）→ 库存 10 → 5，记录被删；
- `deleteInboundShouldBeRejectedWhenStockInsufficient`：入库 5 但库存只有 3 → 抛“库存不足，无法删除该入库单”，库存仍为 3、记录未删、未执行 DELETE；
- `deleteOutboundShouldRestoreStock`：删除出库单（出库 4）→ 库存 10 → 14，记录被删。

### 手工并发请求验证（2026-12-18，非压测）

用 Python 脚本登录后开 10 个线程，并发向 `/ssm/stock/add` 发出库单（同一测试商品库存预先设为 3，每次出 1 件）：

- 10 个请求中 **3 个成功**（`操作成功`），**7 个失败**（`库存不足，当前库存：3` 5 次、`当前库存：2` 2 次）；
- 结束后数据库核验：该商品库存 = **0**，新增出库流水分录 **3 条**（数量合计 3），没有扣成负数；
- 说明仅依赖单条带条件 UPDATE（`WHERE stock >= quantity`）的原子性，在普通并发下就能防超卖；这是**手工并发请求验证，不是高并发压测**。

### 部署后 HTTP 验证（2026-12-18）

- `admin / admin123`、`keeper / keeper123` 登录成功，`admin / wrong123` 提示“用户名或密码错误”；
- 删除入库单 → 库存从 13 回到 8，记录被删；
- 入库 5（8→13）→ 出库 9（13→4）→ 删除入库单被拒绝（提示“库存不足，无法删除该入库单”），库存仍 4、记录仍在；先删出库单回补到 13，再删入库单回到 8；
- 批量删除 X(2) 与 Y(5)（当时库存 3）：X 先冲销 2 后 Y 冲销失败 → 整批回滚，库存仍 3，X、Y、出库单记录都还在；清理后库存回到 8、记录总数回到 23。
