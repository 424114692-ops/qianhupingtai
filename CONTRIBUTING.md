# 千湖平台协作约定

## 目标

让多人、多个 Agent 在同一个项目目录中协作时，所有改动都有提交记录、作者信息和可回退版本。

## 开发规则

1. 开始工作前先执行 `git status --short`，确认当前目录没有未说明的改动。
2. 一次任务使用一个分支，分支名建议为 `feature/<简短主题>`、`fix/<简短主题>` 或 `agent/<名称>-<主题>`。
3. 同一个文件同一时间只允许一个执行者写入。其他人先查看状态，避免覆盖未提交内容。
4. 修改完成后先运行相关测试，再执行 `node scripts/change-log.mjs` 生成变更快照。
5. 提交信息使用动词开头，例如 `修复报警登录语音`、`增加无人机姿态面板`。
6. 不提交密码、摄像头凭据、SQLite 数据库、运行日志、构建产物和大型视频模型文件。

## 推荐流程

```powershell
git switch -c feature/报警优化
# 修改代码
npm test
node scripts/change-log.mjs
git add <本次任务文件>
git commit -m "完善报警联动"
```

## 多 Agent 协作

- 主负责人负责合并和最终验收。
- 执行 Agent 只修改任务书中列出的文件。
- 审查 Agent 只读代码和差异，不直接改主分支。
- 每次提交前保留测试命令和结果，方便回溯。

## GitHub

本地 Git 建好后，可以通过 `git remote add origin <仓库地址>` 绑定 GitHub，再用 `git push -u origin main` 上传。仓库地址和权限由项目负责人提供。

