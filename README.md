# 从代码到实物：造你所想 · 个人日志（HTMLLog）

孙启涵的课程个人日志网站。纯静态 HTML，无构建步骤，可直接部署到 GitHub Pages / Gitee Pages。

> 页面结构参照课程基础框架：<https://swjtufablab.github.io/codes2things-people/>
> —— 首页列出 0~11 共 12 个章节目录，每章一页，页内提供「返回首页 / 上一条 / 下一条」导航。

---

## 1. 目录结构

```
.
├─ index.html            首页：课程抬头 + 12 章目录 + 记录规范 + 更新记录
├─ 0.html … 11.html      12 个章节
├─ assets/
│  ├─ css/style.css      全站样式（响应式、深色模式、打印样式）
│  ├─ js/main.js         主题切换 + 自动生成页内目录（禁用 JS 也能正常阅读）
│  └─ img/               截图、示意图、favicon
├─ files/                成品文件（固件、模型、照片、视频）—— 目前为空，按需放
├─ projects/             项目源码与设计文件，按项目分目录 —— 目前为空，按需放
├─ README.md             本文件
└─ TODO.md               还需要补充的内容清单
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
| 6 | 嵌入式计算 | `6.html` |
| 7 | 中期创客项目 | `7.html` |
| 8 | PCB 设计 | `8.html` |
| 9 | 激光切割 | `9.html` |
| 10 | 设计思维 | `10.html` |
| 11 | 期末创新项目 | `11.html` |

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

也可以直接运行本仓库附带的脚本，它会问你用户名并自动配好 remote：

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

- [ ] `0.html` 里的 **学号** 和 **专业班级**（现在写的是"待填写"）；
- [ ] 确认本机的提交邮箱是你的 GitHub 邮箱，否则 GitHub 上的提交不显示你的头像：

```powershell
git config --global user.name  "你的名字"
git config --global user.email "你的GitHub邮箱"
```

---

## 4. 与课程框架的对应关系

课程基础框架把学生站点放在 `COM2026/<用户名>/index.html` 之下。
如果老师要求**把本站并入课程汇总仓库**，只需把本仓库的 13 个 HTML 文件和 `assets/` 一起放进对应目录：

```
codes2things-people/
└─ COM2026/
   └─ <你的用户名含学号>/
      ├─ index.html
      ├─ 0.html … 11.html
      └─ assets/
```

因为页面内部全部使用**相对路径**，放在任何子目录下都能正常显示，不需要改链接。

---

## 5. 维护约定

- 一个章节一次提交，提交信息写清楚"动了哪一章、动了什么"；
- 图片放 `assets/img/`，文件名用小写英文 + 短横线（GitHub Pages 区分大小写，中文名容易被 URL 编码搞乱）；
- 成品文件（`.hex`、`.stl`、`.step`、视频）放 `files/`；
- 项目源码放 `projects/<项目名>/`；
- 页面里标注 `待补充` 的章节，填完内容后记得把标题旁的状态标签一起改掉。

需要补什么，见 [TODO.md](TODO.md)。
