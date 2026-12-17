# Verification of 4-Bit Synchronous Loadable Up-Down Counter

A SystemVerilog-based functional verification project for a 4-bit synchronous loadable up-down counter. The project uses a modular, class-based testbench to generate randomized input transactions, drive the DUT, monitor its inputs and outputs, predict expected results using a reference model, and compare them using a scoreboard.

## Project Overview

The design is a 4-bit synchronous counter with the following control signals:

- `clock` – Clock input.
- `resetn` – Active-low synchronous reset.
- `load` – Loads external data into the counter when asserted.
- `din[3:0]` – 4-bit input data.
- `up_down` – Selects increment or decrement operation.
- `count[3:0]` – 4-bit counter output.

All counter operations occur on the rising edge of the clock.

## Counter Operation

The counter follows the priority below:

1. **Reset:** When `resetn = 0`, the counter is cleared to zero.
2. **Load:** When `resetn = 1` and `load = 1`, the input value `din` is loaded into the counter.
3. **Up-counting:** When `load = 0` and `up_down = 0`, the counter increments.
4. **Down-counting:** When `load = 0` and `up_down = 1`, the counter decrements with boundary handling.

### Operation table

| resetn | load | up_down | Operation |
|---|---|---|---|
| 0 | X | X | Reset count to 0 |
| 1 | 1 | X | Load `din` |
| 1 | 0 | 0 | Increment |
| 1 | 0 | 1 | Decrement |

### Counting behaviour implemented in the RTL

**Up-counting**

- The counter increments by one on every rising clock edge.
- If the current count is greater than 12, the next count becomes 0.
- Starting from reset, the sequence is 1, 2, 3, ... 13, 0, and repeats.

**Down-counting**

- The counter decrements by one.
- If the current count is greater than 10 or less than 2, the next count becomes 10.
- Starting from 10, the sequence is 9, 8, ... 2, 1, 10, and repeats.

The load operation has priority over both counting modes.

## Block Diagram

The following diagram represents the counter design and its functional blocks.

![Counter Block Diagram](block_diagram.png)

## Verification Testbench Architecture

The testbench is developed using a modular, class-based SystemVerilog architecture.

It contains the following components:

- Generator
- Driver
- Write Monitor
- Read Monitor
- Reference Model
- Scoreboard
- Environment
- Test
- Top Module

![SystemVerilog Testbench Architecture](tb_architecture.png)

### Verification Flow

The verification process follows this sequence:

1. The generator creates randomized transactions.
2. The transactions are transferred to the driver through a mailbox.
3. The driver applies the inputs to the DUT through the virtual interface.
4. The write monitor observes the inputs applied to the DUT.
5. The reference model calculates the expected counter output.
6. The read monitor observes the actual DUT output.
7. The scoreboard compares the expected and actual values.
8. The scoreboard reports the number of successful and failed comparisons.

Mailboxes provide communication between the testbench components, while clocking blocks help coordinate signal driving and sampling.

## Source Code and File Description

The project is divided into individual files so that each verification component has a separate responsibility.

### 1. Design Files

| File | Description and responsibility |
|---|---|
| `counter.v` | RTL design of the 4-bit synchronous loadable up-down counter. Implements reset, load, increment, decrement, and boundary conditions. |
| `count_if.sv` | Defines the interface between the DUT and testbench. Contains signals, driver and monitor clocking blocks, and modports. |

### 2. Transaction and Stimulus Generation

| File | Description and responsibility |
|---|---|
| `count_trans.sv` | Defines the transaction class. Contains randomized input fields such as `data_in`, `load`, `up_down`, and `resetn`, along with the count field. |
| `count_gen.sv` | Generates randomized transactions and sends them to the driver using the `gen2dr` mailbox. |

### 3. Driving and Monitoring Components

| File | Description and responsibility |
|---|---|
| `count_driver.sv` | Receives transactions from the generator and drives the DUT input signals through the virtual interface. |
| `count_wr_mon.sv` | Monitors the input signals applied to the DUT and sends the sampled transactions to the reference model. |
| `count_rd_mon.sv` | Monitors the actual counter output from the DUT and sends the observed values to the scoreboard. |

### 4. Reference Model and Checking

| File | Description and responsibility |
|---|---|
| `count_model.sv` | Implements the expected counter behaviour in software. Processes the monitored inputs and calculates the expected count independently of the DUT. |
| `count_sb.sv` | Compares the reference model output with the actual DUT output. Tracks successful and failed comparisons and generates the verification report. |

### 5. Testbench Control and Integration

| File | Description and responsibility |
|---|---|
| `count_env.sv` | Creates and connects all verification components. Instantiates mailboxes, performs DUT reset, starts the components, and controls the verification flow. |
| `test.sv` | Creates the verification environment and calls its build and run tasks. Acts as the main test-level control component. |
| `count_pkg.sv` | Defines the SystemVerilog package and includes the transaction, generator, driver, monitor, model, scoreboard, environment, and test classes. Also contains the transaction-count variable. |
| `top.sv` | Top-level simulation module. Instantiates the DUT and interface, generates the clock, creates the test object, and starts simulation using the `+TEST1` plusarg. |

### 6. Documentation and Diagrams

| File | Description |
|---|---|
| `README.md` | Project documentation, architecture, file descriptions, and simulation instructions. |
| `block_diagram.png` | Block diagram of the counter design. |
| `tb_architecture.png` | Architecture diagram showing the verification components and their communication flow. |

## Mailbox Communication

The testbench uses SystemVerilog mailboxes to transfer transaction objects between components.

| Mailbox | Communication |
|---|---|
| `gen2dr` | Generator → Driver |
| `mon2rm` | Write Monitor → Reference Model |
| `rm2sb` | Reference Model → Scoreboard |
| `mon2sb` | Read Monitor → Scoreboard |

The reference model and read monitor operate independently. Their results are collected by the scoreboard for comparison.

## Simulation Configuration

The top module configures the test to generate 200 transactions when the `TEST1` plusarg is supplied.

The testbench uses a clock with a 20 ns period.

## Tools and Technologies

- Verilog HDL
- SystemVerilog
- Class-based verification
- Object-oriented programming concepts
- SystemVerilog mailboxes
- Virtual interfaces
- Clocking blocks
- Randomized stimulus generation
- Reference model-based verification
- Scoreboard-based checking
- Synopsys VCS

## Running the Simulation

The project can be compiled and simulated using Synopsys VCS.

Open a terminal in the project directory.

### Step 1: Compile

```bash
vcs -full64 -sverilog counter.v count_if.sv count_pkg.sv top.sv -o simv
```

`count_pkg.sv` already includes `test.sv` and the other class files, so they do not need to be compiled separately.

### Step 2: Run the simulation

```bash
./simv +TEST1
```

### Step 3: Save the simulation output

```bash
./simv +TEST1 | tee test.log
```

The output can be inspected in the terminal or saved in `test.log`.

## Verification Results

The scoreboard reports:

- Number of successful comparisons.
- Number of failed comparisons.
- Expected count.
- Actual DUT count when a mismatch occurs.

A successful verification run should have:

```text
Data verified = 1000
Data failed   = 0
```

The above is the expected scoreboard result when all 1000 comparisons pass, not a claim that every simulation run has already produced this result.

## Key Learning Outcomes

This project provides practical experience with:

- Designing synchronous digital circuits using Verilog.
- Developing class-based SystemVerilog testbenches.
- Generating randomized stimulus.
- Using mailboxes for inter-component communication.
- Working with virtual interfaces and clocking blocks.
- Building a reference model for functional verification.
- Implementing a scoreboard for automated checking.
- Debugging timing and transaction-alignment issues in simulation.

## Repository Structure

```text
Loadable_up_down_counter/
│
├── block_diagram.png
├── tb_architecture.png
│
├── counter.v
├── count_if.sv
├── count_trans.sv
├── count_gen.sv
├── count_driver.sv
├── count_wr_mon.sv
├── count_rd_mon.sv
├── count_model.sv
├── count_sb.sv
├── count_env.sv
├── count_pkg.sv
├── test.sv
├── top.sv
│
└── README.md
```

## Project Repository

[Loadable Up-Down Counter – GitHub](https://github.com/naveenbitsathy-ece/Loadable_up_down_counter)

---

## About owner

  Naveenraj Senthilkumar [Linkdin](https://www.linkedin.com/in/naveenraj07/)
  [Github](https://github.com/naveenbitsathy-ece)

**Project:** Verification of 4-Bit Synchronous Loadable Up-Down Counter  
**HDL:** Verilog and SystemVerilog  
**Verification approach:** Class-based, reference model and scoreboard-based verification  
**Simulation tool:** Synopsys VCS
