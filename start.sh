#!/bin/sh

mkdir -p data/forgejo data/postgres
chmod g+rwx data/forgejo data/postgres

podman-compose -f docker-compose.yml up #-d