# claude-guard-plugin

一个 Claude Code 插件，在提交代码前自动进行 **OWASP Top 10 安全扫描和代码质量检查**。

## 为什么需要它

AI 辅助编程最大的痛点之一是**缺乏全局安全意识**——AI 专注于让代码跑起来，却经常忽略生成代码中隐藏的安全漏洞。`claude-guard-plugin` 在你的工作流中加入了安全优先的审查步骤，帮你在代码进入仓库前拦截风险。

## 功能

`/guard` 会扫描你的暂存文件或指定文件，检查以下问题：

### 安全扫描（OWASP Top 10）
- **注入攻击** — SQL 注入、命令注入、代码注入（`eval`、`exec`、`os.system` 等）
- **XSS 跨站脚本** — `innerHTML`、`dangerouslySetInnerHTML`、`document.write()` 使用未过滤的数据
- **访问控制缺陷** — 缺少鉴权检查、过于宽松的 CORS 配置（`*`）
- **加密失败** — 硬编码的密码、API 密钥、Token、弱哈希算法（MD5/SHA1）
- **安全配置错误** — 生产环境开启调试模式、默认凭据
- **路径遍历** — 未过滤的文件路径、`../` 利用
- **其他** — 禁用 SSL 验证、日志中泄露敏感数据、不安全的反序列化

### 代码质量检查
- 空的 catch/except 块（静默吞掉异常）
- TODO/FIXME/HACK 注释
- 生产代码中的 console.log / print 语句
- 被注释掉的代码块
- 超过 100 行的函数
- 深度嵌套代码（4 层以上）

## 安装

```bash
claude plugin add wxggzz/claude-guard-plugin
```

或者克隆到本地安装：

```bash
git clone https://github.com/wxggzz/claude-guard-plugin.git
claude plugin add ./claude-guard-plugin
```

## 使用方法

```bash
# 扫描暂存文件（默认）
/guard

# 显式扫描暂存文件
/guard --staged

# 扫描指定文件
/guard src/api/auth.js

# 扫描指定目录
/guard src/
```

## 输出示例

```
====================================
  GUARD - Pre-Commit Security Report
====================================

Scanned: 3 files
Date: 2026-04-07 14:30

--- CRITICAL (必须在提交前修复) ---

[SECURITY] src/api/users.js:42
  Category: A03:2021 - Injection
  Issue: SQL 查询使用字符串拼接用户输入
  Risk: 攻击者可执行任意 SQL 命令，导致数据泄露
  Fix: 使用参数化查询: db.query('SELECT * FROM users WHERE id = ?', [userId])

--- WARNING (建议修复) ---

[QUALITY] src/utils/helper.js:15
  Issue: 空的 catch 块静默吞掉了异常
  Suggestion: 记录错误或显式处理: catch(e) { logger.error(e) }

--- INFO ---

[INFO] src/config.js:3
  Note: 发现 TODO 注释 - "TODO: add rate limiting"

====================================
  Summary: 1 critical | 1 warnings | 1 info
  Verdict: FAIL
====================================
```

## 支持语言

支持 Claude Code 能处理的所有语言，包括：
JavaScript / TypeScript、Python、Go、Rust、Java、C/C++、Ruby、PHP 等。

## 开源协议

MIT
