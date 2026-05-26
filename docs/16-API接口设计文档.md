# 16 - API 接口设计文档

> **置信度：97/100**

---

## 一、API 设计原则

- **RESTful** 风格，资源导向 URL 设计
- **JSON** 请求/响应格式
- **统一响应结构**：`{ "code": 0, "data": {}, "message": "ok" }`
- **分页统一**：`{ "items": [], "total": 100, "page": 1, "page_size": 20 }`
- **认证方式**：`Authorization: Bearer <JWT>`（Web）或 `X-API-Key: <key>`（API）

---

## 二、统一响应格式

### 成功响应
```json
{
  "code": 0,
  "data": { ... },
  "message": "ok"
}
```

### 分页响应
```json
{
  "code": 0,
  "data": {
    "items": [ ... ],
    "total": 200,
    "page": 1,
    "page_size": 20
  },
  "message": "ok"
}
```

### 错误响应
```json
{
  "code": 40001,
  "data": null,
  "message": "用户名已存在"
}
```

### 错误码定义

| 错误码 | HTTP 状态码 | 说明 |
|--------|-----------|------|
| 0 | 200 | 成功 |
| 40001 | 400 | 参数校验失败 |
| 40101 | 401 | 未认证 |
| 40102 | 401 | Token 过期 |
| 40301 | 403 | 无权限 |
| 40401 | 404 | 资源不存在 |
| 40901 | 409 | 资源冲突（如重名） |
| 50001 | 500 | 服务器内部错误 |
| 50002 | 503 | 服务暂时不可用 |

---

## 三、API Endpoint 列表

### 3.1 认证模块 `/api/v1/auth`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/auth/register` | 用户注册 | 否 |
| POST | `/api/v1/auth/login` | 用户登录，返回 JWT | 否 |
| POST | `/api/v1/auth/refresh` | 刷新 Token | 否 (refresh token) |
| GET | `/api/v1/auth/me` | 获取当前用户信息 | 是 |
| POST | `/api/v1/auth/api-keys` | 创建 API Key | 是 |
| GET | `/api/v1/auth/api-keys` | 列出 API Key | 是 |
| DELETE | `/api/v1/auth/api-keys/{key_id}` | 吊销 API Key | 是 |

#### POST /api/v1/auth/register

**Request**:
```json
{
  "username": "zhangming",
  "email": "zhangming@example.com",
  "password": "SecureP@ss123",
  "display_name": "张明"
}
```

**Response**:
```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "username": "zhangming",
    "email": "zhangming@example.com",
    "display_name": "张明",
    "created_at": "2026-05-20T10:00:00Z"
  },
  "message": "ok"
}
```

#### POST /api/v1/auth/login

**Request**:
```json
{
  "username": "zhangming",
  "password": "SecureP@ss123"
}
```

**Response**:
```json
{
  "code": 0,
  "data": {
    "access_token": "eyJ...",
    "refresh_token": "eyJ...",
    "token_type": "bearer",
    "expires_in": 86400
  },
  "message": "ok"
}
```

---

### 3.2 项目管理 `/api/v1/projects`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/projects` | 创建项目 | 是 |
| GET | `/api/v1/projects` | 获取项目列表 | 是 |
| GET | `/api/v1/projects/{id}` | 获取项目详情 | 是 |
| PUT | `/api/v1/projects/{id}` | 更新项目 | 是 |
| DELETE | `/api/v1/projects/{id}` | 删除项目（软删除） | 是 |
| GET | `/api/v1/projects/{id}/members` | 获取项目成员 | 是 |
| POST | `/api/v1/projects/{id}/members` | 添加成员 | 是 |
| DELETE | `/api/v1/projects/{id}/members/{user_id}` | 移除成员 | 是 |

---

### 3.3 Agent 管理 `/api/v1/projects/{project_id}/agents`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/projects/{project_id}/agents` | 注册 Agent | 是 |
| GET | `/api/v1/projects/{project_id}/agents` | Agent 列表 | 是 |
| GET | `/api/v1/projects/{project_id}/agents/{id}` | Agent 详情 | 是 |
| PUT | `/api/v1/projects/{project_id}/agents/{id}` | 更新 Agent | 是 |
| DELETE | `/api/v1/projects/{project_id}/agents/{id}` | 删除 Agent | 是 |

#### POST /api/v1/projects/{project_id}/agents

**Request**:
```json
{
  "name": "CustomerBot",
  "version": "1.3.0",
  "description": "智能客服 Agent",
  "endpoint_url": "http://agent-service:8080/api/chat",
  "config": {
    "model": "gpt-4",
    "temperature": 0.1
  }
}
```

---

### 3.4 数据集管理 `/api/v1/projects/{project_id}/datasets`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/projects/{project_id}/datasets` | 创建数据集 | 是 |
| GET | `/api/v1/projects/{project_id}/datasets` | 数据集列表 | 是 |
| GET | `/api/v1/projects/{project_id}/datasets/{id}` | 数据集详情 | 是 |
| PUT | `/api/v1/projects/{project_id}/datasets/{id}` | 更新数据集 | 是 |
| DELETE | `/api/v1/projects/{project_id}/datasets/{id}` | 删除数据集 | 是 |
| POST | `/api/v1/projects/{project_id}/datasets/{id}/items` | 添加数据条目 | 是 |
| GET | `/api/v1/projects/{project_id}/datasets/{id}/items` | 获取条目列表（分页） | 是 |
| PUT | `/api/v1/projects/{project_id}/datasets/{id}/items/{item_id}` | 更新条目 | 是 |
| DELETE | `/api/v1/projects/{project_id}/datasets/{id}/items/{item_id}` | 删除条目 | 是 |
| POST | `/api/v1/projects/{project_id}/datasets/{id}/import` | 批量导入（JSON/CSV） | 是 |
| GET | `/api/v1/projects/{project_id}/datasets/{id}/export` | 导出数据集 | 是 |

#### POST .../datasets/{id}/import (multipart/form-data)

**Request**: 文件上传 `file` (JSON/CSV)

**Response**:
```json
{
  "code": 0,
  "data": {
    "imported_count": 200,
    "failed_count": 0,
    "errors": []
  },
  "message": "ok"
}
```

---

### 3.5 评测管理 `/api/v1/projects/{project_id}/evaluations`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/projects/{project_id}/evaluations` | 创建评测任务 | 是 |
| GET | `/api/v1/projects/{project_id}/evaluations` | 评测任务列表 | 是 |
| GET | `/api/v1/projects/{project_id}/evaluations/{id}` | 评测任务详情 | 是 |
| POST | `/api/v1/projects/{project_id}/evaluations/{id}/cancel` | 取消评测 | 是 |
| GET | `/api/v1/projects/{project_id}/evaluations/{id}/results` | 评测结果列表（分页） | 是 |
| GET | `/api/v1/projects/{project_id}/evaluations/{id}/stats` | 评测统计摘要 | 是 |
| GET | `/api/v1/projects/{project_id}/evaluations/{id}/progress` | 评测进度 | 是 |

#### POST .../evaluations

**Request**:
```json
{
  "dataset_id": "uuid",
  "agent_id": "uuid",
  "name": "CustomerBot v1.3.0 全量评测",
  "judge_config": {
    "provider": "openai",
    "model": "gpt-4o",
    "prompt_template": "default",
    "dimensions": ["accuracy", "completeness", "conciseness"],
    "weights": {"accuracy": 0.5, "completeness": 0.3, "conciseness": 0.2}
  },
  "concurrency": 5
}
```

**Response**:
```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "status": "PENDING",
    "total_items": 200
  },
  "message": "评测任务已创建，正在执行中"
}
```

#### GET .../evaluations/{id}/results

**Query Parameters**: `page`, `page_size`, `status` (SUCCESS/FAILURE), `sort_by` (score), `sort_order` (asc/desc)

**Response**:
```json
{
  "code": 0,
  "data": {
    "items": [
      {
        "id": "uuid",
        "dataset_item_id": "uuid",
        "agent_input": "我要退款，订单号...",
        "agent_output": "好的，我来帮您查看...",
        "total_score": 92.0,
        "dimension_scores": {"accuracy": 95, "completeness": 90, "conciseness": 90},
        "judge_reason": "回答准确且完整地...",
        "status": "SUCCESS",
        "trace_id": "uuid",
        "duration_ms": 3200,
        "created_at": "2026-05-20T10:05:00Z"
      }
    ],
    "total": 200,
    "page": 1,
    "page_size": 20
  },
  "message": "ok"
}
```

#### GET .../evaluations/{id}/stats

**Response**:
```json
{
  "code": 0,
  "data": {
    "total_items": 200,
    "success_items": 175,
    "failure_items": 25,
    "pass_rate": 87.5,
    "avg_score": 78.3,
    "dimension_avgs": {
      "accuracy": 82.1,
      "completeness": 75.4,
      "conciseness": 77.5
    },
    "score_distribution": {
      "0-20": 5, "21-40": 8, "41-60": 12,
      "61-80": 30, "81-100": 145
    },
    "avg_duration_ms": 2850
  },
  "message": "ok"
}
```

---

### 3.6 轨迹查看 `/api/v1/projects/{project_id}/traces`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/projects/{project_id}/traces` | 上报 Trace 数据 (SDK/API) | 是(API Key) |
| POST | `/api/v1/projects/{project_id}/traces/batch` | 批量上报 Trace | 是(API Key) |
| GET | `/api/v1/projects/{project_id}/traces` | Trace 列表（分页+搜索） | 是 |
| GET | `/api/v1/projects/{project_id}/traces/{id}` | Trace 详情（含 Spans） | 是 |

#### GET .../traces

**Query Parameters**: `page`, `page_size`, `agent_id`, `status`, `start_time`, `end_time`, `keyword`, `session_id`, `user_id`, `sort_by` (start_time/duration), `sort_order` (desc/asc)

**Response**:
```json
{
  "code": 0,
  "data": {
    "items": [
      {
        "id": "uuid",
        "agent_id": "uuid",
        "agent_name": "CustomerBot v1.3.0",
        "session_id": "sess_789",
        "user_id": "user_12345",
        "input": "我要退款...",
        "output": "好的，我来帮您...",
        "start_time": "2026-05-20T10:00:00Z",
        "duration_ms": 3200,
        "total_tokens": 1250,
        "total_cost": 0.006,
        "status": "SUCCESS",
        "span_count": 5
      }
    ],
    "total": 1500,
    "page": 1,
    "page_size": 20
  },
  "message": "ok"
}
```

#### GET .../traces/{id}

**Response**:
```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "project_id": "uuid",
    "agent_id": "uuid",
    "session_id": "sess_789",
    "user_id": "user_12345",
    "input": "我要退款，订单号 ORD-12345",
    "output": "好的，您的订单目前状态为已签收...",
    "start_time": "2026-05-20T10:00:00Z",
    "end_time": "2026-05-20T10:00:03.200Z",
    "duration_ms": 3200,
    "total_tokens": 1250,
    "total_cost": 0.006,
    "status": "SUCCESS",
    "spans": [
      {
        "span_id": "uuid-1",
        "parent_span_id": null,
        "type": "chain",
        "name": "Agent Executor",
        "start_time": "2026-05-20T10:00:00Z",
        "end_time": "2026-05-20T10:00:03.200Z",
        "status": "success",
        "input": {},
        "output": {},
        "metadata": {}
      }
    ],
    "metadata": {}
  },
  "message": "ok"
}
```

---

### 3.7 Bad Case 管理 `/api/v1/projects/{project_id}/bad-cases`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/projects/{project_id}/bad-cases` | 标记 Bad Case | 是 |
| GET | `/api/v1/projects/{project_id}/bad-cases` | Bad Case 列表 | 是 |
| GET | `/api/v1/projects/{project_id}/bad-cases/{id}` | Bad Case 详情 | 是 |
| PUT | `/api/v1/projects/{project_id}/bad-cases/{id}` | 更新 Bad Case（状态/负责人） | 是 |
| GET | `/api/v1/projects/{project_id}/bad-cases/stats` | Bad Case 统计 | 是 |

#### POST .../bad-cases

**Request**:
```json
{
  "trace_id": "uuid",
  "tag": "hallucination",
  "description": "Agent 编造了不存在的优惠券信息",
  "assignee_id": null
}
```

#### PUT .../bad-cases/{id}

**Request**:
```json
{
  "status": "in_progress",
  "assignee_id": "uuid",
  "resolution": "更新了 Prompt，增加了事实核查指令"
}
```

#### GET .../bad-cases/stats

**Response**:
```json
{
  "code": 0,
  "data": {
    "total": 43,
    "by_status": {"open": 12, "in_progress": 5, "resolved": 23, "closed": 3},
    "by_tag": {"hallucination": 15, "error": 10, "omission": 12, "timeout": 4, "other": 2}
  },
  "message": "ok"
}
```

---

### 3.8 SDK 专用接口

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/v1/sdk/traces` | SDK 上报 Trace（简化版） | API Key |
| GET | `/api/v1/sdk/health` | 健康检查 | API Key |

---

## 四、鉴权方式

### Web 端：JWT Bearer Token
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

### SDK/API：API Key
```
X-API-Key: agev_xxxxxxxxxxxxxxxxxxxx
```

API Key 格式：`agev_` 前缀 + 32 位随机字符串

---

## 五、速率限制

| 接口类型 | 限制 |
|---------|------|
| Trace 上报 | 100 req/s (可配置) |
| 评测创建 | 10 req/min |
| 普通 API | 100 req/min |
| 登录/注册 | 20 req/min |