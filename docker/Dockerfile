# syntax=docker/dockerfile:1
# Training/eval environment for SmolVLA (LeRobot) on LIBERO.
# Code + deps only: no data, no checkpoints, no secrets. Those live on a mounted
# volume (/workspace) and in Hugging Face repos, so the image is safe to publish.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# ffmpeg: torchcodec video decoding; libegl/libgl/osmesa: MuJoCo rendering for LIBERO eval;
# openssh-server: remote shell on cloud pods (only started when PUBLIC_KEY is set).
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3.12 python3.12-venv python3.12-dev build-essential \
        git ca-certificates curl ffmpeg \
        libegl1 libgl1 libgles2 libglib2.0-0 libosmesa6 \
        openssh-server tmux htop nano rsync \
    && rm -rf /var/lib/apt/lists/*

RUN python3.12 -m venv /opt/venv
ENV PATH=/opt/venv/bin:$PATH

# Pinned to the exact LeRobot commit + package versions that were validated locally.
ARG LEROBOT_REF=b13b952556c597d1e0849cadb6b6e7496bc5a2f3
COPY docker/constraints.txt /opt/constraints.txt
RUN pip install -U pip wheel \
    && pip install -c /opt/constraints.txt \
        "lerobot[training,smolvla,libero,peft] @ git+https://github.com/huggingface/lerobot@${LEROBOT_REF}" \
    && python -c "import torch, lerobot; print('torch', torch.__version__, 'cuda', torch.version.cuda)"

# LIBERO asks interactively for its paths on first import unless this file exists.
RUN python - <<'PY'
import importlib.util, os
root = os.path.join(os.path.dirname(importlib.util.find_spec("libero").origin), "libero")
os.makedirs(os.path.expanduser("~/.libero"), exist_ok=True)
cfg = {
    "assets": f"{root}/./assets",
    "bddl_files": f"{root}/./bddl_files",
    "benchmark_root": root,
    "datasets": f"{root}/../datasets",
    "init_states": f"{root}/./init_files",
}
with open(os.path.expanduser("~/.libero/config.yaml"), "w") as f:
    f.writelines(f"{k}: {v}\n" for k, v in cfg.items())
print(open(os.path.expanduser("~/.libero/config.yaml")).read())
PY

# Everything persistent goes under /workspace (a network volume on the cloud, a bind mount locally).
ENV HF_HOME=/workspace/.cache/huggingface \
    RUNS_DIR=/workspace/runs \
    MUJOCO_GL=egl \
    NVIDIA_DRIVER_CAPABILITIES=compute,utility,graphics

# License texts of every bundled Python package -> /opt/licenses/python (+ SUMMARY.tsv).
# Ubuntu packages keep their own copyright files under /usr/share/doc/*/copyright.
COPY docker/collect_licenses.py /opt/licenses/collect_licenses.py
RUN python /opt/licenses/collect_licenses.py /opt/licenses/python \
    && mkdir -p /opt/licenses/python/lerobot-0.7.1 \
    && curl -fsSL "https://raw.githubusercontent.com/huggingface/lerobot/${LEROBOT_REF}/LICENSE" \
         -o /opt/licenses/python/lerobot-0.7.1/LICENSE
COPY LICENSE NOTICE THIRD_PARTY_NOTICES.md /opt/licenses/

COPY scripts/ /opt/vla/scripts/
COPY docker/start.sh /start.sh
RUN chmod +x /start.sh /opt/vla/scripts/*.sh
ENV PATH=/opt/vla/scripts:$PATH

# "licenses" covers only this project's own scripts and configuration. The image also bundles
# third-party software (LeRobot, PyTorch, NVIDIA CUDA libraries, LIBERO, MuJoCo, Ubuntu packages,
# ...) under their own licenses; see /opt/licenses.
LABEL org.opencontainers.image.source="https://github.com/jiarunw/openvla-finetune" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.version="0.1.0" \
      org.opencontainers.image.description="SmolVLA/LeRobot fine-tuning + LIBERO eval environment. Bundles third-party software under its own licenses; see /opt/licenses."

WORKDIR /workspace
CMD ["/start.sh"]
