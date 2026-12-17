# SSM + Java 学习文档（结合仓储进销存项目）

这套文档不是通用教程，而是**对着你这个项目的真实代码**，把用到的每个知识点讲透。
目标：让你能守住简历上的项目，面试被追问时答得出来。

## 怎么用这套文档

1. **按顺序读**：01 → 02 → 03 → 04 → 05 → 06 → 07。前面是地基，后面是楼。
2. **每个知识点都标了优先级**：
   - 【必会】：面试大概率问，必须能讲 60 秒。
   - 【了解】：知道是什么、干嘛的即可，被问到能接一句，别深啃。
3. **对着代码读**：每节都写了"项目里在哪"，打开对应文件边看边读，比干看文字有效十倍。
4. **学完做自测**：每章末尾有自测题，07 章有 30 道总自测 + 答案。能答出来才算过。
5. **讲出声**：把"面试怎么答"那段用自己的话讲 60 秒。讲不顺 = 没懂，回去重看。

## 章节地图

| 文件 | 内容 | 对应项目代码 |
|---|---|---|
| [01-Java基础](01-Java基础.md) | 类/接口、集合、泛型、异常、String、包装类、BigDecimal、static/final | entity、util、service、controller |
| [02-Maven与工程配置](02-Maven与工程配置.md) | pom、依赖 scope、web.xml、两个 Spring XML 分工 | pom.xml、web.xml、spring-*.xml |
| [03-MyBatis](03-MyBatis.md) | Mapper 绑定、#{} vs ${}、resultMap、动态 SQL、联表 | mapper/*.java、resources/mapper/*.xml |
| [04-Spring核心与事务](04-Spring核心与事务.md) | IoC/DI、@Autowired、AOP、@Transactional、防超卖 | spring-context.xml、*ServiceImpl |
| [05-SpringMVC与拦截器](05-SpringMVC与拦截器.md) | 请求流程、注解、JSON、视图解析、拦截器、Session | controller、LoginInterceptor、spring-mvc.xml |
| [06-MySQL与数据库设计](06-MySQL与数据库设计.md) | 建表、索引、外键、ACID、GROUP BY、原子 UPDATE | sql/wms_db.sql |
| [07-项目串讲与面试自测](07-项目串讲与面试自测.md) | 3 条请求全链路 + 30 道自测题 + 60 秒讲稿 | 全项目 |

## 学习进度清单（学完打勾）

- [ ] 01 Java 基础：能讲清 接口/实现、List/Map、try/catch、BigDecimal
- [ ] 02 工程配置：能讲清 两个 Spring XML 各管什么、DispatcherServlet 干嘛
- [ ] 03 MyBatis：能讲清 #{} vs ${}、动态 SQL、resultMap、LEFT JOIN
- [ ] 04 Spring 事务：能讲清 IoC/DI、@Transactional 原理与 4 种失效、防超卖
- [ ] 05 SpringMVC：能讲清 一个请求的完整流程、拦截器 vs 过滤器、Session 登录
- [ ] 06 MySQL：能讲清 索引为什么快、ACID、原子 UPDATE 防超卖
- [ ] 07 串讲：能独立讲完"出库"全链路 + 答对 30 道自测里的 25 道

## 一个诚实的提醒

你的项目里有几处"已知简化"（比如列表接口成功返回 `code:0`，增删改返回 `code:1`，不统一；
出入库记录列表仍是全量查询、没有分页；数据源没有使用连接池）。**这些不是丢人的事，反而是面试加分项**——
能主动说出"我项目哪里不够好、为什么、怎么改"，比背一堆"完美架构"可信得多。07 章会专门讲。

另外两处已经实际改好，可以当亮点讲：删除出入库单会在同一事务里反向冲销库存（入库单库存不足时拒绝删除，
批量删除整批回滚）；密码存储已从 MD5 固定盐换成 BCrypt（自带随机盐与计算成本）。

> 你是前端为主、Java 为辅。这套文档帮你把 Java/SSM 学到"能对话 + 能讲项目"，
> 不是让你转后端。别在【了解】标记的内容上花太多时间。