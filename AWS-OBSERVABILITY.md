# AWS Observability Stack for Spring Boot

Complete guide for monitoring your Spring Boot microservice on AWS.

## 📊 Overview

This Spring Boot application is configured with a **comprehensive observability stack** for AWS:

```
┌─────────────────────────────────────────────────────────┐
│                   Spring Boot App                        │
│  ┌────────────┬────────────┬─────────────────────────┐ │
│  │  Metrics   │   Logs     │       Traces            │ │
│  │ Prometheus │   JSON     │       X-Ray             │ │
│  └─────┬──────┴──────┬─────┴──────────┬──────────────┘ │
└────────┼─────────────┼────────────────┼────────────────┘
         │             │                │
         ▼             ▼                ▼
   ┌─────────┐   ┌──────────┐    ┌──────────┐
   │   AMP   │   │CloudWatch│    │  X-Ray   │
   │Prometheus│   │   Logs   │    │ Console  │
   └────┬────┘   └─────┬────┘    └─────┬────┘
        │              │               │
        ▼              ▼               ▼
   ┌─────────┐   ┌──────────┐    ┌──────────┐
   │   AMG   │   │CloudWatch│    │ServiceLens│
   │ Grafana │   │ Insights │    │          │
   └─────────┘   └──────────┘    └──────────┘
```

## 🎯 Three Pillars of Observability

### 1️⃣ **METRICS** - Understanding System Health

**Technologies:**
- **Primary:** AWS Managed Prometheus (AMP)
- **Visualization:** AWS Managed Grafana (AMG)
- **Endpoint:** `/actuator/prometheus` (188+ metrics)

**What You Get:**
- JVM memory, CPU, GC metrics
- HTTP request rates, latencies, error rates
- Thread pools, connection pools
- Custom business metrics

**AWS Services:**
```bash
# Create AMP Workspace
aws amp create-workspace \
  --alias spring-boot-demo \
  --region us-east-1

# Create AMG Workspace
aws grafana create-workspace \
  --workspace-name spring-boot-demo \
  --authentication-providers AWS_SSO
```

**Key Dashboards:**
- JVM Micrometer (Grafana Dashboard #4701)
- Spring Boot Statistics (#11378)
- Custom business metrics

---

### 2️⃣ **LOGS** - Debugging and Troubleshooting

**Technologies:**
- **Collection:** CloudWatch Logs
- **Format:** Structured JSON (via Logstash encoder)
- **Analysis:** CloudWatch Insights

**Log Structure:**
```json
{
  "timestamp": "2025-11-21T15:30:45.123Z",
  "level": "INFO",
  "thread": "http-nio-8080-exec-1",
  "logger": "com.example.demo.HelloController",
  "message": "Request received: GET /api/hello",
  "application": "demo",
  "environment": "production",
  "traceId": "1-67abc123-456def789",
  "spanId": "789abc456def"
}
```

**CloudWatch Insights Queries:**

**Query 1: Error Rate**
```sql
fields @timestamp, level, message, exception
| filter level = "ERROR"
| stats count() by bin(5m)
```

**Query 2: API Latency (P95, P99)**
```sql
fields @timestamp, message, duration
| filter message like /api\/hello/
| stats avg(duration), pct(duration, 95), pct(duration, 99) by bin(1m)
```

**Query 3: Top Errors**
```sql
fields @timestamp, exception, message
| filter level = "ERROR"
| stats count() by exception
| sort count desc
| limit 10
```

---

### 3️⃣ **TRACES** - Distributed Request Tracking

**Technologies:**
- **AWS X-Ray:** End-to-end request tracing
- **ServiceLens:** Service map visualization

**What You Get:**
- Request flow across services
- Latency breakdown by service
- Error tracking across boundaries
- Service dependency maps

**X-Ray Segments:**
```
Request → Load Balancer → Spring Boot → Database
   1ms         2ms            15ms        12ms
                          └─ External API: 8ms
Total: 30ms
```

---

## 🚀 Deployment Options

### **Option A: EKS (Elastic Kubernetes Service)**

**Architecture:**
```
EKS Cluster
├── Spring Boot Pods (your app)
├── Prometheus Server (scrapes pods → sends to AMP)
├── X-Ray DaemonSet (receives traces)
└── Fluent Bit DaemonSet (ships logs to CloudWatch)
```

**Setup:**
1. Deploy app using `k8s-deployment.yaml`
2. Deploy Prometheus with `aws-observability-stack.yaml`
3. Configure service account with AMP write permissions
4. Deploy X-Ray daemon
5. Configure Fluent Bit for log shipping

**Cost:** ~$73/month for t3.medium nodes + data transfer

---

### **Option B: ECS/Fargate (Easiest)**

**Architecture:**
```
ECS Service
├── Task: Spring Boot Container
│   ├── App container (port 8080)
│   └── X-Ray sidecar
└── CloudWatch Logs integration (built-in)
```

**Setup:**
1. Build Docker image
2. Push to ECR
3. Deploy using `aws-ecs-task-definition.json`
4. Configure AMP scraper to pull from ECS endpoints

**Cost:** ~$30-50/month for 0.5 vCPU / 1GB tasks

---

### **Option C: Lambda (Serverless)**

**Architecture:**
- Spring Boot as Lambda function (using SnapStart)
- CloudWatch Logs (automatic)
- X-Ray (enabled via configuration)
- CloudWatch Metrics (custom)

**Cost:** Pay per request, ~$0.20 per million requests

---

## 📈 Monitoring Costs

| Service | Usage | Monthly Cost |
|---------|-------|--------------|
| AWS Managed Prometheus | 10M samples/month | ~$10 |
| AWS Managed Grafana | 1 workspace, 5 users | ~$9 |
| CloudWatch Logs | 10GB ingestion, 1GB storage | ~$6 |
| CloudWatch Insights | 10 queries/day | ~$1 |
| X-Ray | 1M requests, 100K traces stored | ~$5 |
| **Total** | | **~$31/month** |

**At scale (100M requests/month):**
- ~$150-200/month

---

## 🔧 Configuration

### **Enable AWS Profile**

Run your application with AWS configuration:

```bash
# Local testing (requires AWS credentials)
./gradlew bootRun --args='--spring.profiles.active=aws'

# In container/ECS
docker run -e SPRING_PROFILES_ACTIVE=aws \
  -e AWS_REGION=us-east-1 \
  spring-boot-demo:latest
```

### **IAM Permissions Required**

**Task Role (ECS) or Node Role (EKS):**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "xray:PutTraceSegments",
        "xray:PutTelemetryRecords"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:*:*:log-group:/aws/*/spring-boot-demo*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "cloudwatch:PutMetricData"
      ],
      "Resource": "*"
    }
  ]
}
```

---

## 🎨 Grafana Dashboards

### **Pre-built Dashboards:**

1. **JVM Micrometer (ID: 4701)**
   - Heap/Non-heap memory
   - GC activity
   - Thread states
   - Class loading

2. **Spring Boot 2.1+ Statistics (ID: 11378)**
   - HTTP metrics
   - Tomcat metrics
   - Logback events
   - System metrics

3. **Custom Business Metrics**
   - Request count by endpoint
   - Error rates
   - Response time percentiles

### **Import to AMG:**
```bash
# Get your AMG workspace URL
aws grafana describe-workspace \
  --workspace-id g-xxxxxxxxxx

# Login and import dashboard by ID: 4701
```

---

## 🚨 Alerting

### **CloudWatch Alarms**

**High Error Rate:**
```bash
aws cloudwatch put-metric-alarm \
  --alarm-name spring-boot-high-errors \
  --metric-name http.server.requests \
  --namespace SpringBoot/Demo \
  --statistic Sum \
  --period 300 \
  --threshold 10 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 2 \
  --dimensions Name=status,Value=500
```

**High Memory Usage:**
```bash
aws cloudwatch put-metric-alarm \
  --alarm-name spring-boot-high-memory \
  --metric-name jvm.memory.used \
  --namespace SpringBoot/Demo \
  --statistic Average \
  --period 300 \
  --threshold 450000000 \  # 450MB
  --comparison-operator GreaterThanThreshold
```

### **SNS Integration:**
- Create SNS topic for alerts
- Subscribe email/Slack/PagerDuty
- Link alarms to topic

---

## 📊 Sample CloudWatch Dashboard

```json
{
  "widgets": [
    {
      "type": "metric",
      "properties": {
        "metrics": [
          ["SpringBoot/Demo", "http.server.requests", { "stat": "Sum" }],
          [".", "jvm.memory.used", { "yAxis": "right" }]
        ],
        "period": 300,
        "stat": "Average",
        "region": "us-east-1",
        "title": "Request Count & Memory"
      }
    }
  ]
}
```

---

## 🔍 Troubleshooting

### **Metrics Not Appearing:**
1. Check Prometheus annotations on pods
2. Verify AMP workspace permissions
3. Check Prometheus scraper logs
4. Confirm `/actuator/prometheus` is accessible

### **Logs Not in CloudWatch:**
1. Check IAM permissions for logs:PutLogEvents
2. Verify log group exists
3. Check Fluent Bit/awslogs driver configuration

### **X-Ray Traces Missing:**
1. Verify X-Ray daemon is running
2. Check IAM permissions for xray:PutTraceSegments
3. Confirm daemon address in config (127.0.0.1:2000)
4. Check sampling rate (set to 1.0 for testing)

---

## 🎯 Best Practices

1. **Use Structured Logging** ✅ (Already configured)
   - JSON format for easy parsing
   - Include traceId for correlation

2. **Set Appropriate Sampling** 
   - X-Ray: 10% in production (0.1)
   - 100% for critical paths

3. **Set Metric Cardinality Limits**
   - Don't use unbounded tags (user IDs, etc.)
   - Limit to ~20 unique tag values per metric

4. **Configure Log Retention**
   - Keep 7 days for debugging
   - Archive to S3 for compliance

5. **Set Up Alerts**
   - Error rate > 1%
   - P95 latency > 500ms
   - Memory > 80%

---

## 💰 Cost Optimization

1. **Reduce X-Ray Sampling:** 0.1 instead of 1.0 (-80% cost)
2. **Log Filtering:** Only ship ERROR/WARN to CloudWatch
3. **Metric Aggregation:** Use Prometheus aggregation before AMP
4. **S3 Log Archival:** Move old logs to S3 Glacier
5. **Reserved Capacity:** For predictable workloads

---

## 📚 Additional Resources

- [AWS Observability Best Practices](https://aws.amazon.com/architecture/well-architected/)
- [Spring Boot Actuator Guide](https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html)
- [AWS X-Ray Developer Guide](https://docs.aws.amazon.com/xray/)
- [Grafana Dashboard Repository](https://grafana.com/grafana/dashboards/)

---

## 🎓 Summary

Your Spring Boot app is now **production-ready** with:

✅ **Metrics:** Prometheus → AWS Managed Prometheus → Grafana  
✅ **Logs:** Structured JSON → CloudWatch Logs → Insights  
✅ **Traces:** X-Ray SDK → X-Ray Daemon → ServiceLens  
✅ **Alerts:** CloudWatch Alarms → SNS  
✅ **Cost:** ~$30-50/month for moderate traffic  

**Next Steps:**
1. Deploy to ECS/EKS
2. Create AMP + AMG workspaces
3. Import Grafana dashboards
4. Set up CloudWatch alarms
5. Test end-to-end observability

