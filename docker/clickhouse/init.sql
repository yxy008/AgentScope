-- AgentScope ClickHouse 初始化脚本
-- 创建 Trace 数据表

CREATE DATABASE IF NOT EXISTS agentscope;

-- Trace 记录表（含 Span 数据）
-- ReplacingMergeTree: 按 trace_id 去重，保留最新版本
CREATE TABLE IF NOT EXISTS agentscope.traces (
    id              String DEFAULT '',
    trace_id        String,
    project_id      String,
    agent_id        String DEFAULT '',
    session_id      String DEFAULT '',
    user_id         String DEFAULT '',
    -- 输入输出
    input           String DEFAULT '',
    output          String DEFAULT '',
    -- 时间
    start_time      DateTime64(3),
    end_time        DateTime64(3) DEFAULT toDateTime64('1970-01-01 00:00:00', 3),
    duration_ms     Int64 DEFAULT 0,
    -- 资源
    total_tokens    Int64 DEFAULT 0,
    total_cost      Decimal64(6) DEFAULT 0,
    -- 状态
    status          LowCardinality(String) DEFAULT 'success',
    -- Span 树（JSON 字符串）
    spans           String DEFAULT '[]',
    -- 标签（JSON 字符串，与 metadata 保持一致）
    tags            String DEFAULT '[]',
    -- 元数据
    metadata        String DEFAULT '{}',
    -- 入库时间
    created_at      DateTime64(3) DEFAULT now64(3)
)
ENGINE = ReplacingMergeTree()
PARTITION BY toYYYYMM(start_time)
ORDER BY (project_id, start_time, trace_id)
SETTINGS index_granularity = 8192;

-- 全文搜索索引（input/output）
ALTER TABLE agentscope.traces
ADD INDEX IF NOT EXISTS idx_traces_input input TYPE tokenbf_v1(2048, 3, 0) GRANULARITY 4;

ALTER TABLE agentscope.traces
ADD INDEX IF NOT EXISTS idx_traces_output output TYPE tokenbf_v1(2048, 3, 0) GRANULARITY 4;