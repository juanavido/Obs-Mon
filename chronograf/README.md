# Chronograf + Kapacitor (InfluxDB 2)

Chronograf (1.9) is included to manage Kapacitor and visualize data via InfluxQL. With InfluxDB 2, use the **v1 compatibility** API and a **v1 auth mapping**. Stream subscriptions are not available on InfluxDB 2; Kapacitor runs batch tasks.

## Start Chronograf
```bash
docker compose up -d chronograf
```
Open http://localhost:8888

## Add InfluxDB 2 source (v1 API)
In Chronograf UI:
- Configuration > Add Source
- URL: `http://influxdb2:8086`
- Auth: Basic
- Username/Password: v1 auth you create for Chronograf (see below)

Create v1 auth mapping (Windows PowerShell):
```powershell
./scripts/setup-chronograf-auth.ps1 -Org myorg -Bucket telegraf -Username chronograf -Password chronograf-password
```
> Adjust org/bucket if different. This grants read access for Chronograf to the `telegraf` bucket.

## Add Kapacitor
In Chronograf UI:
- Configuration > Kapacitor
- URL: `http://kapacitor:9092`
- Enable and save

You can manage Kapacitor tasks from Chronograf (define, enable, disable). Note that tasks should be **batch** type against InfluxQL.

## Notes
- Chronograf uses InfluxQL only; Flux is not supported.
- InfluxDB 2 must have v1 auth mapping for any client using Basic Auth (Chronograf/Kapacitor).
- Sample TICKscript is in [../kapacitor/tasks/cpu_alert.tick](../kapacitor/tasks/cpu_alert.tick).
