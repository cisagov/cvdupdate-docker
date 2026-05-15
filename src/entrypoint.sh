#!/usr/bin/env ash
# shellcheck shell=dash

set -o nounset
set -o errexit
set -o pipefail

# Print usage information and exit.
usage() {
  echo "Usage:"
  echo "  ${0##*/} <target bucket>"
  echo "  ${0##*/} <database directory> <target bucket>"
  exit 1
}

if [ $# -eq 1 ]; then
  database_directory=/var/clamav/cvds
  target_bucket=$1
elif [ $# -eq 2 ]; then
  database_directory=$1
  target_bucket=$2
else
  usage
fi

# Ensure database directory exists
if [ ! -d "$database_directory" ]; then
    mkdir --parents "$database_directory"
fi

# Update virus definitions
cvd config set --dbdir "$database_directory"
cvd update

# Upload virus definitions to S3 bucket
aws s3 sync "$database_directory" "$target_bucket"
