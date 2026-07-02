#!/bin/bash

# Create Log Directory
LOG_DIR="$HOME/health_logs"
mkdir -p "$LOG_DIR"

# Log File Name
LOG_FILE="$LOG_DIR/health_$(date +%F).log"

# Current Date & Time
DATE_TIME="$(date '+%Y-%m-%d %H:%M:%S')"

echo "==============================================" >> "$LOG_FILE"
echo "Health Report - $DATE_TIME" >> "$LOG_FILE"
echo "==============================================" >> "$LOG_FILE"

# CPU Usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')

echo "CPU Usage: ${CPU_USAGE%.*}%" >> "$LOG_FILE"

if (( $(echo "$CPU_USAGE > 80" | bc -l) )); then
    echo "[ALERT] CPU Usage is High: ${CPU_USAGE%.*}%" >> "$LOG_FILE"
fi

# RAM Usage
RAM_INFO=$(free -m | awk 'NR==2 {printf "%.2f", $3*100/$2}')

echo "RAM Usage: $RAM_INFO%" >> "$LOG_FILE"

if (( $(echo "$RAM_INFO > 80" | bc -l) )); then
    echo "[ALERT] RAM Usage is High: $RAM_INFO%" >> "$LOG_FILE"
fi

# Disk Usage
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')

echo "Disk Usage (/): $DISK_USAGE%" >> "$LOG_FILE"

if [ "$DISK_USAGE" -gt 90 ]; then
    echo "[ALERT] Disk Usage is High: $DISK_USAGE%" >> "$LOG_FILE"
fi

# Load Average
LOAD_AVG=$(uptime | awk -F'load average: ' '{print $2}')

echo "Load Average: $LOAD_AVG" >> "$LOG_FILE"

# Logged-in Users
USERS=$(who | wc -l)

echo "Logged Users: $USERS" >> "$LOG_FILE"

# Running Services
echo "Running Services:" >> "$LOG_FILE"
systemctl list-units --type=service --state=running --no-pager --plain --no-legend >> "$LOG_FILE"

echo "" >> "$LOG_FILE"
echo "Health Report Saved Successfully!" >> "$LOG_FILE"
echo "==============================================" >> "$LOG_FILE"

echo "Health Report Generated Successfully!"
echo "Log File: $LOG_FILE"

