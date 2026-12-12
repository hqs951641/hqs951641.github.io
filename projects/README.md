# projects/

这里放**源码与设计文件**，按项目建子目录：

```
projects/
├─ midterm/            中期创客项目
│  ├─ firmware/
│  ├─ cad/
│  └─ pcb/
└─ final/              期末创新项目
```

建议加一个 `.gitignore` 排除编译产物（如 Keil 的 `Objects/`、`Listings/`），
只提交"人写的东西"：源码、工程文件、原理图、模型源文件。
