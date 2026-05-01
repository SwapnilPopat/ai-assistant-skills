---
name: data-engineering
description: Design and operate reliable data pipelines (batch and streaming), warehouses, lakehouses, and transformation layers. Use when building ingestion, ELT/ETL, dbt models, orchestration with Airflow/Dagster/Prefect, or enforcing data quality and contracts.
source: self
date_added: 2026-04-30
---

# Data Engineering

Build trustworthy, observable, and cost-aware data platforms. Optimize for correctness, freshness, and lineage before performance.

## When to Use

- Designing a new pipeline (batch or streaming) or migrating an existing one.
- Modeling a warehouse/lakehouse (Snowflake, BigQuery, Databricks, Redshift, DuckDB).
- Adding dbt models, tests, semantic layer, or CDC ingestion.
- Triaging failed loads, schema drift, late-arriving data, or backfills.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Warehouse / Lakehouse | Snowflake, BigQuery, Databricks, or Iceberg/Delta on object storage |
| Transformation | dbt Core or dbt Cloud (SQL-first); SQLMesh as alternative |
| Orchestration | Airflow 2.10+, Dagster, or Prefect 3 |
| Streaming | Kafka + Flink/Spark Streaming or Kinesis/Pub/Sub |
| CDC | Debezium, Fivetran, Airbyte, or native (Snowpipe Streaming) |
| Catalog / Lineage | OpenLineage, Unity Catalog, DataHub, Atlan |
| Quality | dbt tests, Great Expectations, Soda, Elementary |
| Format | Parquet + Iceberg/Delta/Hudi for table format |

## Core Principles

1. **Idempotency.** Every task is safely re-runnable. Use deterministic partitions and `MERGE` over `INSERT`.
2. **Contracts at boundaries.** Producers publish a schema (Avro/JSON Schema/Protobuf) with versioning; breaking changes require a new version.
3. **Layered modeling.** Raw -> staging -> marts (medallion: bronze/silver/gold). No skipping layers in production models.
4. **Tests as gates.** Required dbt tests on every model: `not_null` and `unique` on PKs, `relationships` on FKs, freshness on sources.
5. **Lineage by default.** Emit OpenLineage events from orchestrator. PII columns tagged in catalog.
6. **Backfill is a first-class operation.** Pipelines accept a date/partition range parameter; never hardcode "yesterday".
7. **Cost is a metric.** Track $/run, scanned bytes, and warehouse credits per model. Alert on regressions.

## Anti-Patterns

- "SELECT *" in production models (breaks on schema change, inflates cost).
- Mixing transformation logic in ingestion code.
- Truncate-and-reload on large tables instead of incremental/MERGE.
- Orchestrator DAGs with hidden state (XCom abuse, mutable globals).
- Treating streaming as "fast batch" — ignoring watermarks, late events, exactly-once semantics.
- One giant dbt model. Cap at ~200 lines; refactor with CTEs or intermediate models.

## Workflow

1. **Define the contract.** What does the consumer need, at what freshness, with what SLA?
2. **Map sources** and CDC strategy (full snapshot, incremental, log-based).
3. **Model in layers** with tests on each layer.
4. **Orchestrate** with retries, sensors for source readiness, and SLA alerts.
5. **Observe**: data quality dashboards, freshness, row-count anomalies, cost per model.
6. **Document** in catalog: ownership, PII classification, downstream consumers.

## Quality Gates

- All sources have freshness checks.
- All marts have at least one uniqueness + non-null test on the grain.
- PR includes `dbt build --select state:modified+` in CI against a sample.
- Pipeline failure pages a defined owner; runbook linked in DAG description.

## References

- dbt best practices: https://docs.getdbt.com/best-practices
- Airflow concepts: https://airflow.apache.org/docs/
- Iceberg spec: https://iceberg.apache.org/spec/
- OpenLineage: https://openlineage.io/
- Designing Data-Intensive Applications (Kleppmann)
