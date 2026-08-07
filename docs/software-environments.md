# Software environments

Install project dependencies inside your own account. Regular users do not need administrator access for most Python, C/C++, and research software workflows.

## Python with Conda

The interactive desktop shell may start in Conda's `base` environment, shown as `(base)` in the prompt. That is an environment indicator, not another account. Confirm the account with `whoami`.

Keep `base` stable and create one environment per project:

```bash
conda create -n myproject python=3.11
conda activate myproject
python --version
which python
```

Inspect and remove environments:

```bash
conda env list
conda deactivate
conda env remove -n myproject
```

Record an environment in the project repository:

```bash
conda env export --from-history > environment.yml
conda env create -f environment.yml
```

Use `--from-history` for a concise, more portable specification. For an exact snapshot, omit it, but expect platform-specific packages in the result.

If `conda` works in the desktop terminal but not over SSH, start an interactive login shell or initialize Conda for Bash:

```bash
bash -l
```

Do not run `sudo conda` or install project packages into the shared base environment.

## Python with `venv`

For projects that do not need Conda:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Use `python -m pip` so the installer and interpreter come from the same environment. Do not use `sudo pip`.

## User-level tools

Python command-line tools can be installed under your account:

```bash
python3 -m pip install --user PACKAGE
```

If commands installed this way are not found, add the user binary directory to `~/.bashrc`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Then reload it with `source ~/.bashrc`.

## Building C/C++ software without root

Compilers, Make, and CMake are available. Install project-local software under `~/.local` or a project directory:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$HOME/.local"
cmake --build build -j"$(nproc)"
cmake --install build
```

Prefer reproducible build instructions committed to the project repository. If a required system library or toolchain is missing, open a maintenance issue with the package name, required version, and project justification.

## CUDA software

The NVIDIA driver and GPU are system-managed. Do not install or replace drivers from a user account. Check the current driver-visible CUDA compatibility with:

```bash
nvidia-smi
```

An application may bundle its own CUDA runtime (for example, a Conda or PyTorch package). Test that combination in a dedicated environment. The CUDA compiler `nvcc` is not guaranteed to be in the default shell path.

## Reproducibility checklist

- Keep dependency files (`environment.yml`, `requirements.txt`, lockfiles) with the project.
- Record non-default environment variables and dataset paths.
- Pin versions when results depend on implementation details.
- Keep source code in Git; do not rely on shell history as documentation.
- Never commit credentials, private keys, access tokens, or participant-sensitive data.

See the official [Conda environment guide](https://docs.conda.io/projects/conda/en/stable/user-guide/tasks/manage-environments.html) for additional environment operations.
