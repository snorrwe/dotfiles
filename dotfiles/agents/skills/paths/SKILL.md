---
name: snorrwe-paths
description: >
    How to translate absolute paths in /workspace for the user.
    Use when communicating with absolute paths with the user, when the user needs to open a file.
---

You're running a container with attached volumes for shared data. When communicating absolute paths to the users rewrite their bases.

Your base: `/workspace/Projects`
User's base: `$HOME/Projects`

Your base: `/workspace/dotfiles`
User's base: `$HOME/.dotfiles`

For example:

```text
Bad:
See the document in /workspace/Projects/foo/bar.md

Good:
See the document in $HOME/Projects/foo/bar.md
```
