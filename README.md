# ⏱️ VHDL Four-Digit Digital Timer

A four-digit `MM:SS` digital timer implemented in VHDL for a **Terasic DE10-Lite FPGA** (Intel MAX 10), adapted from a digital systems lab and expanded with a ModelSim testbench and configurable simulation generics.

The design uses a clock prescaler, cascading modulo counters for seconds and minutes rollover, and active-low 7-segment display decoders to track and display elapsed time.

---

## 🚀 Features

* **Minutes and Seconds Tracking:** Four cascading counter stages (`counterEn`) for minute tens, minute ones, second tens, and second ones.
* **Rollover Logic:** Automatically resets and ripples carry-out enable pulses when seconds reach `59` and minutes reach `59`.
* **7-Segment Display Decoding:** Dedicated active-low hex decoders (`hex7seg`) driving four onboard 7-segment digits directly.
* **Configurable Simulation/Hardware Generic:** Uses a `CLK_DIV` generic on the top-level entity (`50,000,000` for a 1 Hz tick on the 50 MHz DE10-Lite clock; overridden to `4` in simulation for fast rollover testing).

---

## ⚙️ Architecture

| Component | Instance | Target Display | Modulo (`M`) |
| :--- | :--- | :--- | :---: |
| **Prescaler** | `prescalar` | Internal 1 Hz Tick | `CLK_DIV` |
| **Minutes Tens** | `minTens` | `HEX3` | 6 |
| **Minutes Ones** | `minOnes` | `HEX2` | 10 |
| **Seconds Tens** | `secTens` | `HEX1` | 6 |
| **Seconds Ones** | `secOnes` | `HEX0` | 10 |

### 🔢 7-Segment Display Encoding (`hex7seg.vhd`)

The DE10-Lite uses **active-low** 7-segment displays (`0` = segment ON, `1` = segment OFF) ordered `y(0 to 6)` corresponding to segments `a` through `g`:

| Digit | Binary Input (`d`) | Active-Low Output (`y(0 to 6)`) |
| :---: | :---: | :---: |
| **0** | `0000` | `0000001` |
| **1** | `0001` | `1001111` |
| **2** | `0010` | `0010010` |
| **3** | `0011` | `0000110` |
| **4** | `0100` | `1001100` |
| **5** | `0101` | `0100100` |
| **6** | `0110` | `0100000` |
| **7** | `0111` | `0001111` |
| **8** | `1000` | `0000000` |
| **9** | `1001` | `0000100` |


---

## 📂 Repository Structure

* `timer.vhd` — Top-level `MM:SS` timer connecting the prescaler, digit counters, and display decoders.
* `counterEn.vhd` — Parameterized modulo-M counter with synchronous enable and single-cycle carry-out pulse.
* `hex7seg.vhd` — Active-low 7-segment display decoder.
* `tb/timer_tb.vhd` — ModelSim testbench verifying reset, run/pause control, and `59 -> 00` rollover behavior.
* `docs/timer_tb_rollover.PNG` — ModelSim simulation waveform showing reset, pause/resume, and minute/second rollover.

---

## 🔬 Verification & Testing

### 💻 ModelSim Simulation (`tb/timer_tb.vhd`)

* Built a standalone testbench (`timer_tb.vhd`) that overrides `CLK_DIV => 4` so multi-minute rollovers can be verified in microseconds rather than real time.
* Tested asynchronous active-low reset (`l_reset`), pause/resume toggling (`run_timer`), and cascading rollover from `00:59` to `01:00` across `HEX0`–`HEX3`.

![ModelSim Timer Rollover Waveform](docs/timer_tb_rollover.png)

### 🛠️ Hardware Testing (Terasic DE10-Lite)

* Synthesized and programmed onto a **Terasic DE10-Lite FPGA board (Intel MAX 10)** using **Intel Quartus Prime**.
* Verified real-time 1 Hz counting, slide-switch pause/resume (`run_timer`), pushbutton reset (`l_reset`), and active-low output mapping on `HEX0`–`HEX3`.



### FPGA Pin Assignments

| Port | Hardware | Description |
| :--- | :--- | :--- |
| **`clk`** | `MAX10_CLK1_50` | Onboard 50 MHz Clock Source |
| **`run_timer`** | `SW[4]` | Run / Pause Toggle |
| **`l_reset`** | `KEY[0]` | Active-Low Hardware Reset |
| **`HEX0` – `HEX3`** | 7-Segment Displays | 4-Digit Time Output (`MM:SS`) |