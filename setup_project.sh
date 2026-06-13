#!/bin/bash

# Get user input
echo "Student Attendance Tracker Setup"
echo ""
read -p "Enter a project name: " input

PROJECT_DIR="attendance_tracker_${input}"

# Trap for Ctrl+C
cleanup() {
    echo "Script interrupted. Archiving and cleaning up..."
    tar -czf "${PROJECT_DIR}_archive.tar.gz" "$PROJECT_DIR" 2>/dev/null
    rm -rf "$PROJECT_DIR"
    echo "Archive created and incomplete directory removed."
    exit 1
}

trap cleanup SIGINT

# Create directories and copy files
echo "Setting up project structure..."
mkdir -p "$PROJECT_DIR/Helpers"
mkdir -p "$PROJECT_DIR/reports"

cp attendance_checker.py "$PROJECT_DIR/attendance_checker.py"
cp assets.csv "$PROJECT_DIR/Helpers/assets.csv"
cp config.json "$PROJECT_DIR/Helpers/config.json"
cp reports.log "$PROJECT_DIR/reports/reports.log"

echo "Project structure created successfully."

# Ask user if they want to update thresholds
echo ""
read -p "Do you want to update the attendance thresholds? (yes/no): " answer

if [ "$answer" == "yes" ]; then
    read -p "Enter new warning threshold (default 75): " warning
    read -p "Enter new failure threshold (default 50): " failure

    sed -i "s/\"warning\": [0-9]*/\"warning\": $warning/" "$PROJECT_DIR/Helpers/config.json"
    sed -i "s/\"failure\": [0-9]*/\"failure\": $failure/" "$PROJECT_DIR/Helpers/config.json"

    echo "Thresholds updated successfully."
else
    echo "Keeping default thresholds."
fi

# Environment validation
echo ""
echo "Running health check..."

# Check if python3 is installed
if python3 --version 2>/dev/null; then
	echo "Python3 is installed"
else 
	echo "Warning: Python3 is not installed on this system."
fi

# Verify directory structure
if  [ -f "$PROJECT_DIR/attendance_checker.py" ] && \
   [ -f "$PROJECT_DIR/Helpers/assets.csv" ] && \
   [ -f "$PROJECT_DIR/Helpers/config.json" ] && \
   [ -f "$PROJECT_DIR/reports/reports.log" ]; then
    echo "Directory structure verified successfully."
else
    echo "Warning: Some files are missing from the project structure."
fi

echo ""
echo "Setup complete. Project is ready at $PROJECT_DIR"
