# openvla-finetune

Fine-tuning vision-language-action policies (SmolVLA via LeRobot, OpenVLA later) on LIBERO,
on a personal budget: debug locally on an 8 GB RTX 2080 Super, train on rented cloud GPUs.

## Environment

One Docker image holds the whole environment (LeRobot pinned to a commit, all packages pinned
to the versions validated locally). It contains no data, checkpoints or credentials.

```bash
# build
docker build -f docker/Dockerfile -t ghcr.io/jiarunw/lerobot-train:latest .

# run locally (GPU; HF cache and runs persisted on the host)
docker run --rm -it --gpus all --shm-size=8g \
  -v ~/.cache/huggingface:/workspace/.cache/huggingface \
  -v ~/projects/runs:/workspace/runs \
  ghcr.io/jiarunw/lerobot-train:latest bash
```

On a cloud pod, `/workspace` is a persistent network volume; the same paths apply.

## Training

```bash
DRY_RUN=1 train.sh my_run          # print the resolved config only
BS=32 STEPS=20000 train.sh my_run  # train; re-running the same name resumes
```

See the header of `scripts/train.sh` for all settings.

## Acknowledgements and attribution

This project would not exist without the open-source work it builds on. **The models,
training framework, simulator, benchmark and datasets are not ours:**

- [LeRobot](https://github.com/huggingface/lerobot) and
  [SmolVLA](https://huggingface.co/lerobot/smolvla_base) by Hugging Face: the training
  framework, policy architecture and pretrained weights
- [LIBERO](https://github.com/Lifelong-Robot-Learning/LIBERO) (Liu et al.): the benchmark and
  task suites, with [robosuite](https://github.com/ARISE-Initiative/robosuite) and
  [MuJoCo](https://github.com/google-deepmind/mujoco) for simulation
- the [`lerobot/libero`](https://huggingface.co/datasets/lerobot/libero) dataset
- PyTorch, NVIDIA CUDA libraries and the wider Python ecosystem

What this repository adds: the reproducible environment, training/evaluation scripts,
experiment design, and the results and analysis. See
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for licenses and citations of everything
used. The Docker image ships the license texts of all bundled software under `/opt/licenses`.

## License

The code in this repository is licensed under the [Apache License 2.0](LICENSE).
Third-party components remain under their own licenses (see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
