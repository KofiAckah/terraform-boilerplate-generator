#!/bin/bash

# Logging utility functions following best practices
# Source: https://grahamwatts.co.uk/bash-logging/

# Color codes for terminal output
readonly RED='\033[0;31m'
readonly YELLOW='\033[1;33m'
readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m' # No Color

# Log levels
readonly LOG_LEVEL_DEBUG=0
readonly LOG_LEVEL_INFO=1
readonly LOG_LEVEL_WARN=2
readonly LOG_LEVEL_ERROR=3
readonly LOG_LEVEL_FATAL=4

# Set log level from environment variable or default to INFO
LOG_LEVEL=${LOG_LEVEL:-$LOG_LEVEL_INFO}

# Get the absolute path of the directory where util.sh is located
UTIL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Get the Project Root (one level up from 'scripts/')
PROJECT_ROOT="$(dirname "$UTIL_DIR")"

# LOG_FOLDER=${LOG_FOLDER:-"logs"}
# LOG_FILE=${LOG_FILE:-"$LOG_FOLDER/setup.log"}
LOG_FOLDER="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_FOLDER/setup.log"

# Initialize log file with header
init_logging(){
  # check if folder exists, if not create it
  if [ ! -d "$LOG_FOLDER" ]; then
    mkdir -p "$LOG_FOLDER"
  fi
  
  # check if file exists, if not create it
  if [ ! -f "$LOG_FILE" ]; then
    touch "$LOG_FILE"
  fi

  # Write session header
  {
    echo ""
    echo "=========================================="
    echo "Log Session Started: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Script: ${BASH_SOURCE[1]}"
    echo "=========================================="
    echo ""
  } >> "$LOG_FILE"
}

# Core logging function
_log() {
  local level=$1
  local level_name=$2
  local color=$3
  local message=$4
  local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
  local caller="${BASH_SOURCE[2]##*/}:${BASH_LINENO[1]}"
    
  # Check if we should log this level
  if [ "$level" -lt "$LOG_LEVEL" ]; then
      return 0
  fi
  
  # Format log message
  local log_message="[$timestamp] [$level_name] [$caller] $message"
  local terminal_message="${color}[$timestamp] [$level_name]${NC} $message"
  
  # Write to log file (no color codes)
  echo "$log_message" >> "$LOG_FILE"
  
  # Output to terminal with colors
  echo -e "$terminal_message"
}

# Log level functions
log_debug() {
  _log $LOG_LEVEL_DEBUG "DEBUG" "$CYAN" "$1"
}

log_info() {
  _log $LOG_LEVEL_INFO "INFO" "$GREEN" "$1"
}

log_warn() {
  _log $LOG_LEVEL_WARN "WARN" "$YELLOW" "$1"
}

log_error() {
  _log $LOG_LEVEL_ERROR "ERROR" "$RED" "$1"
}

log_fatal() {
  _log $LOG_LEVEL_FATAL "FATAL" "$RED" "$1"
  exit 1
}

# Function to check if terraform is installed
check_terraform() {
  if ! command -v terraform &> /dev/null; then
    log_fatal "Terraform is not installed. Please install Terraform to proceed."
  else
    log_info "Terraform is installed."
  fi
}

# Function to start a section
log_section() {
  local section_name=$1
  echo "" | tee -a "$LOG_FILE"
  log_info ">>> Starting: $section_name"
}

# Function to end a section
log_section_end() {
  local section_name=$1
  local status=$2
  
  if [ "$status" = "success" ]; then
    log_info "<<< Completed: $section_name [SUCCESS]"
  else
    log_error "<<< Completed: $section_name [FAILED]"
  fi
  echo "" | tee -a "$LOG_FILE"
}

# Export functions so they can be used in other scripts
export -f log_debug log_info log_warn log_error log_fatal log_section log_section_end check_terraform init_logging

# Initialize logging when sourced
init_logging