# 从代码到实物：DIY半导体设备 · 个人日志（HTMLLog）

孙启涵（2025115498 / 大功率半导体 04 班）的课程个人日志网站。纯静态 HTML，无构建步骤，可直接部署到 GitHub Pages / Gitee Pages。

> 页面结构参照课程基础框架：<https://swjtufablab.github.io/codes2things-people/>
> —— 首页列出 0~13 共 14 个章节目录，每章一页，页内提供「返回首页 / 上一条 / 下一条」导航（**JD2026 线**）。

---

## 0. 最快路径（四步，不用敲命令）

1. **双击 `1-填写个人信息.bat`** → 输入学号、专业班级，回车；
2. **在 GitHub 建一个空仓库**：<https://github.com/new>，名字填 `<你的用户名>.github.io`，
   **不要勾** README / .gitignore / License；
3. **双击 `2-一键推送到GitHub.bat`** → 输入你的 GitHub 用户名 → 等它推送完成；
   第一次会弹出浏览器登录窗口，登录并授权即可；
4. 打开 `<仓库地址>/settings/pages`，**Source** 选 `Deploy from a branch`，
   **Branch** 选 `main` + `/ (root)`，点 **Save**。等 1~2 分钟，访问 `https://<你的用户名>.github.io/`。

下面第 2~3 节是同样的步骤的详细版（含原理和排错）。

---

## 1. 目录结构

```
.
├─ index.html            首页：课程抬头 + 14 章目录 + 记录规范 + 更新记录
├─ 0.html … 13.html      14 个章节
├─ assets/
│  ├─ css/style.css      全站样式（响应式、深色模式、打印样式）
│  ├─ js/main.js         主题切换 + 自动生成页内目录（禁用 JS 也能正常阅读）
│  └─ img/               截图、示意图、favicon
├─ files/                成品文件（固件、模型、照片、视频）—— 目前为空，按需放
├─ projects/             项目源码与设计文件，按项目分目录 —— 目前为空，按需放
├─ README.md             本文件
├─ TODO.md               还需要补充的内容清单
├─ 1-填写个人信息.bat      双击运行：填写学号 / 专业班级
├─ 2-一键推送到GitHub.bat  双击运行：提交并推送到 GitHub
├─ 3-打开网站预览.bat      双击运行：在浏览器里看本地效果
├─ 4-推送到Gitee.bat      双击运行：把完整仓库再推一份到 Gitee
├─ 5-推送到Gitee(只含站点).bat  双击运行：**生成发布版并推 Gitee**（不含任何开发文件）
├─ 怎么改.md              手把手的修改指南（先看这个）
├─ set-profile.ps1       上面第 1 个 bat 调用的脚本
├─ deploy.ps1            上面第 2 个 bat 调用的脚本
├─ deploy-gitee.ps1      上面第 4 个 bat 调用的脚本
└─ deploy-gitee-clean.ps1 上面第 5 个 bat 调用的脚本
```

章节对照：

| # | 章节 | 文件 |
|---|------|------|
| 0 | 个人简介 | `0.html` |
| 1 | 什么是创客 | `1.html` |
| 2 | Git 项目管理 | `2.html` |
| 3 | 3D 设计 | `3.html` |
| 4 | 3D 打印 | `4.html` |
| 5 | 电子焊接 | `5.html` |
| 6 | C 语言入门 | `6.html` |
| 7 | 嵌入式计算 | `7.html` |
| 8 | 电机项目 | `8.html` |
| 9 | 中期创客项目 | `9.html` |
| 10 | PCB 设计 | `10.html` |
| 11 | 半导体制造工艺讲座和企业参观 | `11.html` |
| 12 | 激光切割 | `12.html` |
| 13 | 期末创新项目 | `13.html` |

---

## 2. 本地预览

最省事的方式：直接双击 `index.html`，浏览器就能打开。

如果想让相对路径、`file://` 限制等行为与线上完全一致，起一个本地静态服务器：

```powershell
cd htmllog-com2026
python -m http.server 8000
# 然后浏览器打开 http://localhost:8000/
```

> 页面不依赖任何外部 CDN，断网也能正常显示。

---

## 3. 发布到 GitHub Pages

### 3.1 先建仓库

在 GitHub 上新建一个**空仓库**（不要勾选 README / .gitignore / License），仓库名二选一：

| 仓库名 | 访问地址 | 说明 |
|--------|----------|------|
| `<用户名>.github.io` | `https://<用户名>.github.io/` | 地址最短，推荐 |
| `htmllog` | `https://<用户名>.github.io/htmllog/` | 站点路径带仓库名，同样可用 |

### 3.2 上传代码

第一次推送（把 `<用户名>` 换成你自己的）：

```powershell
cd htmllog-com2026
git remote add origin https://github.com/<用户名>/<仓库名>.git
git push -u origin main
```

以后每次改完内容：

```powershell
git add -A
git commit -m "docs: 补充第 6 章嵌入式实验记录"
git push
```

更省事：直接**双击 `2-一键推送到GitHub.bat`**，在弹出的窗口里输入用户名，
它会自动提交、配好 remote 并推送。等价的手动命令是：

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy.ps1
```

### 3.3 打开 Pages

1. 进入仓库 → **Settings** → 左侧 **Pages**；
2. **Source** 选 `Deploy from a branch`；
3. **Branch** 选 `main`，目录选 `/ (root)`，点 **Save**；
4. 等 1~2 分钟，页面顶部会出现访问地址，形如 `https://<用户名>.github.io/`。

之后每次 `git push`，线上会在几十秒内自动更新，**不需要再手动上传任何文件**。

### 3.4 提交前需要改的两个地方

- [x] `0.html` 里的 **学号**（2025115498）和 **专业班级**（大功率半导体 04 班）已经填好；
      要改的话双击 `1-填写个人信息.bat` 重新输入即可；
- [ ] 确认本机的提交邮箱是你的 GitHub 邮箱，否则 GitHub 上的提交不显示你的头像：

```powershell
git config --global user.name  "你的名字"
git config --global user.email "你的GitHub邮箱"
```

---

## 4. 与课程框架的对应关系

课程基础框架把学生站点放在 `JD2026/<用户名>/index.html` 之下（JD = DIY半导体设备线，共 14 章）。
如果老师要求**把本站并入课程汇总仓库**，只需把本仓库的 15 个 HTML 文件和 `assets/` 一起放进对应目录：

```
codes2things-people/
└─ JD2026/
   └─ sunqihan2025115498/
      ├─ index.html
      ├─ 0.html … 13.html
      └─ assets/
```

因为页面内部全部使用**相对路径**，放在任何子目录下都能正常显示，不需要改链接。

---

## 5. 提交到 Gitee（课程汇总表要的是 gitee 链接）

汇总表里同学们交的都是 `https://gitee.com/...`，所以除了 GitHub，还要有一份在 Gitee 上。

### 方式 A：Gitee「导入已有仓库」（推荐，全程网页操作）

1. 打开 <https://gitee.com/projects/new>，切到「**导入已有仓库**」；
2. **Git 仓库 URL** 填：
   ```
   https://github.com/hqs951641/hqs951641.github.io
   ```
3. 仓库名填 `htmllog`，可见性选**公开**，点「创建」；
4. Gitee 会自己把全部提交拉过来。完成后地址是：
   ```
   https://gitee.com/<你的Gitee用户名>/htmllog
   ```

### 方式 B：本地再推一份到 Gitee

Gitee 上已有空仓库时，双击 **`4-推送到Gitee.bat`**，输入 Gitee 用户名、一路回车。
第一次会让你输 Gitee 的**用户名 + 密码（或私人令牌）**。

之后本地同时挂着两个远端：

| 远端名 | 地址 | 用哪个脚本推 |
|---|---|---|
| `origin` | GitHub | `2-一键推送到GitHub.bat` |
| `gitee` | Gitee | `4-推送到Gitee.bat` |

两边同步：

```powershell
git push origin main; git push gitee main
```

### 关于 Gitee Pages

Gitee Pages 需要**实名认证**，且不一定对个人开放。但作业要的是「**存放 HTMLLog 的 Git 仓库链接**」，
仓库里有 `index.html` 就满足要求 —— 汇总表里也有同学直接链 `blob/main/index.html`，同样算数。

如果实名认证通过、Pages 也能开，就在「仓库 → 服务 → Gitee Pages」里开启，
地址形如 `https://<用户名>.gitee.io/<仓库名>/`。

---

## 6. 维护约定

- 一个章节一次提交，提交信息写清楚"动了哪一章、动了什么"；
- 图片放 `assets/img/`，文件名用小写英文 + 短横线（GitHub Pages 区分大小写，中文名容易被 URL 编码搞乱）；
- 成品文件（`.hex`、`.stl`、`.step`、视频）放 `files/`；
- 项目源码放 `projects/<项目名>/`；
- 页面里标注 `待补充` 的章节，填完内容后记得把标题旁的状态标签一起改掉。

需要补什么，见 [TODO.md](TODO.md)。
