# 🧩 KAI Recipes

**KAI Recipes** is the **official eBPF package catalog** for the [KAI Runtime](https://github.com/sameehj/kai).
It contains **build manifests** that automatically fetch, compile, and publish open-source eBPF programs as installable **packages** — ready to run inside the KAI ecosystem.

Think of it as **Homebrew or PyPI for eBPF** — but purpose-built for AI agents, developers, and observability platforms.

---

## 🚀 What is KAI?

**KAI (Kernel AI)** is a modular runtime that exposes safe, structured access to the Linux kernel using eBPF and the [Model Context Protocol (MCP)](https://modelcontextprotocol.io).
It lets AI agents or human operators perform kernel-level observability, tracing, and security tasks through a predictable, declarative interface.

KAI separates two layers:

| Layer      | Repository                                            | Description                                                                      |
| ---------- | ----------------------------------------------------- | -------------------------------------------------------------------------------- |
| 🧠 Runtime | [`kai`](https://github.com/sameehj/kai)                 | The engine that loads, attaches, and streams eBPF programs.                      |
| 🧱 Recipes | [`kai-recipes`](https://github.com/sameehj/kai-recipes) | The catalog that knows **how** to build eBPF programs from open-source projects. |

---

## 🏗️ How It Works

Each recipe:

1. Clones an **upstream project** (e.g. Tracee, Falco, Hubble, Tetragon)
2. Runs its **build pipeline** inside an isolated container
3. Produces one or more **`.o` eBPF object files**
4. Generates a **SPDX SBOM** for provenance
5. Publishes the results as **OCI artifacts** to GitHub Container Registry (GHCR)
6. Updates the **`index.yaml`** catalog with digest references

These artifacts are then installable directly by users or AI tools via:

```bash
kaictl install tracee-syscalls@0.15.1 \
  --index https://raw.githubusercontent.com/sameehj/kai-recipes/main/recipes/recipes/index.yaml
```

---

## 📂 Repository Layout

```
recipes/
  recipes/         # YAML manifests describing how to build each eBPF tool
  scripts/         # Build scripts for local or CI use
  dist/            # Temporary build outputs (ignored by Git)
THIRD_PARTY_LICENSES/
.github/workflows/ # CI automation for building and publishing
Makefile
README.md
```

---

## 🧰 Building Locally

You can build recipes directly on your system (requires `clang`, `make`, and `yq`):

```bash
make recipe/tracee-syscalls   # build a single recipe
make recipes                  # build everything in recipes/recipes
```

Artifacts are written to:

```
recipes/dist/<name>/<version>/
```

---

## 🧩 Adding a New Recipe

1. Create a manifest in `recipes/recipes/<name>.yaml` using the unified schema.
   Example:

   ```yaml
   apiVersion: kai.recipe/v1
   name: tracee-syscalls
   version: "0.15.1"
   license: Apache-2.0
   upstream:
     repo: https://github.com/aquasecurity/tracee.git
     ref: v0.15.1
   category: [security]
   build:
     commands:
       - make -C bpf
   outputs:
     programs:
       - path: dist/tracee.bpf.o
   ```

2. Test it locally:

   ```bash
   make recipe/tracee-syscalls
   ```

3. Add it to the catalog:

   ```yaml
   # recipes/recipes/index.yaml
   packages:
     - name: tracee-syscalls
       version: "0.15.1"
       license: Apache-2.0
       source:
         repo: https://github.com/aquasecurity/tracee.git
         ref: v0.15.1
       oci:
         ref: ""
         digest: ""
   ```

4. Record upstream license notices in `THIRD_PARTY_LICENSES/`.

5. Submit a pull request — the CI workflow will:

   * Build the recipe in isolation
   * Generate SBOM metadata
   * Publish the artifacts to GHCR
   * Update the `index.yaml` digest references automatically

---

## 🧪 Quick Scaffold

To simplify creating new recipes:

```bash
./scripts/scaffold_recipe.sh my-new-recipe \
  https://github.com/acme/my-bpf.git v0.1.0 Apache-2.0 observability
```

This will generate:

```
recipes/recipes/my-new-recipe.yaml
```

---

## 🔄 Continuous Integration

The GitHub Actions workflow (`.github/workflows/recipes.yml`) automatically:

1. Builds all recipes under `recipes/recipes/`
2. Publishes artifacts to `ghcr.io/<org>/kai-ebpf`
3. Generates SPDX SBOMs for provenance
4. Updates `index.yaml` with OCI references
5. Creates a GitHub Release containing the compiled `.o` objects

---

## 📜 License

* Recipe metadata and build scripts: **MIT License**
* Upstream projects: retain their **original open-source licenses**
* See `THIRD_PARTY_LICENSES/` for license texts and attribution.

> ⚠️ **GPL-licensed projects (e.g. BCC tools)** produce recipes but their compiled artifacts are *not* published.
> Users must build them locally to comply with license terms.

---

## 💬 Example Recipes

| Name                       | Category               | Upstream                                                            | License      |
| -------------------------- | ---------------------- | ------------------------------------------------------------------- | ------------ |
| `tracee-syscalls`          | Security               | [aquasecurity/tracee](https://github.com/aquasecurity/tracee)       | Apache-2.0   |
| `falco-syscalls`           | Security               | [falcosecurity/falco](https://github.com/falcosecurity/falco)       | Apache-2.0   |
| `hubble-netflow`           | Observability          | [cilium/hubble](https://github.com/cilium/hubble)                   | Apache-2.0   |
| `tetragon-process-monitor` | Security/Observability | [cilium/tetragon](https://github.com/cilium/tetragon)               | Apache-2.0   |
| `bcc-runqlat`              | Observability          | [iovisor/bcc](https://github.com/iovisor/bcc)                       | GPL-2.0-only |
| `game-of-life`             | Demo                   | [isovalent/game-of-life](https://github.com/isovalent/game-of-life) | MIT          |

---

## 🌐 Integration with KAI Runtime

Once published, any package in this catalog can be installed using `kaictl`:

```bash
kaictl list-remote
kaictl install tracee-syscalls@0.15.1
kaictl load tracee-syscalls@0.15.1
kaictl stream tracee-syscalls@0.15.1 --limit 50
```

Behind the scenes, `kaictl` downloads the OCI artifact, validates its provenance, and loads it into the kernel using the KAI runtime.

---

## ❤️ Contributing

We welcome contributions!
If you maintain or build an open-source eBPF project, you can make it discoverable and AI-usable by adding a recipe here.

Each contribution helps expand the **open eBPF package ecosystem** — empowering developers, observability engineers, and AI agents to explore the kernel safely.

---

## 🪪 Credits

Developed as part of the **KAI Project** —
an open framework for AI-driven kernel observability and control.