#!/usr/bin/env bash
# Fine-tune SmolVLA on lerobot/libero. Works both inside the Docker image and in the local conda env.
#
# Usage:  train.sh <run_name> [extra lerobot-train args...]
#   Re-running with the same run_name resumes from its last checkpoint automatically.
#
# Every setting that matters is set EXPLICITLY here (never inherited from the base model's
# config) and printed before the run. Override with env vars, e.g.:
#   BS=32 STEPS=20000 PRECISION=bf16 train.sh smolvla_libero_full
#
#   BS             batch size                         (default 32)
#   STEPS          total training steps               (default 20000)
#   SAVE           checkpoint every N steps           (default 2000)
#   LR             peak learning rate                 (default 1e-4)
#   WARMUP         warmup steps                       (default 1000)
#   DECAY_STEPS    cosine decay length                (default = STEPS, so LR reaches the floor at the end)
#   FREEZE_VISION  freeze SigLIP vision encoder       (default false; official smolvla_libero: false)
#   EXPERT_ONLY    train only the action expert       (default false; official smolvla_libero: false)
#   PRECISION      no | fp16 | bf16 | auto            (default auto: bf16 on Ampere+, else no)
#   NUM_WORKERS    dataloader workers                 (default: min(nproc-2, 12))
#   HF_REPO        if set, push the final policy to this HF model repo (private)
#   DRY_RUN=1      print the resolved config and exit
set -uo pipefail

NAME=${1:?usage: train.sh <run_name> [extra lerobot-train args...]}
shift

if ! command -v lerobot-train >/dev/null; then
    # local machine: conda env
    source ~/miniconda3/etc/profile.d/conda.sh && conda activate lerobot
fi
export MUJOCO_GL=${MUJOCO_GL:-egl}

RUNS=${RUNS_DIR:-$HOME/projects/runs}
OUT=$RUNS/$NAME
LOG=$RUNS/$NAME.log
GPU_CSV=$RUNS/$NAME.gpu.csv
mkdir -p "$RUNS"

BS=${BS:-32}
STEPS=${STEPS:-20000}
SAVE=${SAVE:-2000}
LR=${LR:-1e-4}
WARMUP=${WARMUP:-1000}
DECAY_STEPS=${DECAY_STEPS:-$STEPS}
FREEZE_VISION=${FREEZE_VISION:-false}
EXPERT_ONLY=${EXPERT_ONLY:-false}
NPROC=$(nproc)
NUM_WORKERS=${NUM_WORKERS:-$(( NPROC > 14 ? 12 : (NPROC > 3 ? NPROC - 2 : 1) ))}
DATASET=lerobot/libero
DATASET_REV=a1aaacb7f6cd6ee5fb43120f673cebb0cfea7dd4   # pinned for reproducibility

PRECISION=${PRECISION:-auto}
if [ "$PRECISION" = auto ]; then
    CC=$(python -c "import torch;print(torch.cuda.get_device_capability()[0] if torch.cuda.is_available() else 0)")
    if [ "$CC" -ge 8 ]; then PRECISION=bf16; else PRECISION=no; fi
fi

GPU_NAME=$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null | head -1)
LAST_CKPT=$OUT/checkpoints/last/pretrained_model

if [ -f "$LAST_CKPT/train_config.json" ]; then
    MODE=resume
    # On resume LeRobot reloads the saved config; only these CLI flags override it.
    ARGS=(--resume=true --config_path="$LAST_CKPT/train_config.json" --steps="$STEPS"
          --num_workers="$NUM_WORKERS")
elif [ -e "$OUT" ]; then
    echo "ERROR: $OUT exists but has no checkpoint to resume from. Delete it or pick another name."; exit 1
else
    MODE=new
    ARGS=(
      --policy.path=lerobot/smolvla_base
      --policy.device=cuda
      --policy.push_to_hub=false
      --policy.freeze_vision_encoder="$FREEZE_VISION"
      --policy.train_expert_only="$EXPERT_ONLY"
      --policy.optimizer_lr="$LR"
      --policy.scheduler_warmup_steps="$WARMUP"
      --policy.scheduler_decay_steps="$DECAY_STEPS"
      --dataset.repo_id="$DATASET"
      --dataset.revision="$DATASET_REV"
      --dataset.video_backend=torchcodec
      --rename_map='{"observation.images.image": "observation.images.camera1", "observation.images.image2": "observation.images.camera2"}'
      --batch_size="$BS"
      --steps="$STEPS"
      --save_freq="$SAVE"
      --log_freq=50
      --num_workers="$NUM_WORKERS"
      --output_dir="$OUT"
      --job_name="$NAME"
    )
    if [ -n "${HF_REPO:-}" ]; then
        ARGS+=(--policy.push_to_hub=true --policy.repo_id="$HF_REPO" --policy.private=true)
    fi
fi
# "no" is LeRobot's default; passing it literally is parsed as YAML boolean False and rejected.
[ "$PRECISION" != no ] && ARGS+=(--accelerator.mixed_precision="$PRECISION")
ARGS+=("$@")

{
echo "================ train.sh $(date -Is) ================"
echo "run           : $NAME  ($MODE)"
echo "gpu           : ${GPU_NAME:-none}   cpus: $NPROC"
echo "output        : $OUT"
if [ $MODE = new ]; then
echo "dataset       : $DATASET @ ${DATASET_REV:0:10}"
echo "batch/steps   : $BS / $STEPS  (save every $SAVE)  -> $(( BS * STEPS )) samples"
echo "lr            : $LR  warmup $WARMUP  cosine decay over $DECAY_STEPS"
echo "freeze_vision : $FREEZE_VISION   train_expert_only: $EXPERT_ONLY"
echo "push to hub   : ${HF_REPO:-no}"
fi
echo "precision     : $PRECISION   workers: $NUM_WORKERS"
echo "extra args    : ${*:-none}"
echo "======================================================"
} | tee -a "$LOG"

[ "${DRY_RUN:-0}" = 1 ] && { printf '%q ' lerobot-train "${ARGS[@]}"; echo; exit 0; }

nvidia-smi --query-gpu=timestamp,memory.used,memory.total,utilization.gpu --format=csv -l 10 >> "$GPU_CSV" &
SMI=$!
trap 'kill $SMI 2>/dev/null || true' EXIT

cd "$RUNS"
lerobot-train "${ARGS[@]}" 2>&1 | tee -a "$LOG"
RC=${PIPESTATUS[0]}
echo "TRAIN_EXIT=$RC" | tee -a "$LOG"
exit $RC
