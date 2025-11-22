# Quick Observability Integration Guide

## ✅ What You Have Now

Your Spring Boot app exposes these key metrics:

### 1️⃣ **Health Monitoring**
```bash
# Overall health
curl http://localhost:8080/actuator/health

# Kubernetes liveness probe
curl http://localhost:8080/actuator/health/liveness

# Kubernetes readiness probe
curl http://localhost:8080/actuator/health/readiness
```

**Response:**
```json
{
  "status": "UP",
  "components": {
    "diskSpace": { "status": "UP", "details": {...} },
    "livenessState": { "status": "UP" },
    "readinessState": { "status": "UP" }
  }
}
```

---

### 2️⃣ **Request Count & Performance**
```bash
# Get request metrics
curl http://localhost:8080/actuator/metrics/http.server.requests | jq

# See requests by URI
curl 'http://localhost:8080/actuator/metrics/http.server.requests?tag=uri:/api/hello' | jq
```

**Key Metrics:**
- `COUNT` - Total number of requests
- `TOTAL_TIME` - Total time spent
- `MAX` - Max response time

**Tags available:**
- `uri` - Request path
- `status` - HTTP status code (200, 500, etc.)
- `method` - HTTP method (GET, POST, etc.)
- `outcome` - SUCCESS, CLIENT_ERROR, SERVER_ERROR
- `error` - Error type (if any)

---

### 3️⃣ **Error Tracking**
```bash
# Trigger a test error
curl http://localhost:8080/api/error-test

# Check error metrics
curl http://localhost:8080/actuator/prometheus | grep 'status="5'
```

Errors are tracked with:
- HTTP status codes (4xx, 5xx)
- Exception types
- Error rates
- Failed request count

---

### 4️⃣ **Custom Business Metrics**
```bash
# Your custom stats endpoint
curl http://localhost:8080/api/stats
```

**Response:**
```json
{
  "totalRequests": 125,
  "totalErrors": 3,
  "errorRate": 2.4
}
```

---

## 🚀 Integration Options

### **Option 1: Simple Dashboard Script (Local)**

```bash
# Make script executable
chmod +x monitor.sh

# Run dashboard
./monitor.sh
```

**Output:**
```
╔════════════════════════════════════════════════════════╗
║       Spring Boot Observability Dashboard             ║
╚════════════════════════════════════════════════════════╝

📊 1. HEALTH STATUS
   Status: ✓ UP
   Liveness: UP
   Readiness: UP

📈 2. REQUEST METRICS
   Total Requests: 125
   Total Time: 2.450s
   Max Response Time: 48.75ms
   Avg Response Time: 19.6ms

❌ 3. ERROR METRICS
   5xx Errors: ✓ None

💾 4. JVM METRICS
   Memory Used: 107MB
   Live Threads: 23
   Uptime: 345s
...
```

---

### **Option 2: Prometheus + Grafana (Production)**

#### Step 1: Run Prometheus locally

```bash
# Create docker-compose.yml
docker-compose up -d
```

```yaml
version: '3'
services:
  prometheus:
    image: prom/prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
  
  grafana:
    image: grafana/grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin
```

#### Step 2: Access Grafana
- URL: http://localhost:3000
- Login: admin/admin
- Add Prometheus data source: http://prometheus:9090
- Import Dashboard 4701 (JVM Micrometer)

---

### **Option 3: AWS Managed Stack**

See `AWS-OBSERVABILITY.md` for full guide.

**Quick Setup:**
```bash
# 1. Create AWS Managed Prometheus workspace
aws amp create-workspace --alias spring-boot-demo

# 2. Create AWS Managed Grafana workspace
aws grafana create-workspace --workspace-name spring-boot-demo

# 3. Deploy to ECS/EKS with aws-ecs-task-definition.json
```

---

## 📊 Key Metrics to Monitor

### **Golden Signals:**

1. **Latency** - How long requests take
   ```bash
   curl http://localhost:8080/actuator/metrics/http.server.requests
   ```

2. **Traffic** - Request rate
   ```bash
   curl http://localhost:8080/actuator/prometheus | grep http_server_requests_seconds_count
   ```

3. **Errors** - Error rate
   ```bash
   curl http://localhost:8080/actuator/prometheus | grep 'status="5'
   ```

4. **Saturation** - Resource usage
   ```bash
   curl http://localhost:8080/actuator/metrics/jvm.memory.used
   curl http://localhost:8080/actuator/metrics/system.cpu.usage
   ```

---

## 🔔 Setting Up Alerts

### **Prometheus Alert Rules**

Create `alerts.yml`:

```yaml
groups:
  - name: spring_boot_alerts
    interval: 30s
    rules:
      # High error rate
      - alert: HighErrorRate
        expr: rate(http_server_requests_seconds_count{status=~"5.."}[5m]) > 0.05
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "High error rate detected"
          description: "Error rate is {{ $value }} requests/sec"
      
      # High latency
      - alert: HighLatency
        expr: http_server_requests_seconds{quantile="0.95"} > 0.5
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "95th percentile latency > 500ms"
      
      # High memory usage
      - alert: HighMemoryUsage
        expr: jvm_memory_used_bytes{area="heap"} / jvm_memory_max_bytes{area="heap"} > 0.8
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "JVM heap usage > 80%"
```

---

## 🧪 Testing Your Metrics

Run this test script:

```bash
#!/bin/bash
# test-metrics.sh

echo "Making 100 successful requests..."
for i in {1..100}; do
  curl -s http://localhost:8080/api/hello > /dev/null
done

echo "Making 10 error requests..."
for i in {1..10}; do
  curl -s http://localhost:8080/api/error-test > /dev/null 2>&1
done

echo "Checking metrics..."
curl -s http://localhost:8080/api/stats | jq

echo "Request breakdown by status:"
curl -s http://localhost:8080/actuator/prometheus | grep 'http_server_requests_seconds_count' | grep uri=\"/api
```

---

## 📈 Metrics Endpoints Summary

| Endpoint | Purpose | Format |
|----------|---------|--------|
| `/actuator/health` | Service health | JSON |
| `/actuator/health/liveness` | K8s liveness probe | JSON |
| `/actuator/health/readiness` | K8s readiness probe | JSON |
| `/actuator/metrics` | List all metrics | JSON |
| `/actuator/metrics/{name}` | Specific metric | JSON |
| `/actuator/prometheus` | All metrics (Prometheus format) | Text |
| `/api/stats` | Custom business metrics | JSON |

---

## 🔍 Troubleshooting

### Metrics not showing up?
```bash
# Check if actuator endpoints are exposed
curl http://localhost:8080/actuator | jq '.["_links"]'

# Check specific metric
curl http://localhost:8080/actuator/metrics/http.server.requests
```

### Health check failing?
```bash
# Check details
curl http://localhost:8080/actuator/health | jq

# Check individual components
curl http://localhost:8080/actuator/health/diskSpace
```

### No requests being tracked?
```bash
# Make a test request
curl http://localhost:8080/api/hello

# Check immediately
curl http://localhost:8080/actuator/metrics/http.server.requests | jq '.measurements[] | select(.statistic=="COUNT")'
```

---

## 🎯 Next Steps

1. ✅ **Local Testing**
   - Run `./monitor.sh` to see live dashboard
   - Test error tracking with `/api/error-test`

2. **Development Environment**
   - Set up Prometheus + Grafana with Docker Compose
   - Import JVM dashboard (4701)
   - Create custom dashboards

3. **Production (AWS)**
   - Deploy to ECS/EKS
   - Set up AWS Managed Prometheus
   - Configure AWS Managed Grafana
   - Set up CloudWatch alarms

---

## 📚 Resources

- **Micrometer Documentation**: https://micrometer.io/docs
- **Spring Boot Actuator**: https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html
- **Prometheus**: https://prometheus.io/docs
- **Grafana Dashboards**: https://grafana.com/grafana/dashboards/
- **AWS Observability**: See `AWS-OBSERVABILITY.md`

