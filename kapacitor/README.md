# Kapacitor integration (InfluxDB 2.x)

This setup adds Kapacitor 1.6 to the existing InfluxDB 2 stack for batch-mode tasks. InfluxDB 2 does not support Kapacitor stream subscriptions; use **batch tasks** that run periodic queries via the v1 compatibility API.

## Prerequisites
- InfluxDB 2 bucket: `telegraf` in org `myorg` (already created by compose).
- Ensure an InfluxDB 2 **API token** with read access to the `telegraf` bucket in org `myorg` is available (compose creates an admin token stored at `influxdb2/influxdb2-admin-token`).

Example (adjust as needed):

Update `kapacitor/kapacitor.conf` to set `token` to your InfluxDB 2 token and keep `urls = ["http://influxdb2:8086"]`. Subscriptions should remain disabled.

## Running
1. Start services:
```bash
docker compose up -d kapacitor
```
Kapacitor connects to `http://influxdb2:8086` in the `monitoring` network.

## Load the example task
Use the Kapacitor CLI or API to define/enable tasks.

```bash
# Inside the kapacitor container
docker compose exec kapacitor bash -lc "cat /kapacitor/tasks/cpu_alert.tick | kapacitor define cpu_alert -type batch -tick - && kapacitor enable cpu_alert"

# Check tasks
docker compose exec kapacitor kapacitor list tasks
```

Logs are written to `/var/lib/kapacitor/alerts.log` inside the container.

## Notes and limitations
- Stream tasks (`|stream`) and subscriptions are **not supported** with InfluxDB 2.
- TICKscripts must use `batch |query` nodes with InfluxQL against the v1 compatibility API.
- Consider InfluxDB 2 **Tasks + Alerts (Flux)** for native alerting if you need streaming behavior.

## Windows quick scripts
From the workspace root, run these helpers:

```powershell
# Start Kapacitor and load the example task
./scripts/load-kapacitor-task.ps1
```

If you change org or bucket names, adjust both the script parameters and the InfluxQL in [kapacitor/tasks/cpu_alert.tick](kapacitor/tasks/cpu_alert.tick).

## Additional example tasks
- [kapacitor/tasks/mem_alert.tick](kapacitor/tasks/mem_alert.tick): alert on high memory `mem.used_percent`.
- [kapacitor/tasks/disk_alert.tick](kapacitor/tasks/disk_alert.tick): alert on high disk `disk.used_percent` (path `/`).

Load all example tasks at once:

```powershell
./scripts/load-kapacitor-tasks.ps1
```
