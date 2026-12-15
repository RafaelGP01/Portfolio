#!/bin/bash

set -euo pipefail

apply_terraform_configuration(){
    if terraform -chdir=terraform apply; then 
        echo "terraform apply done"
    else   
        echo "terraform apply failed"
    fi
}
apply_terraform_configuration

plan_terraform_configuration(){
    if terraform -chdir=terraform plan; then 
        echo "terraform plan done"
    else   
        echo "terraform plan failed"
    fi

}



plan_terraform_configuration