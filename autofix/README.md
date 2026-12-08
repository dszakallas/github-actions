# Autofix action

A composite GitHub Action that commits and pushes working-tree autofixes to a pull request branch.
By default it executes inside `devenv shell`, and the shell command is overridable.

## Prerequisites

1. **Shell environment**: When using the default `shell` (`devenv shell bash -- -e {0}`), `devenv`
   must be available on the runner `PATH`.
2. **Workflow permissions**: The calling job needs write access to repository contents:

   ```yaml
   permissions:
     contents: write
   ```

3. **Failure condition on caller step**: Because GitHub Actions skips subsequent steps after a failure,
   add `if: failure()` to the `uses:` step when running this action after a failing check.

## Usage

### Example

```yaml
name: CI

on:
  pull_request:
    branches:
      - main

jobs:
  test:
    runs-on: ubuntu-latest

    permissions:
      contents: write

    steps:
      - name: Checkout code
        uses: actions/checkout@v6

      - name: Install Nix and devenv
        uses: cachix/install-nix-action@v31

      - name: Run checks
        run: devenv test

      - name: Apply autofixes
        if: failure()
        uses: dszakallas/github-actions/autofix@main
```

### Overriding bot identity and shell

```yaml
      - name: Apply autofixes
        if: failure()
        uses: dszakallas/github-actions/autofix@main
        with:
          bot_name: 'my-bot[bot]'
          bot_email: '123456+my-bot[bot]@users.noreply.github.com'
          commit_message: 'style: apply fixes'
          shell: 'bash -e {0}'
```

## Inputs

| Input            | Description                                        | Required | Default                         |
| ---------------- | -------------------------------------------------- | -------- | ------------------------------- |
| `bot_name`       | Git `user.name` for the commit                     | No       | `'github-actions[bot]'`         |
| `bot_email`      | Git `user.email` for the commit                    | No       | `'41898282+github-actions...'`  |
| `commit_message` | Commit message for the autofix commit              | No       | `'chore: apply autofixes'`      |
| `label`          | Required PR label (`''` skips check)               | No       | `'autofix'`                     |
| `shell`          | Shell command (`{0}` is script path)               | No       | `'devenv shell bash -- -e {0}'` |
