# Third-party notices

This project is a thin layer of scripts and configuration on top of other people's work.
**The models, training framework, simulator, benchmark and datasets listed below are not
ours**; they belong to their respective authors and are used under their licenses.
Only the files in this repository are covered by this repository's `LICENSE` (Apache-2.0).

## What this repository contributes

- `docker/`: a reproducible environment definition (pinned versions, entrypoint, license collection)
- `scripts/`: training / evaluation wrappers, experiment configuration
- experiment design, results and analysis documented in this repository

## Software bundled in the Docker image

The image `ghcr.io/jiarunw/lerobot-train` installs and redistributes the following
(unmodified) software. Full license texts for **every** bundled Python package are in the
image under `/opt/licenses/python/` (index: `SUMMARY.tsv`); Ubuntu system packages keep
their copyright files under `/usr/share/doc/<package>/copyright`, and their sources are
available from the Ubuntu archive.

| Component | Version | License | Upstream |
|---|---|---|---|
| LeRobot (incl. SmolVLA implementation) | 0.7.1, commit `b13b952` | Apache-2.0 | https://github.com/huggingface/lerobot |
| PyTorch | 2.15.0 | PyTorch license (BSD-3-Clause-style) plus bundled components; package metadata declares `Apache-2.0 AND BSD-3-Clause AND MIT AND ...` | https://github.com/pytorch/pytorch |
| torchvision | 0.29.2 | BSD-3-Clause | https://github.com/pytorch/vision |
| torchcodec | 0.17.0 | BSD-3-Clause (bundles FFmpeg-related and NVIDIA components under their own licenses) | https://github.com/pytorch/torchcodec |
| Transformers | 5.22.2 | Apache-2.0 | https://github.com/huggingface/transformers |
| Accelerate / huggingface_hub / datasets / safetensors | see `SUMMARY.tsv` | Apache-2.0 | https://github.com/huggingface |
| LIBERO (`hf-libero`) | 0.1.5 | MIT | https://github.com/huggingface/LIBERO (fork of https://github.com/Lifelong-Robot-Learning/LIBERO) |
| robosuite | 1.4.0 | MIT | https://github.com/ARISE-Initiative/robosuite |
| BDDL | 1.0.1 | MIT | https://github.com/StanfordVL/bddl |
| MuJoCo | 3.8.1 | Apache-2.0 | https://github.com/google-deepmind/mujoco |
| NVIDIA CUDA runtime libraries (cuBLAS, cuDNN, ...) | see `SUMMARY.tsv` | NVIDIA proprietary license (redistributable runtime components, as distributed on PyPI) | https://developer.nvidia.com/cuda-toolkit |
| Ubuntu 24.04 base image and packages (incl. FFmpeg) | 24.04 | various (GPL, LGPL, MIT, ...) per package | https://ubuntu.com |

`/opt/licenses/python/SUMMARY.tsv` is generated at build time from the installed packages'
metadata and is the authoritative list; the table above highlights the main components.

## Not bundled (downloaded at run time)

| Asset | License | Source |
|---|---|---|
| SmolVLA pretrained weights `lerobot/smolvla_base` | see model card | https://huggingface.co/lerobot/smolvla_base |
| Dataset `lerobot/libero` (rev `a1aaacb`) | Apache-2.0 (per dataset card) | https://huggingface.co/datasets/lerobot/libero |

Fine-tuned checkpoints published from this project are derivatives of the base model and
are released under the base model's license terms, with the base model credited in the
model card. Future OpenVLA-based checkpoints will follow OpenVLA's license and that of
its underlying language model, which will be checked and documented before release.

## Citations

If you build on this work, please cite the original authors:

```bibtex
@article{shukor2025smolvla,
  title={SmolVLA: A Vision-Language-Action Model for Affordable and Efficient Robotics},
  author={Shukor, Mustafa and Aubakirova, Dana and Capuano, Francesco and Kooijmans, Pepijn and Palma, Steven and Zouitine, Adil and Aractingi, Michel and Pascal, Caroline and Russi, Martino and Marafioti, Andres and Alibert, Simon and Cord, Matthieu and Wolf, Thomas and Cadene, Remi},
  journal={arXiv preprint arXiv:2506.01844},
  year={2025}
}

@inproceedings{cadenelerobot,
  title={LeRobot: An Open-Source Library for End-to-End Robot Learning},
  author={Cadene, Remi and Alibert, Simon and Capuano, Francesco and Aractingi, Michel and Zouitine, Adil and Kooijmans, Pepijn and Choghari, Jade and Russi, Martino and Pascal, Caroline and Palma, Steven and Shukor, Mustafa and Moss, Jess and Soare, Alexander and Aubakirova, Dana and Lhoest, Quentin and Gallou\'edec, Quentin and Wolf, Thomas},
  booktitle={The Fourteenth International Conference on Learning Representations},
  year={2026},
  url={https://arxiv.org/abs/2602.22818}
}

@article{liu2023libero,
  title={LIBERO: Benchmarking Knowledge Transfer for Lifelong Robot Learning},
  author={Liu, Bo and Zhu, Yifeng and Gao, Chongkai and Feng, Yihao and Liu, Qiang and Zhu, Yuke and Stone, Peter},
  journal={arXiv preprint arXiv:2306.03310},
  year={2023}
}
```
