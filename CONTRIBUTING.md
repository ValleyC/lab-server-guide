# Contributing

Corrections and additions from lab members are welcome. Keep this repository operationally useful: commands should be runnable, explanations should state the relevant assumptions, and infrastructure details should be no broader than needed.

## Before opening a change

1. Search existing issues and pull requests.
2. Reproduce the behavior on the lab server when the test is safe and read-only.
3. Check that the proposed command works for a regular user without `sudo`.
4. Remove credentials, tokens, private keys, personal data, and sensitive research paths from examples and logs.

## Documentation conventions

- Use `USERNAME`, `PROJECT`, `PATH`, and similar explicit placeholders.
- State the client platform when instructions differ across Windows, macOS, and Linux.
- Prefer commands that are idempotent or easy to inspect before execution.
- Put warnings immediately before commands that remove, overwrite, signal, or broadly change permissions.
- Link to upstream documentation for version-sensitive software details.
- Do not claim a package or service is installed without checking the server.

## Pull requests

Keep changes focused. In the description, include:

- the observed problem or missing workflow;
- the proposed behavior;
- how the commands or links were checked;
- whether an administrator action is required.

Changes involving authentication, firewall rules, remote desktop exposure, mounts, permissions, drivers, or system packages require administrator review.
