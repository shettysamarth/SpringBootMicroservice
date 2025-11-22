# Spring Boot Microservice Demo

A minimal Spring Boot REST API microservice built with Java 21 and Spring Boot 3.3+.

## Prerequisites

- Java 21
- No additional installation required (uses Gradle wrapper)

## Tech Stack

- **Java**: 21
- **Spring Boot**: 3.3.5
- **Build Tool**: Gradle (Kotlin DSL)
- **Dependencies**: 
  - spring-boot-starter-web
  - spring-boot-starter-actuator
  - micrometer-registry-prometheus

## Project Structure

```
.
├── build.gradle.kts                    # Gradle build configuration
├── settings.gradle.kts                 # Gradle settings
├── src/
│   └── main/
│       ├── java/com/example/demo/
│       │   ├── DemoApplication.java    # Main Spring Boot application
│       │   └── HelloController.java    # REST controller
│       └── resources/
│           └── application.yaml        # Application configuration
└── README.md
```

## API Endpoints

### Application Endpoints

#### GET /api/hello

Returns a simple greeting message.

**Request:**
```bash
curl http://localhost:8080/api/hello
```

**Response:**
```json
{
  "message": "Hello World"
}
```

### Actuator & Monitoring Endpoints

Spring Boot Actuator provides production-ready features including health checks and metrics.

#### GET /actuator

Lists all available actuator endpoints.

```bash
curl http://localhost:8080/actuator
```

#### GET /actuator/health

Shows application health status.

```bash
curl http://localhost:8080/actuator/health
```

**Response:**
```json
{
  "status": "UP",
  "components": {
    "diskSpace": {
      "status": "UP",
      "details": {
        "total": 994662584320,
        "free": 343226286080,
        "threshold": 10485760
      }
    },
    "ping": {
      "status": "UP"
    }
  }
}
```

#### GET /actuator/metrics

Lists all available metrics.

```bash
curl http://localhost:8080/actuator/metrics
```

**Available metrics include:**
- JVM memory, threads, GC
- CPU usage
- HTTP requests
- Disk space
- System load

#### GET /actuator/metrics/{metric-name}

Get specific metric details.

```bash
# JVM Memory Usage
curl http://localhost:8080/actuator/metrics/jvm.memory.used

# System CPU Usage
curl http://localhost:8080/actuator/metrics/system.cpu.usage

# Process Uptime
curl http://localhost:8080/actuator/metrics/process.uptime

# HTTP Server Requests
curl http://localhost:8080/actuator/metrics/http.server.requests
```

#### GET /actuator/prometheus

**Prometheus format metrics** for time-series monitoring (188+ metrics).

```bash
curl http://localhost:8080/actuator/prometheus
```

This endpoint exposes metrics in Prometheus format, ready to be scraped by Prometheus server.

## Running the Application

### Option 1: Using Gradle Wrapper (Recommended)

```bash
./gradlew bootRun
```

### Option 2: Build and Run JAR

```bash
# Build the application
./gradlew build

# Run the JAR
java -jar build/libs/demo-0.0.1-SNAPSHOT.jar
```

## Testing the API

Once the application is running, you can test it using:

**Using curl:**
```bash
curl http://localhost:8080/api/hello
```

**Using browser:**
```
http://localhost:8080/api/hello
```

**Using HTTPie:**
```bash
http :8080/api/hello
```

## Configuration

The application runs on port `8080` by default. You can change this in `src/main/resources/application.yaml`:

```yaml
server:
  port: 8080
```

## Building the Project

To build the project without running it:

```bash
./gradlew build
```

The build artifacts will be stored in the `build/` directory.

## Running Tests

```bash
./gradlew test
```

## Cleaning Build Artifacts

```bash
./gradlew clean
```

## Monitoring with Prometheus & Grafana

### Running Prometheus Locally

A `prometheus.yml` configuration file is included in the project.

**Using Docker:**

```bash
docker run -d \
  -p 9090:9090 \
  -v $(pwd)/prometheus.yml:/etc/prometheus/prometheus.yml \
  prom/prometheus
```

Then access Prometheus at: http://localhost:9090

### Running Grafana

**Using Docker:**

```bash
docker run -d \
  -p 3000:3000 \
  grafana/grafana
```

Access Grafana at: http://localhost:3000 (default login: admin/admin)

**Add Prometheus as a data source:**
1. Go to Configuration → Data Sources
2. Add Prometheus
3. URL: `http://host.docker.internal:9090` (Mac/Windows) or `http://localhost:9090` (Linux)
4. Save & Test

**Import Spring Boot Dashboard:**
- Use Grafana Dashboard ID: **4701** (JVM Micrometer)
- Or Dashboard ID: **11378** (Spring Boot Statistics)

### Key Metrics to Monitor

- **JVM Memory**: `jvm_memory_used_bytes`
- **CPU Usage**: `system_cpu_usage`
- **HTTP Requests**: `http_server_requests_seconds_count`
- **Threads**: `jvm_threads_live`
- **GC Metrics**: `jvm_gc_pause_seconds_count`

## Next Steps (Future Phases)

Current features:
- ✅ REST API endpoint
- ✅ Spring Boot Actuator (health, metrics)
- ✅ Prometheus metrics integration
- ✅ Time-series monitoring ready
- ❌ No database
- ❌ No security
- ❌ No DDD structure

Future phases may include:
- Database integration (PostgreSQL, MongoDB, etc.)
- Spring Security with JWT
- Domain-Driven Design structure
- Swagger/OpenAPI documentation
- Docker containerization
- Additional CRUD endpoints
- Distributed tracing (Zipkin/Jaeger)

## License

This is a demo project for learning purposes.

