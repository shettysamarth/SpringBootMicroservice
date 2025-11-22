#!/bin/bash
# Simple Monitoring Dashboard for Spring Boot App
# Usage: ./monitor.sh

BASE_URL="http://localhost:8080"
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

clear

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║       Spring Boot Observability Dashboard             ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

# 1. Health Check
echo -e "${YELLOW}📊 1. HEALTH STATUS${NC}"
HEALTH=$(curl -s $BASE_URL/actuator/health | python3 -c "import sys, json; data=json.load(sys.stdin); print(data['status'])" 2>/dev/null || echo "DOWN")
if [ "$HEALTH" == "UP" ]; then
    echo -e "   Status: ${GREEN}✓ $HEALTH${NC}"
else
    echo -e "   Status: ${RED}✗ $HEALTH${NC}"
fi

# Liveness
LIVENESS=$(curl -s $BASE_URL/actuator/health/liveness | python3 -c "import sys, json; print(json.load(sys.stdin)['status'])" 2>/dev/null || echo "UNKNOWN")
echo -e "   Liveness: ${GREEN}$LIVENESS${NC}"

# Readiness
READINESS=$(curl -s $BASE_URL/actuator/health/readiness | python3 -c "import sys, json; print(json.load(sys.stdin)['status'])" 2>/dev/null || echo "UNKNOWN")
echo -e "   Readiness: ${GREEN}$READINESS${NC}"

echo ""

# 2. Request Metrics
echo -e "${YELLOW}📈 2. REQUEST METRICS${NC}"
REQUEST_DATA=$(curl -s $BASE_URL/actuator/metrics/http.server.requests)
TOTAL_REQUESTS=$(echo $REQUEST_DATA | python3 -c "import sys, json; data=json.load(sys.stdin); print(int([m for m in data['measurements'] if m['statistic']=='COUNT'][0]['value']))" 2>/dev/null || echo "0")
TOTAL_TIME=$(echo $REQUEST_DATA | python3 -c "import sys, json; data=json.load(sys.stdin); print(round([m for m in data['measurements'] if m['statistic']=='TOTAL_TIME'][0]['value'], 3))" 2>/dev/null || echo "0")
MAX_TIME=$(echo $REQUEST_DATA | python3 -c "import sys, json; data=json.load(sys.stdin); print(round([m for m in data['measurements'] if m['statistic']=='MAX'][0]['value'] * 1000, 2))" 2>/dev/null || echo "0")

echo -e "   Total Requests: ${GREEN}$TOTAL_REQUESTS${NC}"
echo -e "   Total Time: ${BLUE}${TOTAL_TIME}s${NC}"
echo -e "   Max Response Time: ${BLUE}${MAX_TIME}ms${NC}"

if [ "$TOTAL_REQUESTS" -gt 0 ]; then
    AVG_TIME=$(echo "scale=2; $TOTAL_TIME * 1000 / $TOTAL_REQUESTS" | bc)
    echo -e "   Avg Response Time: ${BLUE}${AVG_TIME}ms${NC}"
fi

echo ""

# 3. Error Metrics
echo -e "${YELLOW}❌ 3. ERROR METRICS${NC}"
ERROR_METRICS=$(curl -s $BASE_URL/actuator/prometheus | grep 'http_server_requests_seconds_count.*status="5' | wc -l)
if [ "$ERROR_METRICS" -gt 0 ]; then
    echo -e "   5xx Errors: ${RED}Found errors${NC}"
    curl -s $BASE_URL/actuator/prometheus | grep 'http_server_requests_seconds_count.*status="5' | sed 's/^/   /'
else
    echo -e "   5xx Errors: ${GREEN}✓ None${NC}"
fi

echo ""

# 4. JVM Metrics
echo -e "${YELLOW}💾 4. JVM METRICS${NC}"
JVM_MEMORY=$(curl -s $BASE_URL/actuator/metrics/jvm.memory.used | python3 -c "import sys, json; print(int(json.load(sys.stdin)['measurements'][0]['value'] / 1024 / 1024))" 2>/dev/null || echo "0")
echo -e "   Memory Used: ${BLUE}${JVM_MEMORY}MB${NC}"

JVM_THREADS=$(curl -s $BASE_URL/actuator/metrics/jvm.threads.live | python3 -c "import sys, json; print(int(json.load(sys.stdin)['measurements'][0]['value']))" 2>/dev/null || echo "0")
echo -e "   Live Threads: ${BLUE}${JVM_THREADS}${NC}"

UPTIME=$(curl -s $BASE_URL/actuator/metrics/process.uptime | python3 -c "import sys, json; print(int(json.load(sys.stdin)['measurements'][0]['value']))" 2>/dev/null || echo "0")
echo -e "   Uptime: ${BLUE}${UPTIME}s${NC}"

echo ""

# 5. System Metrics
echo -e "${YELLOW}🖥️  5. SYSTEM METRICS${NC}"
CPU=$(curl -s $BASE_URL/actuator/metrics/system.cpu.usage | python3 -c "import sys, json; print(round(json.load(sys.stdin)['measurements'][0]['value'] * 100, 2))" 2>/dev/null || echo "0")
echo -e "   CPU Usage: ${BLUE}${CPU}%${NC}"

DISK_FREE=$(curl -s $BASE_URL/actuator/health | python3 -c "import sys, json; data=json.load(sys.stdin); print(int(data['components']['diskSpace']['details']['free'] / 1024 / 1024 / 1024))" 2>/dev/null || echo "0")
echo -e "   Disk Free: ${BLUE}${DISK_FREE}GB${NC}"

echo ""

# 6. Custom Stats (if available)
echo -e "${YELLOW}📊 6. CUSTOM STATS${NC}"
STATS=$(curl -s $BASE_URL/api/stats 2>/dev/null)
if [ $? -eq 0 ]; then
    echo "$STATS" | python3 -m json.tool 2>/dev/null | sed 's/^/   /'
else
    echo -e "   ${RED}Custom stats endpoint not available${NC}"
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Dashboard updated at $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo ""
echo "Endpoints:"
echo "  • Health: $BASE_URL/actuator/health"
echo "  • Metrics: $BASE_URL/actuator/metrics"
echo "  • Prometheus: $BASE_URL/actuator/prometheus"
echo "  • API Stats: $BASE_URL/api/stats"
echo ""

