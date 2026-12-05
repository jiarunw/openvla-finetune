#!/usr/bin/env bash
# Container entrypoint.
# - If PUBLIC_KEY is set (Runpod injects it from the account's SSH keys), start sshd.
# - Make platform-injected env vars (HF_TOKEN etc.) visible in SSH sessions too.
# - Then run the given command, or idle so the pod stays up for interactive use.
set -e

if [ -n "${PUBLIC_KEY:-}" ]; then
    mkdir -p /root/.ssh && chmod 700 /root/.ssh
    echo "$PUBLIC_KEY" >> /root/.ssh/authorized_keys
    chmod 600 /root/.ssh/authorized_keys
    ssh-keygen -A >/dev/null
    mkdir -p /run/sshd
    /usr/sbin/sshd
    echo "sshd started"
fi

# SSH logins don't inherit the container's env; persist the relevant vars (root-only file).
umask 077
export -p | grep -E ' (HF_[A-Z_]*|WANDB_[A-Z_]*|RUNPOD_[A-Z_]*|RUNS_DIR|MUJOCO_GL|PATH)=' > /etc/vla_env || true
grep -q /etc/vla_env /root/.bashrc 2>/dev/null || echo '[ -f /etc/vla_env ] && . /etc/vla_env' >> /root/.bashrc
umask 022

mkdir -p "${RUNS_DIR:-/workspace/runs}" "${HF_HOME:-/workspace/.cache/huggingface}"

if [ "$#" -gt 0 ]; then
    exec "$@"
else
    exec sleep infinity
fi
