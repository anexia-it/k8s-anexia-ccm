[![CI Build & Test](https://github.com/anexia-it/k8s-anexia-ccm/actions/workflows/push.yml/badge.svg?branch=main&event=push)](https://github.com/anexia-it/k8s-anexia-ccm/actions/workflows/push.yml)
[![Code coverage](https://api.codeclimate.com/v1/badges/ca30474da3d30d5abca3/test_coverage)](https://codeclimate.com/github/anexia-it/k8s-anexia-ccm/test_coverage)

# Kubernetes cloud-controller-manager for Anexia Cloud

## Development quickstart

*Prerequisites*:
- optional: [pre-commit hooks](https://pre-commit.com/)
  - `pre-commit install` and also install [hadolint](https://github.com/hadolint/hadolint)
- current stable go toolchain (>= 1.27.5)
- make

For compiling and testing, use the `make` targets
`k8s-anexia-ccm` (default target) and `test`. Targets for running and interactive debugging are
`run` and `debug`, but you need some more setup first:

* create API key for Anexia Engine
* create cluster in Anexia Kubernetes Service
* copy `envrc-sample` to `.envrc`, fill your values and run `direnv allow`
  - alternatively, you can export `ANEXIA_TOKEN` with your token and `KKP_HUMAN_READABLE_NAME` with your cluster's name

Interactive debugging requires [`delve`](https://github.com/go-delve/delve) to be installed in path.

Running (and debugging) is handled by `hack/anxkube-dev-run`, which first retrieves configs, command line arguments
and co from the seed cluster, pauses the Cluster object and scales in-cluster CCM down to 0 - make sure you revert
that when not using your cluster only for development.

Because of that magic, you need `kubectl` for running and debug and it has to be configured for the correct seed
cluster as current context. The script also has more dependencies, but it will tell you.

## Logging

The application supports the standard Kubernetes logging flags `--logging-format` and `--v`. They can also be
configured through environment variables:

* `LOG_FORMAT`: `text` (Kubernetes legacy default), `console` (human-readable structured output), or `json`
* `LOG_LEVEL`: numeric klog verbosity, where `0` is the default and higher values enable more detailed logs

Explicit command-line flags take precedence over their environment-variable equivalents.
