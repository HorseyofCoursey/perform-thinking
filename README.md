# PERFORM-THINKING

**Enterprise AI, as it would have shipped in 1974.**

A neural network written in COBOL. It learns from scratch, reads handwriting,
and files the appropriate paperwork.

```text
==================================================
BUREAU OF NUMERALS                        PAGE 003
DIGIT DETERMINATION REPORT       RUN DATE 12/20/26
==================================================

IN THE MATTER OF CASE NO. 000818
EXHIBIT A:

            ********
           **     ***
          **        **
                    ***
                      **
                       **
            *          ***
          ****          **
          **            **
          **           ***
          **           **
          ***         **
           ***      ****
            ***    ****
             *********
              ******

THE BUREAU FINDS THIS TO BE A: TWO
CONFIDENCE: 40.8%
STATUS:     GRIEVANCE FILED

THE DIGIT MAINTAINS THAT IT IS A ZERO.
THE BUREAU REGRETS NOTHING.
```

## Submitting a job

With Docker:

```sh
docker build -t perform-thinking .
docker run --rm perform-thinking
```

Or with [GnuCOBOL](https://gnucobol.sourceforge.io/), `make` and `bzip2`:

```sh
make review          # the annual performance review
make determination   # the Digit Determination Report (a few seconds)
make test            # needs bats
```

## The programs

### `review.cob`: the Annual Performance Review

Six logic gates share two hidden neurons (there is a hiring freeze). They are
trained for four quarters and reviewed after each one.

```text
Q1  EMPLOYEE  SCORE  MANAGER REMARKS
    XOR        50.1  COULD BE REPLACED BY A COIN
    AND        68.0  PLACED ON IMPROVEMENT PLAN

Q4  EMPLOYEE  SCORE  MANAGER REMARKS
    XOR        79.9  MEETS EXPECTATIONS, RELUCTANTLY
    AND        91.7  PROMOTED TO MIDDLE MANAGEMENT

RAISES THIS YEAR: NONE. THANK YOU FOR YOUR SERVICE.
```

### `determination.cob`: the Digit Determination Report

Studies 1,400 handwritten digits, then rules on 193 it has never seen. It gets
89.1% of them right and regrets none of the others.

```text
SUMMARY BY DEPARTMENT

    DIGIT      CASES  CORRECT   ERRORS  PERCENT
    ZERO          17       15        2      88.2
    ONE           25       23        2      92.0
    TWO           24       23        1      95.8
    THREE         20       16        4      80.0
    FOUR          18       17        1      94.4
    FIVE          14       12        2      85.7
    SIX           14       14        0     100.0
    SEVEN         19       17        2      89.5
    EIGHT         20       15        5      75.0
    NINE          22       20        2      90.9
    -------------------------------------------
    TOTAL        193      172       21      89.1

*** END OF REPORT. PLEASE FILE IN TRIPLICATE. ***
```

### `main.cob` and `digits.cob`: the serious ones

These reproduce the results of
[NeuralNetworkInAllLangs](https://github.com/dlidstrom/NeuralNetworkInAllLangs),
and the tests check every line of output. `digits` scores 99.1% there, but on
the same digits it trained on.

## Notes for the auditors

- **The weights are stored like money.** GnuCOBOL's floating point took about
  2,000 ns per operation in a quick benchmark, and adding fixed-point numbers
  took about 60 ns. So every weight is a `PIC S99V9(16)`, and the network learns
  by bookkeeping. The logic gates went from 4.5 seconds to 0.13.
- **There is no parser.** The dataset is fixed-width text, so the
  `DATA DIVISION` describes a record and `READ` does the rest.
- **Exponentials come from a lookup table**, with a short series for the
  remainder.
- **You can't pass `TOTAL(C)` in a `CALL`.** GnuCOBOL 3.1.2 thinks you mean the
  C calling convention.
- **Years have two digits.** We don't expect this to be a problem.

## Credits

- The network design, the tests for `main` and `digits`, and the expected
  results come from Daniel Lidström's
  [NeuralNetworkInAllLangs](https://github.com/dlidstrom/NeuralNetworkInAllLangs)
  (MIT).
- The digits are the
  [Semeion Handwritten Digit](https://archive.ics.uci.edu/dataset/178/semeion+handwritten+digit)
  dataset from the UCI Machine Learning Repository.

MIT licensed. Please file in triplicate.
