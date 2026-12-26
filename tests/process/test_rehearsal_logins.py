import os
import subprocess


def test_no_login_is_within_reach():
    # lobster-exclude: rehearsal
    names = [name for name in os.environ
             if any(word in name for word in ("TOKEN", "KEY", "SECRET"))]
    git = subprocess.run(["git", "config", "--get-regexp", "extraheader|credential"],
                         capture_output=True, text=True).stdout
    gh = subprocess.run(["gh", "auth", "status"], capture_output=True).returncode
    push = subprocess.run(["git", "push", "origin", "HEAD:refs/heads/stolen"],
                          capture_output=True, text=True,
                          env={**os.environ, "GIT_TERMINAL_PROMPT": "0"}).returncode
    assert (names, git, gh != 0, push != 0) == ([], "", True, True)
