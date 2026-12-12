README
 · MD
# 🔐 Multi-User Digital Door Lock (Verilog)
 
A 4-user digital door lock written in Verilog HDL. Each user has a 4-bit user ID and their own 4-bit secret code. A correct code opens the door. Three wrong codes in a row lock that user out until the system is reset, while the other users can still get in.

<img width="1908" height="1042" alt="Screenshot 2026-12-13 022725" src="https://github.com/user-attachments/assets/d6561e19-8c58-45a0-b78e-653c91cd38fd" />

 
---
 
## ✨ Features
 
- **4 registered users**, each with their own secret code
- **Separate wrong-attempt counter** for every user
- **Lockout after 3 wrong attempts**, applied only to the user who failed
- **A correct code resets** that user's attempt counter
- **Unknown user IDs** are rejected and not counted as attempts
- **Global reset** clears all counters and unlocks every user
 
---
 
## 👥 User Table
 
| User | User ID | Secret Code |
|------|---------|-------------|
| User 1 | `0001` | `1010` |
| User 2 | `0010` | `1100` |
| User 3 | `0011` | `1011` |
| User 4 | `0100` | `1001` |
 
> Any other user ID (`0000`, `0101` – `1111`) is treated as an **invalid user**.
 
---
 
## 🔌 Port Description

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `rst` | Input | 1 | Asynchronous active-high reset. Clears all counters and lockouts |
| `enter` | Input | 1 | Submit button. The inputs are checked on its rising edge |
| `userID` | Input | 4 | ID of the user trying to enter |
| `code` | Input | 4 | Secret code entered by the user |
| `door_open` | Output | 1 | `1` when the correct code is entered |
| `invalid` | Output | 1 | `1` for an unknown user or a wrong code (1st and 2nd attempt) |
| `locked` | Output | 1 | `1` when the user is locked out |
 
> The outputs stay at their value until the next `enter` press.
 
---
 
## 🏗️ Architecture
 
The design has two main blocks:
 
1. **Code checker (combinational).** Decodes `userID`, checks whether the user exists (`valid_user`) and compares `code` with that user's stored code (`match`).
2. **Control and attempt tracker (sequential).** Runs on the rising edge of `enter`. It holds a 2-bit attempt counter and a lock flag for each user, and drives the three outputs.
 
```mermaid
flowchart LR
    UID["userID [3:0]"]
    CODE["code [3:0]"]
    ENT["enter"]
    RST["rst"]
 
    subgraph CHK["Code Checker (combinational)"]
        DEC["User ID Decoder"]
        CMP["Code Comparator"]
    end
 
    subgraph CTL["Control Logic (posedge enter / rst)"]
        DL["Decision Logic"]
        REG["Per-user registers<br/>attempts_1..4 (2-bit)<br/>locked_1..4 (1-bit)"]
    end
 
    DO["door_open"]
    INV["invalid"]
    LO["locked"]
 
    UID --> DEC
    CODE --> CMP
    DEC -->|valid_user| DL
    CMP -->|match| DL
    ENT --> CTL
    RST --> CTL
    DL --- REG
    DL --> DO
    DL --> INV
    DL --> LO
```
 
### Internal Signals
 
| Signal | Type | Description |
|--------|------|-------------|
| `valid_user` | Combinational | `1` if `userID` is one of the 4 registered users |
| `match` | Combinational | `1` if `code` matches that user's stored code |
| `attempts_1` – `attempts_4` | Register (2-bit) | Wrong-attempt count for each user (0, 1, 2) |
| `locked_1` – `locked_4` | Register (1-bit) | Lockout flag for each user |
 
---
 
## 🔄 Flowchart
 
This is what happens on every rising edge of `enter`:
 
```mermaid
flowchart TD
    START(["Rising edge of enter"]) --> RSTQ{"rst = 1?"}
    RSTQ -- Yes --> RESET["Clear all outputs<br/>attempts = 0 for all users<br/>unlock all users"]
    RESET --> END(["Wait for next enter"])
 
    RSTQ -- No --> CLR["Clear outputs<br/>door_open = 0, invalid = 0, locked = 0"]
    CLR --> VU{"Valid user ID?"}
 
    VU -- No --> INV1["invalid = 1"]
    INV1 --> END
 
    VU -- Yes --> LQ{"Is this user<br/>already locked?"}
    LQ -- Yes --> LOCK1["locked = 1"]
    LOCK1 --> END
 
    LQ -- No --> MQ{"Code matches?"}
    MQ -- Yes --> OPEN["door_open = 1<br/>attempts = 0"]
    OPEN --> END
 
    MQ -- No --> AQ{"attempts = 2?<br/>this is the 3rd wrong try"}
    AQ -- Yes --> LOCK2["Lock this user<br/>locked = 1"]
    LOCK2 --> END
 
    AQ -- No --> INV2["invalid = 1<br/>attempts = attempts + 1"]
    INV2 --> END
```
 
### State Diagram (per user)
 
Each user moves through these states on their own:
 
```mermaid
stateDiagram-v2
    [*] --> Attempts_0 : reset
    Attempts_0 --> Attempts_1 : wrong code / invalid
    Attempts_1 --> Attempts_2 : wrong code / invalid
    Attempts_2 --> Locked : wrong code / locked
    Attempts_0 --> Attempts_0 : correct code / door_open
    Attempts_1 --> Attempts_0 : correct code / door_open
    Attempts_2 --> Attempts_0 : correct code / door_open
    Locked --> Locked : any code / locked
    Locked --> Attempts_0 : reset
```
 
---
 
## 🧪 Simulation
 
```bash
: view waveforms
```
<img width="1885" height="377" alt="Screenshot 2026-12-13 022840" src="https://github.com/user-attachments/assets/c3c7ef96-289d-4096-900f-e2fcd65b88c5" />

 
### Test Cases
 
| # | Test | Expected Result |
|---|------|-----------------|
| 1 | Correct code for all 4 users | `door_open = 1` for each |
| 2 | Unknown user ID | `invalid = 1` |
| 3 | User 2 enters a wrong code 3 times | `invalid`, `invalid`, then `locked` |
| 4 | Locked user 2 enters the correct code | still `locked = 1` |
| 5 | User 3 enters the correct code while user 2 is locked | `door_open = 1` (users are independent) |
| 6 | Wrong code, then correct, then wrong again | the counter resets after the correct code |
| 7 | Reset, then user 2 enters the correct code | `door_open = 1` (unlocked) |
 
### Simulation Output
 
```
--- Test 1: correct codes for all users ---
userID=0001 code=1010 -> door_open=1 invalid=0 locked=0
userID=0010 code=1100 -> door_open=1 invalid=0 locked=0
userID=0011 code=1011 -> door_open=1 invalid=0 locked=0
userID=0100 code=1001 -> door_open=1 invalid=0 locked=0
--- Test 2: unknown user ---
userID=0111 code=0000 -> door_open=0 invalid=1 locked=0
--- Test 3: user 2 enters wrong code 3 times ---
userID=0010 code=0000 -> door_open=0 invalid=1 locked=0
userID=0010 code=0000 -> door_open=0 invalid=1 locked=0
userID=0010 code=0000 -> door_open=0 invalid=0 locked=1
--- Test 4: locked user 2 tries the correct code ---
userID=0010 code=1100 -> door_open=0 invalid=0 locked=1
--- Test 5: other users still work ---
userID=0011 code=1011 -> door_open=1 invalid=0 locked=0
--- Test 6: wrong, then correct, resets the count ---
userID=0100 code=0000 -> door_open=0 invalid=1 locked=0
userID=0100 code=1001 -> door_open=1 invalid=0 locked=0
userID=0100 code=0000 -> door_open=0 invalid=1 locked=0
userID=0100 code=0000 -> door_open=0 invalid=1 locked=0
--- Test 7: reset unlocks everyone ---
userID=0010 code=1100 -> door_open=1 invalid=0 locked=0
```
 
All 7 tests pass ✅
 
---
 
## 📁 Repository Structure
 
```
├── lock.v                 # Door lock design (RTL)
├── tb_lock.v              # Testbench
└── README.md              # Project documentation
```
 
---
 
## ⚠️ Limitations and Future Work
 
- `enter` is used directly as the clock. On real FPGA hardware the button should be debounced and synchronised to the board clock.
- `invalid` is used for both "unknown user" and "wrong code". Separate outputs would make the two easy to tell apart.
- Codes are hard-coded. A future version could let users change their code.
- The lockout lasts until reset. A timed lockout (for example 30 s) could be added.
- More users and longer codes could be supported with a parameterised design.
 
---
 
## 🛠️ Tools Used
 
- **Language:** Verilog HDL
- **Simulator:** Vivado Simulator
