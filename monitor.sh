#!/bin/bash

# Linux Server Monitoring Project

LOG_FILE="/var/log/linux-monitor.log"

echo "===================================="
echo "       LINUX SERVER MONITOR"
echo "===================================="

# Date and Time
DATE=$(date)

# CPU Usage Calculation
read TOTAL1 IDLE1 <<< "$(awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8, $5+$6; exit}' /proc/stat)"

sleep 1

read TOTAL2 IDLE2 <<< "$(awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8, $5+$6; exit}' /proc/stat)"

CPU=$(awk -v t1="$TOTAL1" -v i1="$IDLE1" -v t2="$TOTAL2" -v i2="$IDLE2" \
'BEGIN {if (t2>t1) printf "%.0f", 100*(1-(i2-i1)/(t2-t1)); else print 0}')

# RAM Usage
RAM=$(free | awk '/^Mem:/ {printf "%.0f", (($2-$7)/$2)*100}')

# Disk Usage
DISK=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# System Uptime
UPTIME=$(uptime -p)

# Display Results
echo "Date       : $DATE"
echo "CPU Usage  : $CPU%"
echo "RAM Usage  : $RAM%"
echo "Disk Usage : $DISK%"
echo "Uptime     : $UPTIME"

# Alert Checking
if [ "$CPU" -gt 80 ]; then
    echo "WARNING: High CPU Usage!"
fi

if [ "$RAM" -gt 80 ]; then
    echo "WARNING: High RAM Usage!"
fi

if [ "$DISK" -gt 80 ]; then
    echo "WARNING: High Disk Usage!"
fi

# Save Output in Log File
{
    echo "Date: $DATE | CPU: $CPU% | RAM: $RAM% | DISK: $DISK% | Uptime: $UPTIME"
} >> "$LOG_FILE"

echo "===================================="
echo "Monitoring completed."
echo "Log saved at: $LOG_FILE"
