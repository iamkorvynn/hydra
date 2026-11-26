#!/usr/bin/env python3
"""Run Antigravity (agy) on the Hydra prompt. Passes the prompt via argv, never through a shell."""
import os
import subprocess

workdir = '/home/hatch/workspace/daily-apps/hydra'
prompt = open(os.path.join(workdir, 'ANTIGRAVITY_PROMPT.md')).read()

env = dict(os.environ)
env['JAVA_TOOL_OPTIONS'] = '-Djava.net.preferIPv4Stack=true'
env['GRADLE_USER_HOME'] = '/home/hatch/workspace/overnight-8-apps/.gradle-home'
env['TMPDIR'] = os.path.join(workdir, '.tmp')
env['CI'] = 'true'
env['GIT_AUTHOR_DATE'] = '2026-11-26T08:00:00+05:30'
env['GIT_COMMITTER_DATE'] = '2026-11-26T08:00:00+05:30'
os.makedirs(env['TMPDIR'], exist_ok=True)

result = subprocess.run(
    ['/home/hatch/.local/bin/agy', '-p', prompt, '--dangerously-skip-permissions'],
    cwd=workdir, env=env,
)
print('agy exit:', result.returncode)
