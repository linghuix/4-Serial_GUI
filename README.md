<h1 align="center">PGRS — Low-Cost Pathological Gait-Recognition System for Children</h1>

<p align="center">
  An <b>8 × 8 plantar-pressure insole</b> streams to a MATLAB GUI that filters the signal in real time
  and classifies a child's gait as <b>normal, toe-in, toe-out or flat foot</b> with a scikit-learn model.
</p>

<p align="center">
  <a href="https://doi.org/10.1186/s12938-021-00898-0"><img src="https://img.shields.io/badge/Paper-BioMed%20Eng%20OnLine%202021-1f6feb" alt="Paper"></a>
  <a href="https://patents.google.com/patent/CN112244819A/en"><img src="https://img.shields.io/badge/Patent-CN112244819A-6f42c1" alt="Patent CN112244819A"></a>
  <img src="https://img.shields.io/badge/MATLAB-GUIDE%20GUI-e16737?logo=mathworks" alt="MATLAB">
  <img src="https://img.shields.io/badge/Python-scikit--learn-3776ab?logo=python&logoColor=white" alt="Python scikit-learn">
  <img src="https://img.shields.io/badge/hardware-Arduino%20%7C%20STM32F103-03234B" alt="Arduino | STM32F103">
</p>

<p align="center">
  <img src="docs/hero.jpg" width="300" alt="Plantar-pressure sandal of the gait-recognition system">
</p>

## Demo

Plantar-pressure tests with children wearing the sensor sandals: in a hospital corridor (left) and walking toward the camera (right). Faces are blurred.

<table>
  <tr>
    <td width="50%"><video src="https://github.com/user-attachments/assets/60f85666-758c-4623-b7f9-521a0a5a822e" controls muted></video></td>
    <td width="50%"><video src="https://github.com/user-attachments/assets/f54a868d-6b1c-4747-88c0-89641d3e9ecc" controls muted></video></td>
  </tr>
</table>

## Highlights

- **Low-cost hardware, pressure only** — one 8 × 8 resistive pressure-sensor array (64 cells) under the foot, read by an Arduino (30 Hz) or a smaller STM32F103 board (50 Hz). No cameras, no IMUs.
- **Tested on 17 children** — recognises three pathological gaits (toe-in, toe-out, flat foot) and normal gait, in a **dynamic** (walking) and a **static** (standing) mode.
- **Published accuracy** (stratified 10-fold cross-validation, from the paper):

  | Mode | Intra-subject | Inter-subject |
  |---|---|---|
  | Static (standing) | 92.41 % | 85.78 % |
  | Dynamic (walking) | 97.79 % | 78.81 % |

- **Real-time pipeline in the GUI** — adaptive low-pass filter whose cut-off follows how fast the pressure changes, frequency-domain features from a 256-sample window, and a one-click "Your gait classification result is …" screen.
- **Model comparison toolkit** — `分类模型训练/human-dynamic.py` with `module/Algori_Compare.py` benchmarks 11 scikit-learn pipelines (SVM, decision tree, LDA, kNN, MLP, each with PCA or LDA reduction) on accuracy, variance and time cost.
- Basis of a Chinese invention patent (CN112244819A) and a journal paper in *BioMedical Engineering OnLine* (2021).

## System overview

<p align="center">
  <img src="docs/pressure-map-vs-foot.png" width="560" alt="Live 8x8 pressure map in the GUI (left) next to the physical sensor array under the foot (right)">
</p>

1. **Acquire** — the microcontroller scans the 8 × 8 array and sends each frame over a serial port (115200 baud, `COM3` by default).
   - Arduino: one ASCII text line per row, frames separated by a non-numeric line.
   - STM32F103: 128-byte binary frames (64 × 16-bit values, low byte first).
2. **Filter** — first-order low-pass filter (bilinear discretisation) on all 64 cells. The cut-off frequency is raised when the pressure changes quickly and lowered when it is steady, so fast heel strikes are kept and noise is removed.
3. **Extract features**
   - *Dynamic mode* (`1-Arduino 展示/serial_GUI.m`): the 64 cells are merged into 16 foot regions; for each region the last 256 samples are normalised and Fourier-transformed, and the amplitude is summed in five bands from 0 to 10 Hz → **80 features**.
   - *Static mode* (`2-ARM小体积/static/展示/serial_GUI.m`): the filtered 8 × 8 map is averaged over 20 frames, baseline-subtracted and normalised → **64 features**.
4. **Classify** — MATLAB calls `model.py`, which loads the pickled scikit-learn pipeline and returns the label. Labels used in the code: normal, toe-in, toe-out, flat foot, high arch, abnormal, standing still.
5. **Display** — the live pressure map / sensor curves, then the classification result in the GUI.

## Hardware

| Component | Details | |
|---|---|---|
| Plantar-pressure sensor array | 8 × 8 resistive cells, ribbon-cable output; cell indices (1,1)…(8,8) marked | <img src="docs/sensor-array.png" width="140" alt="8x8 pressure-sensor array"> |
| Sandal mount | Array fixed under the foot in a strap sandal | <img src="docs/hero.jpg" width="110" alt="Sandal"> |
| Acquisition board, version 1 | Arduino, 30 Hz, ASCII serial | |
| Acquisition board, version 2 ("small-size") | STM32F103, 50 Hz, binary serial | |
| PC | MATLAB GUI + Python 3 (scikit-learn) | |

<!-- TODO: the Arduino sketch and STM32 firmware are not in this repository. Add them, or link to the firmware repo. -->

## Repository structure

```text
1-Arduino 展示/         Arduino (30 Hz) dynamic gait recognition GUI (serial_GUI.m/.fig),
                        Model_py.m (MATLAB → Python bridge), model.py
2-ARM小体积/            STM32F103 (50 Hz) static recognition: GUI in static/展示/,
                        feature extraction (static/数据处理/AI/ARM_50HZ.m), threshold baseline,
                        data viewer 数据阅读器.m
分类模型训练/           Model training and evaluation (dynamic data)
├── Prehandle_Data.m          feature extraction → tmp/features.mat
├── train_model.py            train LDA + linear SVM, 10-fold CV, save tmp/ModelFile.txt
├── multi_training_model.py   compare many algorithms on one dataset
├── model_sample_test.py      compare one algorithm across datasets
├── train_model_group.py      inter-subject test (leave-group-out)
├── human-dynamic.py          stratified 10-fold comparison of 11 pipelines
├── module/Algori_Compare.py  reusable comparison / plotting classes
└── 数据处理结果分析.txt       logged experiment results (in Chinese)
fig/                    Arduino 30 Hz preprocessing / calibration scripts
fig_arm/                STM32F103 50 Hz preprocessing script
0-传感器按压检测/        Sensor-cell press test (cell numbering photos)
100-Matlab GUI测试/     Experiments with MATLAB GUI features (backgrounds, video playback)
```

## Branches

Single branch, `master`. The Arduino and STM32 versions are in separate folders.

## Build & run

> **Data:** the recorded plantar-pressure data and the trained models are not published, to protect the
> participants' privacy. To run the pipeline, record your own data with the acquisition board.

Requirements: MATLAB (GUIDE GUIs, `serial` object), Python 3 with `numpy`, `scipy`, `scikit-learn`, `matplotlib`.

1. **Train a model** on your own recordings (dynamic data):
   ```bash
   # in MATLAB: run 分类模型训练/Prehandle_Data.m   → tmp/features.mat
   cd 分类模型训练
   python train_model.py <n_components> <cross_val 0|1> <save 0|1> <cali 0|1>
   # e.g. python train_model.py 4 1 1 0   → tmp/ModelFile.txt
   ```
2. **Run the GUI**: open `1-Arduino 展示/serial_GUI.m` in MATLAB, set `COM` and `rate` in `serial_GUI_OpeningFcn`, connect the board and press the start button. The GUI shows the predicted gait class.
3. **Classify a feature vector from the command line**:
   ```bash
   python model.py "f1,f2,...,f80" 0
   ```

> **Note:** the scripts use absolute Windows paths (e.g. `D:\1-embed\4-Serial_GUI\...`) and `cd` into them. Change these paths to your checkout before running. Some `.m` files in `2-ARM小体积/` are GBK-encoded.

## Results

The published results are summarised in [Highlights](#highlights). The paper also found that static recognition is less accurate within subjects because children do not stand naturally during the test. See the paper for confusion matrices and time costs.

<!-- TODO: add one result figure from the paper (e.g. per-class accuracy or confusion matrix) as docs/result.png. -->

## Citation

```bibtex
@article{xu2021pgrs,
  title   = {Machine-learning-based children's pathological gait classification with low-cost gait-recognition system},
  author  = {Xu, Linghui and Chen, Jiansong and Wang, Fei and Chen, Yuting and Yang, Wei and Yang, Canjun},
  journal = {BioMedical Engineering OnLine},
  volume  = {20},
  number  = {1},
  pages   = {62},
  year    = {2021},
  doi     = {10.1186/s12938-021-00898-0}
}
```

Patent: L. Xu, W. Yang, C. Yang, L. Yu, *System and method for identifying abnormal gait of child based on plantar pressure array detection*, CN112244819A, 2021.

## Author

**Linghui Xu** — PhD candidate, KTH MoveAbility Lab, KTH Royal Institute of Technology.
Research: exoskeletons, rehabilitation, gait analysis, wearable sensors.
Website: [linghuix.github.io](https://linghuix.github.io)

Developed at Zhejiang University (supervisor: Prof. Canjun Yang).
