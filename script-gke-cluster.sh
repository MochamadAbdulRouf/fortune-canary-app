#!/bin/bash

# 
set -x

function raise_error {
  echo "####################################################"
  echo "####################################################"
  echo "####################################################"
  echo "####################################################"
  echo "Failing deployment due to error in: $1"
  echo "####################################################"
  echo "####################################################"
  echo "####################################################"
  echo "####################################################"
  gcloud beta runtime-config configs variables set \
           failure/workstation-waiter \
           failure --config-name workstation-installer-config
}

### Set Zone
export ZONE=$(gcloud compute project-info describe \
--format="value(commonInstanceMetadata.items[google-compute-default-zone])")

gcloud config set compute/zone $ZONE

### Create Cluster
gcloud container clusters create cluster-fortuneapp --num-nodes 2 --machine-type e2-standard-2 --scopes "https://www.googleapis.com/auth/projecthosting,storage-rw"
# gcloud container clusters create-auto valkyrie-dev --region us-central1 --scopes https://www.googleapis.com/auth/source.read_write,cloud-platform

sleep 15

# Get Credentials for Cluster
gcloud container clusters get-credentials cluster-fortuneapp

cd 
