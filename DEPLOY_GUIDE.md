# SJAI 网站部署指南（双轨零备案）

本网站为纯静态站（Astro `output: 'static'`），无任何后端、数据库、登录或表单上传。两套部署轨道互相独立，对 221/222 GPU 训练服务器零干扰。

---

## 本地预览

```bash
cd D:\Work\SJAI\sjai-website
npm install
npm run dev        # 开发预览：http://localhost:4321
npm run build      # 生产构建（含 Pagefind 索引）→ dist/
npm run preview    # 预览构建产物
```

---

## 轨道 A：221/222 内网 Docker 安全隔离部署

**原则**：本地构建 → 只 `rsync` 静态产物 `dist/` → 服务器不安装 Node.js、不保留源码。

### 前置（服务器一次性准备，由管理员执行）

```bash
sudo mkdir -p /srv/sjai-web/dist /srv/sjai-web
sudo chown -R $USER:$USER /srv/sjai-web
```

确认服务器已安装 Docker 与 `docker compose` 插件。无需安装 Node.js。

### 一键部署（开发机执行）

```bash
# 方式一：环境变量指定服务器
SERVER_USER=你的用户名 SERVER_HOST=10.x.x.221 bash deploy/docker/deploy_to_server.sh

# 方式二：直接改脚本顶部配置区后执行
bash deploy/docker/deploy_to_server.sh
```

脚本会自动：本地 `npm install` → `SITE_BASE=/ npm run build` → 校验产物 → `rsync --delete` 仅同步 `dist/` → 同步 `nginx.conf` 与 `docker-compose.yml` → `docker compose up -d --force-recreate`。

### 安全加固清单（已在配置中落实）

| 项 | 配置 |
|---|---|
| 非 root 镜像 | `nginxinc/nginx-unprivileged:alpine` |
| 静态产物只读 | `dist` 挂载 `:ro` |
| 只读根文件系统 | `read_only: true` + `/var/cache/nginx`、`/var/run` 挂 tmpfs |
| 资源上限 | `mem_limit: 128m`、`cpus: 0.5`、`pids_limit: 64` |
| 日志轮转 | `max-size: 10m`、`max-file: 3` |
| 非标准端口 | `8080:8080` |
| Nginx 加固 | `server_tokens off`、`autoindex off`、安全响应头、单 IP `limit_req` 限流 |
| 能力收敛 | `cap_drop: ALL`、`no-new-privileges:true` |

访问：`http://10.x.x.221:8080/`

### 回滚

```bash
ssh user@host "cd /srv/sjai-web && docker compose down"
```

---

## 轨道 B：GitHub Pages 免费公网自动部署

### 三步操作

1. **建仓库**：在 GitHub 新建仓库（例如 `sjai-website`），把本项目推送到 `main` 分支。
2. **开启 Pages**：仓库 Settings → Pages → Build and deployment → Source 选 **GitHub Actions**。
3. **推送即部署**：以后每次 `git push origin main` 自动构建并发布，无需手动操作。

工作流位于 `.github/workflows/deploy-gh-pages.yml`，已自动注入 `SITE_BASE=/<repo>/`，CSS/JS/图片/路由/Pagefind 索引均按子路径正确加载。

访问：`https://<org>.github.io/<repo>/`

> 若部署到用户根站点（`<user>.github.io`），把工作流中 `SITE_BASE` 改为 `/` 即可。

---

## 双语（i18n）约定

- **静态文案**：同一元素并排放 `.i18n-zh` 与 `.i18n-en` 两个子元素；`<html data-lang="en">` 时 CSS 只显示 `.i18n-en`。语言选择保存在 `localStorage('sjai-lang')`。
- **页面标题 / 描述**：`BaseLayout` 支持 `titleEn`、`descriptionEn`，切换语言时同步 `document.title` 与 `meta[name=description]`（中文为默认，缺失英文时回落中文）。
- **内容集合**（`publications`、`reports`）：可选英文字段 `titleEn`、`venueEn`、`typeLabelEn`、`authorsEn`、`noteEn`、`summaryEn`、`categoryEn`、`speakerEn`、`tagsEn`，英文界面缺失时回落中文。
- **公开章程**：`src/content/charter/public.en.md` 为英文参考译本（`lang: en`），页面顶部注明「以中文文本为准，英文参考」；修改中文正文时请同步更新英文译本。
- **搜索**：Pagefind 索引中的 URL 是站点根相对路径，`SearchDialog` 会按 `import.meta.env.BASE_URL` 自动补子路径前缀（`/SJAI/` 或 `/`），因此两套 `SITE_BASE` 的搜索结果都能正确跳转。
- 构建脚本 `npm run build`（`astro build && pagefind --site dist`）在两套 `SITE_BASE` 下通用，无需额外参数。

## 内容维护

- 新增报告：见 `HOW_TO_ADD_REPORT.md`。
- 修改章程：编辑 `src/content/charter/public.md`（务必与公开版章程一致，不得篡改条文）。
- 修改成果：编辑 `src/content/publications/*.md`。
- 邮箱：在 `src/config/site.ts` 中以拆分片段存储，前端 JS 拼接，无明文 `mailto:`。

## 隐私红线

- 绝不把 `2026招新/`、`签到表/`、`DRSL组会/`、`个人简历/`、`演讲顺序.xlsx`、旧章程/守则等内部资料放入本仓库或上传云端构建服务。
- 学生默认匿名（`publicName: false`），未经书面同意不得公开真实姓名。
