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

# Main function
main() {
  check_terraform
  generate_terraform
}

# Run main function
main