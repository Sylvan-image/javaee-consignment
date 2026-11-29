# 奢侈品寄售鉴定平台（T15）

Java EE 企业级应用开发 期末综合项目 · 第 16 周第二次课前提交

| 项 | 内容 |
|---|---|
| 选题 | T15 奢侈品寄售鉴定平台 |
| 技术栈 | Spring + Spring MVC + MyBatis（SSM，强制） |
| 项目形式 | 分组项目，2 人 |
| 提交截止 | 第 16 周第二次课前（按 12 月 24 日推算） |
| 演示 | 第 16 周第二次课、第 17 周第一次课，8–10 分钟 + 5 分钟答辩 |
| 满分构成 | 基础功能 50 + 前端 10 + 扩展 40 |

## 技术栈与版本（硬约束，不得替换）

| 组件 | 版本 | 说明 |
|---|---|---|
| JDK | 21（两人机器已统一；IDEA SDK / pom compiler / Tomcat JVM 三处一致） | 编译级别 release 21 |
| Spring / Spring MVC | 5.3.39 | 只能用 5.x |
| MyBatis | 3.5.16 + mybatis-spring 2.1.2 | 不用 MyBatis-Plus |
| Servlet API | 4.0，scope=provided | 必须是 `javax.servlet`，不是 `jakarta` |
| Tomcat | 9.0.x | 与 Spring 5 + javax 匹配 |
| 数据库 | MySQL 8.0（本机 8.0.13） | 库名 `consignment`，utf8mb4 |
| 视图 | JSP + JSTL + Bootstrap 5 | 不引入前端构建工具 |
| 构建 | Maven，打 war 包 | 禁止 Spring Boot |

**版本红线**：Spring 5.x → `javax.servlet` → Tomcat 8.5/9；Spring 6.x → `jakarta` → Tomcat 10.1+。两者混用必然启动失败。

## 目录规划

```
JavaEE_Work/
├── pom.xml
├── db.sql                     # 建库建表 + 初始化数据（空库执行 0 报错）
├── README.md                  # 本文件
├── check-env.ps1              # 环境体检脚本（PS 5.1，UTF8 BOM）
├── env-baseline.txt           # 环境基线输出，写 README「环境版本」时直接抄
├── 1.png                      # 时间轴表格
├── JavaEE课程项目_实施计划与交付手册.pdf      # 完整版手册（11 页，含评分要求与环境细节）
├── JavaEE课程项目_执行手册_精简版.pdf          # 精简版（6 页，只留步骤、时间轴、交付标准）
├── plan2.html                 # 精简版手册的可编辑源文件
├── docs/
│   ├── 协作清单.md            # 分工、材料对齐、每日同步模板
│   ├── 数据库设计说明.md      # 12 张表字段、关系、状态枚举、校验结论
│   ├── 队友接入清单.md        # 队友从零接入的步骤
│   ├── 阶段1-队友交付说明.txt # B 侧建库交付的说明原文
│   └── 阶段2-品牌列表页.png   # 骨架自检页截图
├── src/main/java/com/example/consignment/
│   ├── controller/  service/  mapper/  entity/
│   └── common/               # Result 统一返回、GlobalExceptionHandler 全局异常
├── src/main/resources/
│   ├── applicationContext.xml  spring-mvc.xml  mybatis-config.xml  logback.xml
│   ├── jdbc.properties（本地，未入库）  jdbc.properties.example
│   └── mapper/*.xml
└── src/main/webapp/
    ├── WEB-INF/web.xml  WEB-INF/views/
    └── static/vendor/bootstrap/   # Bootstrap 5.3.3 本地文件，离线可用
```

## 分工

按业务域纵向切分，每人独立走通「表 → Mapper → Service → Controller → JSP」五环。

| | 成员 A（Sylvan-image） | 成员 B |
|---|---|---|
| 业务域 | 账号与商品目录 | 寄售流转与交易 |
| 数据表 | 验证全部 12 张表（在本机 8.0.13 上执行 `db.sql` 并核对行数） | 建全部 12 张表（清单见 `docs/协作清单.md` 第六节） |
| 基础功能 | B1 注册登录、B2 拦截器、B3/B4/B5（商品列表） | B3/B4/B5（寄售单、鉴定工单、订单） |
| 扩展功能 | E1 权限控制、E2 图片上传 | E7 状态流转、E4 统计图表 |
| 页面 | 首页、商品列表、商品详情 | 寄售多步表单、我的寄售时间线、后台鉴定工单 |
| 文档 | 表结构说明、需求说明 1–2 章 | 功能与页面清单、需求说明 3–4 章 |

**共享文件唯一所有者**：`pom.xml`、`web.xml`、Spring 配置 → A；`app.css`、公共 JSP 片段 → B。改动前先在群里说。

## 协作流程

### 分支

- `main`：唯一可运行主线，任何时刻 clone 下来都能启动
- `feat-a-xxx` / `feat-b-xxx`：各自功能分支，一天内合回，不留过夜长分支

### 每日节奏

| 时间 | 动作 |
|---|---|
| 开工前 | `git checkout main && git pull`，看一眼今天的任务 |
| 收工前 | 当天代码提交并 push；在群里发一行进度：做了什么、卡在哪 |
| 每周一次 | 干净环境复现：重新 clone 一份，按 README 步骤部署，确认能跑 |

### 提交信息

```
feat(B1): 完成注册登录与 MD5 加盐
fix(B4): 修正分页参数丢失页码
docs: 补充分工表
chore: 更新依赖版本
```

### 禁止提交

`target/`、`.idea/`、`*.iml`、真实数据库密码、任何下载缓存。已在 `.gitignore` 中排除。

## 里程碑

| 阶段 | 日期 | 产出 |
|---|---|---|
| 0 准备与定题 | 11/28–12/1 | 仓库、环境基线、分工表、材料入库 |
| 1 数据库设计 | 12/2–12/4 | 12 张表、`db.sql`、表结构说明 |
| 2 SSM 骨架 | 12/5–12/8 | 构建通过、启动无错、查库接口通 |
| 3 基础功能 B1–B8 | 12/9–12/15 | 五环齐全，每个功能页面可操作 |
| 4 扩展功能 | 12/16–12/19 | E1、E2、E7、E4 |
| 5 联调与文档 | 12/20–12/22 | README、项目文档、演示数据 |
| 6 预演与打包 | 12/23–12/24 | 预演、答辩稿、提交压缩包 |

当前进度：阶段 0、1、2 已完成（12 张表 + `db.sql` + SSM 骨架可运行），下一项为阶段 3 的 B1 注册登录。

## 环境要求

| 工具 | 要求 |
|---|---|
| IntelliJ IDEA | 2026.2 及以上（Maven、Tomcat 使用内置） |
| JDK | 17 或 21，`JAVA_HOME` 必须指向有效目录 |
| MySQL | 8.0+，服务运行中，3306 可连 |
| Git | 2.x |

本机环境基线见 [env-baseline.txt](env-baseline.txt)，由 [check-env.ps1](check-env.ps1) 生成。

## 部署步骤

前置：JDK 21、MySQL 8.0 服务运行、Tomcat 9（IDEA 内置或独立安装均可）。

1. 建库：`CREATE DATABASE consignment DEFAULT CHARSET utf8mb4;`
2. 导入 `db.sql`（空库执行应 0 报错，脚本自带建库建表与 63 条初始化数据）
3. 复制 `src/main/resources/jdbc.properties.example` 为 `jdbc.properties`，填自己的数据库账号密码（该文件不入库）
4. IDEA 打开本目录（识别为 Maven 工程）→ Project SDK 选 JDK 21 → Maven 面板执行 `clean package`
5. Run/Debug Configurations 新增 Tomcat Server 9 → Deployment 添加 `consignment:war exploded`，Application context 填 `/consignment`
6. 启动后访问：
   - 品牌列表页 `http://localhost:8080/consignment/brand/list`
   - JSON 自检 `http://localhost:8080/consignment/brand/api/list`
7. 页面四关自检：列表有数据 → `/brand/api/1` 返回单条 → `/brand/api/999` 返回「品牌不存在」→ 断开网络刷新页面，样式不变（Bootstrap 已本地化）

测试账号见 `db.sql` 初始化数据注释，演示前确认可登录。
