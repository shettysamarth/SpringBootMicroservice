# 📝 Logging Guide - Where to Find Your Logs

Complete guide for viewing logs in all environments.

---

## 🏠 **LOCAL DEVELOPMENT (Current Setup)**

### **Option 1: View Terminal Output**

Your app runs in Cursor Terminal. Logs go there:

```bash
# Find which terminal
ls -la /Users/sshetty/.cursor/projects/Users-sshetty-learn-SpringBootMicroservice/terminals/

# View specific terminal (your app is in 9.txt)
cat /Users/sshetty/.cursor/projects/Users-sshetty-learn-SpringBootMicroservice/terminals/9.txt

# Follow logs live
tail -f /Users/sshetty/.cursor/projects/Users-sshetty-learn-SpringBootMicroservice/terminals/9.txt
```

### **Option 2: Use Log Viewer Script**

```bash
./view-logs.sh
```

**Menu:**
1. All logs (full)
2. Last 50 lines
3. Follow logs (live tail)
4. Only ERROR logs
5. Only INFO logs
6. Search logs
7. Application startup logs
8. HTTP request logs

### **Option 3: Save Logs to File**

```bash
# Run app with logs to file
./gradlew bootRun > logs/app.log 2>&1 &

# View logs
tail -f logs/app.log

# Filter errors only
tail -f logs/app.log | grep ERROR
```

### **Option 4: Run JAR Directly**

```bash
# Build JAR
./gradlew build

# Run with log file
java -jar build/libs/demo-0.0.1-SNAPSHOT.jar > logs/app.log 2>&1 &

# View logs
tail -f logs/app.log
```

---

## 📊 **LOG LEVELS**

Your application uses these log levels (from most to least verbose):

```
TRACE → DEBUG → INFO → WARN → ERROR
```

### **Current Configuration:**

```yaml
# application.yaml
logging:
  level:
    root: INFO                    # All libraries: INFO level
    com.example.demo: DEBUG       # Your code: DEBUG level (shows more detail)
```

### **Log Examples:**

```java
log.trace("Very detailed debugging info");     // Not shown (below DEBUG)
log.debug("Debug information: {}", variable);  // Shown for com.example.demo
log.info("Important information");             // Shown for everything
log.warn("Warning message");                   // Shown (potential issues)
log.error("Error occurred: {}", exception);    // Shown (actual errors)
```

---

## 🐳 **DOCKER LOGS**

### **View Container Logs:**

```bash
# Run container
docker run -d --name spring-boot-app -p 8080:8080 spring-boot-demo:latest

# View logs
docker logs spring-boot-app

# Follow logs
docker logs -f spring-boot-app

# Last 100 lines
docker logs --tail 100 spring-boot-app

# Since specific time
docker logs --since 5m spring-boot-app

# With timestamps
docker logs -t spring-boot-app
```

### **Save Logs to File:**

```bash
# Export logs
docker logs spring-boot-app > docker-app.log 2>&1

# Or configure Docker to write to file
docker run -d \
  --name spring-boot-app \
  --log-driver json-file \
  --log-opt max-size=10m \
  --log-opt max-file=3 \
  -p 8080:8080 \
  spring-boot-demo:latest
```

---

## ☸️ **KUBERNETES LOGS**

### **View Pod Logs:**

```bash
# Get pod name
kubectl get pods -l app=spring-boot-demo

# View logs from a specific pod
kubectl logs spring-boot-demo-6d8f7b9c4f-abcd1

# Follow logs
kubectl logs -f spring-boot-demo-6d8f7b9c4f-abcd1

# Previous container (if crashed)
kubectl logs --previous spring-boot-demo-6d8f7b9c4f-abcd1

# All pods with label
kubectl logs -l app=spring-boot-demo --tail=100

# Multiple containers (if sidecar)
kubectl logs spring-boot-demo-6d8f7b9c4f-abcd1 -c spring-boot-app

# Since time
kubectl logs spring-boot-demo-6d8f7b9c4f-abcd1 --since=1h

# Last 50 lines
kubectl logs spring-boot-demo-6d8f7b9c4f-abcd1 --tail=50
```

### **Stream Logs from All Pods:**

```bash
# Install stern (better log viewing for K8s)
brew install stern  # Mac
# or
# Ubuntu: sudo apt install stern

# View logs from all pods
stern spring-boot-demo

# With colors and timestamps
stern spring-boot-demo --timestamps
```

### **Export Logs:**

```bash
# Save to file
kubectl logs spring-boot-demo-6d8f7b9c4f-abcd1 > pod-logs.txt

# All pods
for pod in $(kubectl get pods -l app=spring-boot-demo -o name); do
  kubectl logs $pod > "${pod}-logs.txt"
done
```

---

## ☁️ **AWS CLOUDWATCH LOGS**

### **ECS/Fargate Logs:**

Logs automatically go to CloudWatch Logs:
- Log Group: `/ecs/spring-boot-demo`
- Streams: One per task

#### **View in AWS Console:**
```
AWS Console → CloudWatch → Logs → Log Groups → /ecs/spring-boot-demo
```

#### **View with AWS CLI:**

```bash
# List log streams
aws logs describe-log-streams \
  --log-group-name /ecs/spring-boot-demo \
  --order-by LastEventTime \
  --descending

# View recent logs
aws logs tail /ecs/spring-boot-demo --follow

# Filter for errors
aws logs tail /ecs/spring-boot-demo --filter-pattern "ERROR"

# Specific time range
aws logs tail /ecs/spring-boot-demo \
  --since 1h \
  --format short
```

#### **CloudWatch Insights Queries:**

```bash
# Open CloudWatch Insights
aws logs start-query \
  --log-group-name /ecs/spring-boot-demo \
  --start-time $(date -u -d '1 hour ago' +%s) \
  --end-time $(date +%s) \
  --query-string 'fields @timestamp, @message | filter @message like /ERROR/ | sort @timestamp desc | limit 20'
```

**Sample Queries:**

**1. All Errors:**
```
fields @timestamp, level, message, exception
| filter level = "ERROR"
| sort @timestamp desc
| limit 50
```

**2. Slow Requests (> 1 second):**
```
fields @timestamp, message, duration
| filter message like /Completed/
| filter duration > 1000
| sort duration desc
```

**3. Request Rate:**
```
fields @timestamp
| filter message like /Received request/
| stats count() by bin(5m)
```

**4. Error Rate by Type:**
```
fields @timestamp, exception
| filter level = "ERROR"
| stats count() by exception
| sort count desc
```

---

## 📁 **LOG FILE CONFIGURATION**

### **Write Logs to File (application.yaml):**

```yaml
logging:
  file:
    name: logs/spring-boot-app.log
    max-size: 10MB        # Rotate after 10MB
    max-history: 30       # Keep 30 days of logs
    total-size-cap: 1GB   # Max total size
  pattern:
    file: "%d{yyyy-MM-dd HH:mm:ss} - %logger{36} - %msg%n"
  level:
    root: INFO
    com.example.demo: DEBUG
```

### **Logback Configuration (logback-spring.xml):**

Your app already has structured logging configured:

- **Console**: Human-readable format (local dev)
- **JSON**: Structured format (production)

```xml
<!-- Current config in logback-spring.xml -->
<appender name="CONSOLE">
  <encoder>
    <pattern>%d{yyyy-MM-dd HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
  </encoder>
</appender>

<appender name="JSON">
  <encoder class="net.logstash.logback.encoder.LogstashEncoder">
    <!-- Structured JSON for CloudWatch/ELK -->
  </encoder>
</appender>
```

---

## 🔍 **SEARCHING LOGS**

### **grep Commands:**

```bash
# Find errors
grep -i error logs/app.log

# Find specific endpoint
grep "/api/hello" logs/app.log

# Count errors
grep -c ERROR logs/app.log

# Errors with context (5 lines before/after)
grep -C 5 ERROR logs/app.log

# Multiple patterns
grep -E "ERROR|WARN|Exception" logs/app.log

# Case insensitive
grep -i "failed" logs/app.log

# Show line numbers
grep -n ERROR logs/app.log
```

### **awk Commands:**

```bash
# Extract timestamps and errors
awk '/ERROR/ {print $1, $2, $NF}' logs/app.log

# Count log levels
awk '{print $3}' logs/app.log | sort | uniq -c

# Logs between times
awk '/15:45:00/,/15:50:00/' logs/app.log
```

### **jq for JSON Logs:**

```bash
# Pretty print JSON logs
cat logs/app-json.log | jq '.'

# Filter errors
cat logs/app-json.log | jq 'select(.level=="ERROR")'

# Extract specific fields
cat logs/app-json.log | jq '{time: .timestamp, message: .message, level: .level}'

# Count by level
cat logs/app-json.log | jq -r '.level' | sort | uniq -c
```

---

## 📊 **LOG AGGREGATION TOOLS**

### **1. Prometheus + Grafana (Already configured!)**

Your app exposes logs via:
- Logback events metric: `logback_events_total`
- Error count by level

View in Grafana after setup.

### **2. ELK Stack (Elasticsearch, Logstash, Kibana)**

```yaml
# docker-compose.yml
version: '3'
services:
  elasticsearch:
    image: elasticsearch:8.11.0
    environment:
      - discovery.type=single-node
    ports:
      - "9200:9200"
  
  logstash:
    image: logstash:8.11.0
    volumes:
      - ./logstash.conf:/usr/share/logstash/pipeline/logstash.conf
    depends_on:
      - elasticsearch
  
  kibana:
    image: kibana:8.11.0
    ports:
      - "5601:5601"
    depends_on:
      - elasticsearch
```

Configure your app to send JSON logs to Logstash.

### **3. Grafana Loki**

Lightweight alternative to ELK:

```yaml
# docker-compose.yml
version: '3'
services:
  loki:
    image: grafana/loki:latest
    ports:
      - "3100:3100"
  
  promtail:
    image: grafana/promtail:latest
    volumes:
      - /var/log:/var/log
      - ./promtail-config.yml:/etc/promtail/config.yml
```

---

## 🎯 **QUICK COMMANDS CHEAT SHEET**

```bash
# Local Development
./view-logs.sh                    # Interactive log viewer
tail -f terminals/9.txt           # Follow terminal logs

# Docker
docker logs -f spring-boot-app    # Follow container logs
docker logs --tail 50 spring-boot-app  # Last 50 lines

# Kubernetes
kubectl logs -f POD_NAME          # Follow pod logs
stern spring-boot-demo            # All pods with stern

# AWS CloudWatch
aws logs tail /ecs/spring-boot-demo --follow  # Follow ECS logs

# Search
grep ERROR logs/app.log           # Find errors
grep -C 5 "/api/hello" logs/app.log  # Context around endpoint

# Count
grep -c ERROR logs/app.log        # Count errors
wc -l logs/app.log                # Total lines
```

---

## 🚀 **BEST PRACTICES**

### **1. Structured Logging**

✅ **Good:**
```java
log.info("User {} logged in from IP {}", userId, ipAddress);
```

❌ **Bad:**
```java
log.info("User " + userId + " logged in from IP " + ipAddress);
```

### **2. Log Levels**

- **TRACE**: Very detailed debugging
- **DEBUG**: Detailed information for debugging
- **INFO**: Important business events
- **WARN**: Potential issues
- **ERROR**: Actual errors that need attention

### **3. Don't Log Sensitive Data**

❌ Never log:
- Passwords
- API keys
- Credit card numbers
- Personal data (PII)

### **4. Add Context**

```java
log.info("Processing order: orderId={}, userId={}, amount={}", 
    orderId, userId, amount);
```

### **5. Use MDC for Request Tracing**

```java
MDC.put("requestId", UUID.randomUUID().toString());
log.info("Processing request");
MDC.clear();
```

---

## 📈 **LOG MONITORING ALERTS**

Set up alerts for:

1. **Error Spike**: > 10 errors in 5 minutes
2. **No Logs**: No logs for > 5 minutes (app down?)
3. **Memory Errors**: OutOfMemoryError
4. **Slow Requests**: Response time > 5 seconds

---

## 🎓 **SUMMARY**

| Environment | Where Logs Are | How to View |
|-------------|----------------|-------------|
| **Local Dev** | Terminal/Console | `./view-logs.sh` or `tail -f terminals/9.txt` |
| **Docker** | Container stdout | `docker logs -f CONTAINER` |
| **Kubernetes** | Pod stdout | `kubectl logs -f POD` |
| **AWS ECS** | CloudWatch Logs | AWS Console or `aws logs tail` |
| **File** | logs/app.log | `tail -f logs/app.log` |

**Your logs are working and ready to use!** 📝

