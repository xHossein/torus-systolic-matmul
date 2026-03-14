# 2D Torus Systolic Matrix Multiplier

[![Language](https://img.shields.io/badge/Language-Verilog-2563eb)](rtl/)
[![Architecture](https://img.shields.io/badge/Architecture-2D_Torus_Systolic-4f46e5)](rtl/torus.v)
[![FPGA](https://img.shields.io/badge/FPGA-Xilinx_Artix--7-d97706)](#synthesis)
[![License: MIT](https://img.shields.io/badge/License-MIT-16a34a.svg)](LICENSE)

Synthesizable Verilog implementation of **output-stationary matrix-matrix multiplication** on a parameterized **2D torus systolic array** (Cannon's algorithm).

> [!NOTE]
> Supports configurable operand bit-width (`DATA_WIDTH`), physical grid dimensions (`TORUS_ROWS × TORUS_COLS`), and sub-torus windowing (`MATRIX_SIZE × MATRIX_SIZE` anchored at `(START_ROW, START_COL)`).

## Architecture

```mermaid
flowchart LR
    START["start"]
    A["matrix_a"]
    B["matrix_b"]
    CTRL["controller (FSM + Counter)"]
    DONE["done"]
    RES["result"]

    subgraph DP["datapath"]
        SKEWA["Row Skew: (c + r) mod M"]
        SKEWB["Col Skew: (r + c) mod M"]
        PE["pe Grid (2D Torus MAC + Shift)"]
        WIN["Active Sub-Torus Gather"]
        SKEWA --> PE
        SKEWB --> PE
        PE --> WIN
    end

    START --> CTRL
    A --> SKEWA
    B --> SKEWB
    CTRL -->|"load_en, compute_en"| PE
    CTRL --> DONE
    WIN --> RES

    classDef ioInput fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:1.5px
    classDef ctrl fill:#fef3c7,stroke:#d97706,color:#78350f,stroke-width:1.5px
    classDef logic fill:#ede9fe,stroke:#7c3aed,color:#2e1065,stroke-width:1.5px
    classDef unit fill:#e0e7ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef ioOutput fill:#dcfce7,stroke:#16a34a,color:#14532d,stroke-width:1.5px

    class A,B,START ioInput
    class CTRL ctrl
    class SKEWA,SKEWB,WIN logic
    class PE unit
    class DONE,RES ioOutput
```

### Controller FSM

Each $M \times M$ multiplication completes in **`MATRIX_SIZE + 2` clock cycles** (`1` load + `MATRIX_SIZE` MAC/shift + `1` finish):

```mermaid
stateDiagram-v2
    direction LR
    [*] --> IDLE : rst

    LOAD : load_en = 1
    COMPUTE : compute_en = 1
    FINISH : done = 1

    IDLE --> LOAD : start == 1
    LOAD --> COMPUTE : 1 clk
    COMPUTE --> COMPUTE : compute_count < MATRIX_SIZE - 1
    COMPUTE --> FINISH : compute_count == MATRIX_SIZE - 1
    FINISH --> IDLE : 1 clk
```

## Parameters

| Parameter | Default | Description |
| :--- | :---: | :--- |
| `DATA_WIDTH` | `16` | Input element bit-width (`result` elements are `2 * DATA_WIDTH` bits) |
| `TORUS_ROWS` | `8` | Physical PE rows in the 2D grid |
| `TORUS_COLS` | `8` | Physical PE columns in the 2D grid |
| `MATRIX_SIZE` | `5` | Dimension $M$ of the square matrices and active sub-torus |
| `START_ROW` | `2` | Top row offset of the active sub-torus (`START_ROW + MATRIX_SIZE <= TORUS_ROWS`) |
| `START_COL` | `2` | Left column offset of the active sub-torus (`START_COL + MATRIX_SIZE <= TORUS_COLS`) |

## Structure

```text
torus-systolic-matmul/
├── rtl/
│   ├── torus.v       # Top-level
│   ├── controller.v  # FSM controller & compute cycle counter
│   ├── datapath.v    # 2D PE grid, Cannon skewing, torus links, & output gather
│   └── pe.v          # Processing Element
├── tb/
│   └── tb_torus.v    # Testbench
├── .gitignore
├── LICENSE
└── README.md
```

## Simulation

Simulate with **Vivado CLI** *(on Windows PowerShell, replace `rtl/*.v tb/tb_torus.v` with `(Get-ChildItem rtl\*.v, tb\tb_torus.v).FullName`)*:

```bash
xvlog rtl/*.v tb/tb_torus.v
xelab tb_torus -s tb_torus_sim
xsim tb_torus_sim -runall
```

Sample output (`tb/tb_torus.v`):

```text
--- Matrix A ---          --- Matrix B ---          --- Result C ---
[    1    2    3 ]        [    1    0    2 ]        [    7    9    4 ]
[    4    5    6 ]        [    0    3    1 ]        [   16   21   13 ]
[    7    8    9 ]        [    2    1    0 ]        [   25   33   22 ]
```

## Synthesis

Post-place-and-route Out-of-Context (`-mode out_of_context`) results in Vivado 2019.1 targeting Xilinx Artix-7 (`xa7a15tcpg236-2I`) with default parameters (`TORUS_ROWS=8`, `TORUS_COLS=8`, `MATRIX_SIZE=5`, `DATA_WIDTH=16`) constrained at `200 MHz`:

| Resource | Used | Available | Utilization |
| :--- | :---: | :---: | :---: |
| Slice LUTs | 806 | 10,400 | 7.75% |
| Slice Registers (FF) | 814 | 20,800 | 3.91% |
| Occupied Slices | 274 | 8,150 | 3.36% |
| DSP48E1 | 25 | 45 | 55.56% |
| Block RAM | 0 | 25 | 0.00% |

- **Timing (`200 MHz` constraint):** `WNS = +0.815 ns`, `WHS = +0.159 ns` (**Routed $F_{\max} \approx 238.9\text{ MHz}$**; `7` cycles / `~29.3 ns` per $5 \times 5$ matrix multiplication).
- **On-Chip Power (`@ 200 MHz`):** **106 mW** total (**38 mW** dynamic, **68 mW** static).

## License

Licensed under the [MIT License](LICENSE).
