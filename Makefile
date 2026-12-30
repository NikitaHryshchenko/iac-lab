.RECIPEPREFIX = >
SHELL := /bin/bash
export ANSIBLE_CONFIG := $(CURDIR)/ansible/ansible.cfg
ENVS := dev staging prod

.PHONY: all state-db infra vms config destroy rebuild

all: infra vms config

state-db:
> source scripts/env.sh && bash scripts/state-db.sh

infra: state-db
> source scripts/env.sh && for e in $(ENVS); do terraform.exe -chdir=terraform/envs/$$e init -input=false && terraform.exe -chdir=terraform/envs/$$e apply -auto-approve -input=false || exit 1; done

vms:
> bash scripts/vms.sh

config:
> ansible-playbook ansible/site.yml

destroy: state-db
> source scripts/env.sh && for e in $(ENVS); do terraform.exe -chdir=terraform/envs/$$e init -input=false && terraform.exe -chdir=terraform/envs/$$e destroy -auto-approve -input=false || exit 1; done
> multipass.exe delete --purge web1 web2 || true
> docker rm -f tf-state-db
> docker volume rm tf-state-data

rebuild:
> $(MAKE) destroy
> $(MAKE) all
