# Makefile
# Convenience targets for common Ansible operations

.PHONY: ping deploy-prod deploy-staging lint check-prod

ping: # Check connection to all hosts
	ansible all -m ping -i inventories/prod/hosts.yaml

check-prod: # Check playbook execution on prod
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --check --diff

deploy-prod: # Deploy playbook on prod
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml

lint: # Lint playbooks and roles
	ansible-lint playbooks/ roles/

# Run playbook separately
deploy-squid: # Deploy Squid
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --limit squid --tags squid

prepare-vm: # Set up prerequisites for VM
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --tags prepare-vm

deploy-ntpsec: # Deploy NTPsec Server
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --limit ntp-servers --tags ntpsec

deploy-apt-repo: # Deploy APT repository
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --limit apt-repo --tags apt-repo

deploy-gitlab: # Deploy GitLab
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --limit gitlab --tags gitlab

deploy-ffrouting: # Deploy FF routing
	ansible-playbook site.yaml -i inventories/prod/hosts.yaml --limit ffrouting --tags ffrouting

# Kubernetes
# Narrow the target hosts with LIMIT, e.g. make k8s-containerd LIMIT=k8s-worker-01
LIMIT ?= k8s
K8S_PLAY = ansible-playbook site.yaml -i inventories/prod/hosts.yaml

.PHONY: prepare-k8s-node init-k8s-cluster add-k8s-worker k8s-addons \
	k8s-os k8s-containerd k8s-containerd-proxy k8s-packages k8s-cilium

prepare-k8s-node: # Prepare all k8s nodes (control plane + worker)
	$(K8S_PLAY) --limit '$(LIMIT)' --tags k8s-prepare-node

k8s-os k8s-containerd k8s-containerd-proxy k8s-packages: # Run one part of node preparation
	$(K8S_PLAY) --limit '$(LIMIT)' --tags $@

init-k8s-cluster: # Initialize k8s cluster
	$(K8S_PLAY) --limit k8s_control_plane --tags k8s-init-cluster

add-k8s-worker: # Join workers (run prepare-k8s-node first)
	$(K8S_PLAY) --limit '$(if $(filter k8s,$(LIMIT)),k8s_worker,$(LIMIT))' --tags k8s-add-worker

k8s-addons: # Install all cluster add-ons
	$(K8S_PLAY) --tags k8s-basic-service

k8s-cilium: # Install or update Cilium only
	$(K8S_PLAY) --tags k8s-cilium
