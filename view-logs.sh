#!/bin/bash
# Script to view logs in different formats

echo "🔍 Spring Boot Log Viewer"
echo "=========================="
echo ""

# Find the running terminal
TERMINAL_FILE="/Users/sshetty/.cursor/projects/Users-sshetty-learn-SpringBootMicroservice/terminals/9.txt"

if [ ! -f "$TERMINAL_FILE" ]; then
    echo "❌ App not running in terminal 9. Checking all terminals..."
    TERMINAL_FILE=$(find /Users/sshetty/.cursor/projects/Users-sshetty-learn-SpringBootMicroservice/terminals -name "*.txt" -exec grep -l "Started DemoApplication" {} \; | tail -1)
fi

if [ -z "$TERMINAL_FILE" ]; then
    echo "❌ No running Spring Boot application found"
    echo ""
    echo "Start the app with: ./gradlew bootRun"
    exit 1
fi

echo "📂 Log file: $TERMINAL_FILE"
echo ""

# Menu
echo "Choose view mode:"
echo "  1) All logs (full)"
echo "  2) Last 50 lines"
echo "  3) Follow logs (live tail)"
echo "  4) Only ERROR logs"
echo "  5) Only INFO logs"
echo "  6) Search logs"
echo "  7) Application startup logs"
echo "  8) HTTP request logs"
echo ""

read -p "Enter choice [1-8]: " choice

case $choice in
    1)
        echo ""
        echo "=== ALL LOGS ==="
        cat "$TERMINAL_FILE"
        ;;
    2)
        echo ""
        echo "=== LAST 50 LINES ==="
        tail -50 "$TERMINAL_FILE"
        ;;
    3)
        echo ""
        echo "=== FOLLOWING LOGS (Ctrl+C to exit) ==="
        tail -f "$TERMINAL_FILE"
        ;;
    4)
        echo ""
        echo "=== ERROR LOGS ==="
        grep -i "error\|exception" "$TERMINAL_FILE" | tail -20
        ;;
    5)
        echo ""
        echo "=== INFO LOGS ==="
        grep "INFO" "$TERMINAL_FILE" | tail -30
        ;;
    6)
        read -p "Enter search term: " term
        echo ""
        echo "=== SEARCH RESULTS FOR: $term ==="
        grep -i "$term" "$TERMINAL_FILE"
        ;;
    7)
        echo ""
        echo "=== STARTUP LOGS ==="
        grep -A5 "Starting DemoApplication\|Started DemoApplication\|Tomcat" "$TERMINAL_FILE"
        ;;
    8)
        echo ""
        echo "=== HTTP REQUEST LOGS ==="
        grep -i "http\|request\|servlet" "$TERMINAL_FILE" | tail -20
        ;;
    *)
        echo "Invalid choice"
        ;;
esac

echo ""

