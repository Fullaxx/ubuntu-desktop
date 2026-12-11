#!/bin/bash

if [ -z "$1" ]; then
  >&2 echo "$0: <VERSION>"
  exit 1
fi

# Input Validation
unset NODEJS_MAJOR_VERSION
case "$1" in
  22) NODEJS_MAJOR_VERSION="$1";;
  21) NODEJS_MAJOR_VERSION="$1";;
  20) NODEJS_MAJOR_VERSION="$1";;
  19) NODEJS_MAJOR_VERSION="$1";;
  18) NODEJS_MAJOR_VERSION="$1";;
  17) NODEJS_MAJOR_VERSION="$1";;
  16) NODEJS_MAJOR_VERSION="$1";;
  15) NODEJS_MAJOR_VERSION="$1";;
  14) NODEJS_MAJOR_VERSION="$1";;
  13) NODEJS_MAJOR_VERSION="$1";;
  12) NODEJS_MAJOR_VERSION="$1";;
  11) NODEJS_MAJOR_VERSION="$1";;
  10) NODEJS_MAJOR_VERSION="$1";;
   9) NODEJS_MAJOR_VERSION="$1";;
   8) NODEJS_MAJOR_VERSION="$1";;
   7) NODEJS_MAJOR_VERSION="$1";;
   6) NODEJS_MAJOR_VERSION="$1";;
   5) NODEJS_MAJOR_VERSION="$1";;
   4) NODEJS_MAJOR_VERSION="$1";;
   *) >&2 echo "$1: not valid"; exit 2;;
esac

curl -fsSL https://deb.nodesource.com/setup_${NODEJS_MAJOR_VERSION}.x | bash -
