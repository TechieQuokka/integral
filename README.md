# odo

Computes the distance traveled from timestamped speed samples.

## Build

```sh
stack build
stack test
stack install   # optional: puts `odo` in ~/.local/bin
```

## Usage

```sh
stack run -- ../data/speed.csv
# or, after `stack install`
odo ../data/speed.csv
```

The output has three lines: number of samples, duration in seconds, distance in km.

## Input format

```csv
time_s,speed_kmh
0.000000,0
0.033333,7
```

| Column      | Unit    | Constraint          |
|-------------|---------|---------------------|
| `time_s`    | seconds | strictly increasing |
| `speed_kmh` | km/h    | non-negative        |

At least two samples are required. Blank lines are ignored.

## Method

Trapezoidal rule, with speed converted from km/h to m/s:

```
distance = sum( (v[i] + v[i+1]) / (2 * 3.6) * (t[i+1] - t[i]) )
```

## Errors

Errors are printed to stderr, with the file and line number when applicable.

| Exit code | Meaning                       |
|-----------|-------------------------------|
| 0         | success                       |
| 1         | file or data error            |
| 2         | invalid command-line arguments|

## Limitations

- The result is only as accurate as `time_s`. If timestamps are derived from
  frame numbers, a wrong fps scales both duration and distance.
- The whole file is integrated as one continuous run. Cuts in the source video
  are not detected or split.
- Speed is read from a display, so it is rounded to 1 km/h and may differ from
  the true ground speed.
