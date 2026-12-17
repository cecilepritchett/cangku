# 仓储进销存管理系统

基于 Spring + SpringMVC + MyBatis 的 **商品 / 供应商 / 出入库** 管理系统，JSP + jQuery 前端。
项目采用标准 MVC 分层，业务覆盖商品档案、供应商、出入库记录与库存统计，并包含出入库事务一致性、低库存预警、登录鉴权与库存仪表盘。

## 功能

- **登录 / 退出**：独立用户表 + MD5 加盐存密码，`HandlerInterceptor` 统一拦截鉴权
- **商品管理**：列表、多条件搜索（名称 / 编码 / 分类 / 规格）、新增、编辑、删除、批量删除、低库存标红
- **供应商管理**：列表、搜索、新增、编辑、删除、批量删除
- **出入库管理**：新建入库 / 出库单（事务调整库存 + 写记录）、多条件筛选记录、删除 / 批量删除
- **库存仪表盘**：商品总数 / 库存总量 / 出入库金额、分类库存分布图、低库存预警 Top5

## 技术栈

Spring 5.3 · SpringMVC · MyBatis 3.5 · MySQL 8 · JSP / JSTL · jQuery 3.6（本地引用）· Maven（war 包）

## 本地运行

1. **建库导表**：MySQL 中执行 `sql/wms_db.sql`（自动建库 `wms_db` + 建表 + 演示数据）
2. **改数据库账号**：编辑 `src/main/resources/jdbc.properties` 中的 `jdbc.username` / `jdbc.password`
3. **部署运行**（二选一）：
   - IDEA：配置 Tomcat 9（Server → Deployment 添加 `ssm:war exploded`），启动
   - 命令行：`mvn clean package` 生成 `target/ssm.war`，放入 Tomcat `webapps/` 后启动
4. 浏览器访问 `http://localhost:8080/<context>/`，演示账号 **admin / admin123**（另有 keeper / keeper123）

## 目录结构

```
├── sql/wms_db.sql                      # 建库 + 建表 + 演示数据（product / supplier / stock_record / sys_user）
├── src/main/java/org/example/
│   ├── controller/                     # 接收请求、返回视图或 JSON
│   ├── service/ + service/impl/        # 业务逻辑、参数校验、声明式事务
│   ├── mapper/                         # MyBatis 接口
│   ├── entity/                         # 实体类
│   ├── interceptor/LoginInterceptor    # 登录拦截器
│   └── util/MD5Util                    # MD5 加盐工具
├── src/main/resources/
│   ├── mapper/*.xml                    # SQL（预编译参数 + 动态 SQL）
│   ├── spring-context.xml              # 数据源 / MyBatis / 事务配置
│   ├── spring-mvc.xml                  # MVC + 拦截器配置
│   └── jdbc.properties                 # 数据库连接信息
└── src/main/webapp/
    ├── WEB-INF/views/*.jsp             # 页面（不可被直接 URL 访问）
    └── static/                         # 本地 jQuery + 公共样式 app.css
```

## 核心亮点（面试可讲）

### 1. 出入库的事务一致性
`StockRecordServiceImpl.addRecord()` 用 `@Transactional(rollbackFor = Exception.class)` 把
**调整库存** 和 **写入出入库记录** 放在同一事务，二者同生共死。
出库用带条件的 UPDATE 防超卖：

```sql
UPDATE product SET stock = stock - #{quantity}
WHERE id = #{id} AND stock >= #{quantity}
```

影响行数为 0 即库存不足 → 抛 `IllegalArgumentException` → 事务回滚，Controller 转成友好提示。

### 2. 金额用 BigDecimal
单价 / 金额用 `DECIMAL` 对应 `BigDecimal`，`amount = unitPrice.multiply(quantity)`，避免 `double` 浮点精度丢失。

### 3. 动态 SQL 多条件查询
`StockRecordMapper.xml` 用 `<where>` + `<if>` 按 商品关键字 / 类型 / 供应商 动态拼接，三表 `LEFT JOIN` 带出商品名与供应商名。

### 4. 登录鉴权
密码 MD5 加盐存储（不明文）；`LoginInterceptor` 统一校验会话，页面请求重定向到登录页，AJAX 请求返回 JSON。

## 一次请求的旅程（以"出库"为例）

`stock/create.jsp` 表单 → jQuery `$.post('/stock/add')` → `StockRecordController.add()`
→ `StockRecordServiceImpl.addRecord()`（校验参数 → 出库扣库存 → 写记录，同事务）
→ `ProductMapper.decreaseStock()` + `StockRecordMapper.insertStockRecord()`（`#{}` 预编译）
→ MySQL → 逐层返回 `{code, msg}` → JSP 提示并跳转记录列表

## 已知简化与改进思路

为聚焦主线做了以下简化，已识别并给出改进方向：

| 现状 | 风险 | 改进思路 |
|---|---|---|
| MD5 加盐存密码 | MD5 已不适合生产密码 | 换 BCrypt / Argon2，每用户随机盐 |
| 固定盐值 | 盐泄露后可被彩虹表攻击 | 每用户随机盐并随密码存储 |
| 删除出入库单不回滚库存 | 库存与记录可能不一致 | 删除时按类型反向调整库存（同事务） |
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

1. 登录 admin / admin123 → 仪表盘显示统计与分类库存图
2. 商品管理：搜索"鼠标"，可见 SKU0002 库存 8 < 阈值 20 标红预警
3. 新建出库单：选 SKU0008（库存 3），数量填 10 → 提示"库存不足"，库存不变
4. 新建入库单：选任意商品，数量 5 → 成功后库存 +5，记录列表出现该单
5. 记录列表：按"出库 + 某供应商"筛选，验证动态 SQL