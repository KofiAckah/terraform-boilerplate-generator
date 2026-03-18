#!/bin/bash

# Source the utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/util.sh"

# function to generate Terraform files
generate_terraform(){  
  local files=("main.tf" "variables.tf" "outputs.tf")

  log_section "Terraform File Setup"

  for file in "${files[@]}"; do
    if [ ! -f "$file" ]; then
      touch "$file"
      log_info "Created $file"
    else
      log_info "$file already exists"
    fi
  done

  log_info "Terraform files created at $(pwd)"

  log_section_end "Terraform File Setup" "success"
}

clear_logs(){
  log_warn "User initiated log clearing. This action cannot be undone."
  read -p "Are you sure you want to clear the logs? (y/N): " confirmation

  # check if user answer
  if [[ "$confirmation" == "y" || "$confirmation" == "Y" ]]; then
    if [ -f "$LOG_FILE" ]; then
      > "$LOG_FILE"
      log_info "Cleared log file: $LOG_FILE"
    else
      log_warn "Log file does not exist: $LOG_FILE"
    fi
  else 
    log_warn "Log clearing aborted by user."
  fi
}

# Main function
main() {
  # check_terraform
  # generate_terraform


  echo "1. Create Terraform Files"
  echo "2. Clear Logs"
  read -p "Select an option (1 or 2): " choice

  if [ "$choice" == "1" ]; then
    check_terraform
    generate_terraform
  elif [ "$choice" == "2" ]; then
    clear_logs
  else
    log_error "Invalid selection. Exiting."
  fi
}

# Run main function
main