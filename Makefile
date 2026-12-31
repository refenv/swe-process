# Each CI job is one cijoe task in cijoe/tasks. 'make run-JOB' runs the task. The
# GitHub workflows call 'make run-JOB', and 'make ci-JOB' calls it on your machine, in
# the same container and on the same source archive.
.DEFAULT_GOAL := help
SHELL := /bin/bash

# The commit to test, and the jobs that 'make ci' runs
REF ?= HEAD
JOBS ?= style smoketest builds $(GUEST)
GUEST := docs verify verify-nvme verify-gpu verify-rdma

# The emulated hardware of each gate, a rig from systems-devenv. verify has none.
RIG_docs := storage-node-emulated
RIG_verify-nvme := storage-node-emulated
RIG_verify-gpu := compute-node-emulated
RIG_verify-rdma := rdma-node-emulated

DOCKER ?= docker
# Podman without root drops the group kvm in the container unless told to keep it
KEEP_GROUPS := $(if $(findstring podman,$(shell $(DOCKER) --version 2>/dev/null)),--group-add keep-groups)
CONTAINER := $(shell sed -n 's/^ *image: *//p' .github/workflows/verify.yml)
SHA := $(shell git rev-parse --verify --quiet '$(REF)^{commit}' 2>/dev/null)
OUT := $(CURDIR)/ci-runs/$(SHA)
IMAGES := $(CURDIR)/ci-runs/images
# Where src-archive, package-python and package-rust put their files
DIST ?= dist
ARCHIVE = $(DIST)/swe-process-src-$(shell git show '$(REF):VERSION').tar.gz

.PHONY: help
help: ## show this text
	@echo "usage: make TARGET [REF=commit] [JOBS='style builds']"
	@echo
	@sed -nE 's/^([a-z][a-zA-Z-]*):.*## (.*)/  \1|\2/p' $(MAKEFILE_LIST) | column -t -s '|'

.PHONY: src-archive
src-archive: ## create the source archive of REF in DIST, which all jobs use
	mkdir -p "$(DIST)"
	git archive --prefix="$(basename $(basename $(notdir $(ARCHIVE))))/" -o "$(ARCHIVE)" "$(REF)"

.PHONY: package-python package-rust
package-python: ## build the Python package from the source archive in DIST
package-rust: ## build the Rust package from the source archive in DIST
package-python package-rust:
	./$@.sh "$(DIST)"/swe-process-src-*.tar.gz "$(DIST)"

.PHONY: format
format: ## correct the formatting of your files
	pipx run ruff==0.15.20 format .
	pipx run ruff==0.15.20 check --fix .
	cargo fmt --manifest-path rust/Cargo.toml
	pipx run clang-format==23.1.3 -i c/*/*.[ch]

.PHONY: bindings
bindings: ## generate the Python and Rust bindings from the C header
	./bindings.sh

.PHONY: docs docs-serve
docs: ## build the documentation in docs/builddir/html (needs Doxygen)
	pipx run --spec ./docs/tooling swe-process-docs build

docs-serve: ## the same, and show it on http://127.0.0.1:8000 while you write
	pipx run --spec ./docs/tooling swe-process-docs serve

# On your machine

.PHONY: ci
ci: $(OUT)/dist ## run the CI jobs JOBS on the commit REF, as GitHub does
	@failed=""; \
	for job in $(JOBS); do \
		echo "== $$job"; \
		$(MAKE) --no-print-directory "ci-$$job" REF="$(SHA)" || failed="$$failed $$job"; \
	done; \
	echo "== $(SHA): $${failed:+failed:}$${failed:-all jobs passed:$(patsubst %, %,$(JOBS))}"; \
	test -z "$$failed"

# The archive and the packages of a commit do not change, so they are built once
$(OUT)/dist:
	@test -n "$(SHA)" || { echo "make: no commit '$(REF)'"; exit 2; }
	rm -rf "$@.new"
	$(MAKE) --no-print-directory src-archive package-python package-rust REF="$(SHA)" DIST="$@.new"
	mv "$@.new" "$@"

# A clean copy of the source archive, with the packages in dist
define UNPACK
rm -rf "$(OUT)/$(1)"
mkdir -p "$(OUT)/$(1)/src/dist"
tar -xzf "$(OUT)"/dist/swe-process-src-*.tar.gz -C "$(OUT)/$(1)/src" --strip-components=1
cp "$(OUT)"/dist/* "$(OUT)/$(1)/src/dist/"
endef

.PHONY: ci-style ci-smoketest
ci-style: ## check formatting, linters and licenses
ci-smoketest: ## run the unit tests
ci-style ci-smoketest: ci-%: $(OUT)/dist
	$(call UNPACK,$*)
	$(MAKE) --no-print-directory -C "$(OUT)/$*/src" run-$*

# The images that builds.yml lists
BUILDS := $(shell sed -n 's/^ *- \(docker.io[^ ]*\)/\1/p' .github/workflows/builds.yml)

.PHONY: ci-builds
ci-builds: $(OUT)/dist ## build and install the packages on Linux distributions
	$(call UNPACK,builds)
	@printf '%s\n' $(BUILDS) | xargs -P 3 -I{} bash -c \
		'$(MAKE) --no-print-directory -C "$(OUT)/builds/src" run-builds IMAGE={} > \
		"$(OUT)/builds/$$(tr /: -- <<< {}).log" 2>&1 && echo "{}: passed" || { echo "{}: failed"; exit 1; }'
	@echo "logs: $(OUT)/builds/"

.PHONY: $(addprefix ci-,$(GUEST))
ci-docs: ## build the documentation, with commands run in a virtual machine
ci-verify: ## run the tests in a virtual machine (needs KVM)
ci-verify-nvme: ## the same with emulated NVMe drives
ci-verify-gpu: ## the same with an emulated GPU
ci-verify-rdma: ## the same with an emulated RDMA NIC
$(addprefix ci-,$(GUEST)): ci-%: $(OUT)/dist
	$(call UNPACK,$*)
	mkdir -p "$(IMAGES)"
	$(DOCKER) run --rm --privileged $(KEEP_GROUPS) -e HOME=/work -w /work/src \
		-v "$(OUT)/$*:/work" -v "$(IMAGES):/work/system_imaging" $(CONTAINER) \
		bash -c 'make run-$*; status=$$?; chown -R --reference=/work/system_imaging /work; exit $$status'
	@echo "report: $(OUT)/$*/src/cijoe-output-$*/report.html"

# In a GitHub job, or in the container that 'make ci-JOB' starts

.PHONY: run-style run-smoketest
run-style run-smoketest: run-%:
	cijoe cijoe/tasks/$*.yaml --monitor --config cijoe/local.toml --output cijoe-output-$*

.PHONY: run-builds
run-builds:
	IMAGE="$(IMAGE)" cijoe cijoe/tasks/builds.yaml --monitor --config cijoe/local.toml \
		--output "cijoe-output-builds-$$(tr /: -- <<< "$(IMAGE)")"

.PHONY: $(addprefix run-,$(GUEST))
$(addprefix run-,$(GUEST)): run-%:
	mkdir -p "$(HOME)/run" "$(HOME)/guests"
	tar -cf "$(HOME)/packages.tar" -C dist .
	pipx install /opt/systems-devenv/cijoe --include-deps --force
	"$(HOME)/.local/bin/cijoe" cijoe/tasks/$*.yaml --monitor --output cijoe-output-$* \
		--config cijoe/guest.toml $(if $(RIG_$*),--config /opt/systems-devenv/rigs/$(RIG_$*).toml)

.PHONY: clean
clean: ## remove everything that these targets created
	rm -rf ci-runs dist cijoe-output-*
