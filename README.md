# 🕵️ Dead at the Manor
### A Murder Mystery Game in x86 Assembly Language

**Dead at the Manor** is a text-based murder mystery detective game developed using **x86 Assembly Language**, **MASM Assembler**, and the **Irvine32 Library**.

The game takes place in a mysterious manor where Lord Edmund Ashworth has been found dead after being poisoned. Three suspects were present, and the player must investigate the manor, collect evidence, and identify the murderer.

---

## 🎮 Game Overview

You play as a detective investigating the mysterious death of Lord Edmund Ashworth.

Your mission is to:
- Investigate four different rooms.
- Discover hidden clues and evidence.
- Examine suspect statements.
- Manage your limited investigation attempts.
- Accuse the correct murderer before the investigation ends.

**The murderer is Dr. Helena Harlow.**

## 🧩 Suspects

| Suspect | Role |
|---|---|
| Dr. Helena Harlow | Family Physician |
| Lady Cecile Voss | Old Friend of the Family |
| Colonel James Renwick | Business Partner |

## 🔎 Investigation Locations

The game contains four investigation locations:

1. **The Study:** Discover a poison vial and a torn letter.
2. **The Dining Room:** Find a poisoned wine glass.
3. **The Garden:** Discover muddy boot prints.
4. **The Locked Room:** Find a hidden diary after discovering the torn letter.

Each room contains different evidence that helps reveal the truth.

## ⭐ Game Features

- Interactive text-based gameplay.
- Four investigation locations.
- Three suspects with individual dialogues.
- Five collectible clues.
- Evidence inventory system.
- Limited investigation attempts.
- Room visit tracking.
- Conditional room access.
- Case-solving and failure screens.
- Score tracking and penalties.
- Case-insensitive suspect name comparison.

## 🛠️ Technologies Used

- x86 Assembly Language
- MASM Assembler
- Irvine32 Library
- Microsoft Macro Assembler (ML.exe)
- Windows Console

## ⚙️ How to Run

### Requirements

- Windows operating system.
- MASM Assembler.
- Irvine32 Library.
- Microsoft Visual Studio or a compatible MASM development environment.

### Setup

1. Install and configure MASM.
2. Install the Irvine32 library.
3. Open the project in your MASM-compatible development environment.
4. Configure the Irvine32 include and library paths.
5. Assemble and link `Source.asm`.
6. Run the generated executable.

**Note:** Irvine32 is an external dependency and is not included in this repository.

## 🧠 Assembly Concepts Demonstrated

This project demonstrates several important Assembly Language concepts:

- Registers: AX, BX, CX, DX, SI, DI.
- Data movement using MOV and MOVZX.
- Arithmetic instructions: ADD, SUB, MUL, INC, DEC.
- Conditional jumps: JE, JNE, JL, JGE.
- Loops using the LOOP instruction.
- Arrays and indexed memory addressing.
- Procedures and stack operations.
- String comparison and character manipulation.
- Keyboard input and console output.
- Conditional logic and game state management.

## 📂 Project Structure

```text
Dead-at-the-Manor/
├── README.md
├── Source/
│   └── Source.asm
├── Documentation/
│   ├── Project-Report.pdf
│   └── Project-Report.docx
├── Screenshots/
├── .gitignore
└── LICENSE
```

## 👩‍💻 Team Members

- Amal Abdulqadir S
- Ayesha Sana

## 🎓 Academic Project

Developed as part of the Computer Organization and Assembly Language (COAL) course.

**Project:** Dead at the Manor – A Murder Mystery Game

---

*Investigate the clues. Question the suspects. Solve the mystery.*

**Can you discover who killed Lord Edmund Ashworth?**
