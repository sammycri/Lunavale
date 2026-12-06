"""Verifies the proposed two courses with fixed 60 Hz timesteps. BL-106 design."""
from math import pi, sin

STEPS = 27 * 60
DT = 1 / 60
GATES = (0.16, 0.38, 0.60, 0.82)
COURSES = ((-0.48, 0.42, -0.24, 0.50), (0.34, -0.52, 0.53, -0.35))


def clamp(value, low, high):
    return max(low, min(high, value))


def navigate(course, cadence):
    y = velocity = sail = 0.0
    misses = []
    grounding = 0
    for tick in range(STEPS):
        x = (tick + 1) / STEPS
        wind = 0.26 * sin(x * 2 * pi * 2.25 + 0.52 + course * pi)
        target = COURSES[course][len(misses)] if len(misses) < len(GATES) else 0
        if cadence and tick % cadence == 0:
            desired = ((target - y) * 0.8 - wind - 0.35 * velocity) / 0.66
            step = clamp(round(desired * 2) * 0.5, -1, 1)
            sail += clamp(step - sail, -0.5, 0.5)
        velocity += clamp(0.66 * sail + wind - velocity, -1.5 * DT, 1.5 * DT)
        y += DT * velocity
        if abs(y) > 1:
            grounding += 1
            y = 0.78 if y > 0 else -0.78
            sail = velocity = 0.0
        if len(misses) < len(GATES) and x >= GATES[len(misses)]:
            misses.append(y - target)
    return sum(abs(d) <= 0.25 for d in misses), grounding, [round(d, 2) for d in misses]


if __name__ == "__main__":
    for course in range(2):
        for cadence, expected in ((0, 0), (60, 4)):
            passed, grounds, errors = navigate(course, cadence)
            print(f"course={course} cadence={cadence} gates={passed}/4 grounds={grounds} offsets={errors}")
            if (passed, grounds) != (expected, 0):
                raise SystemExit("Course no longer meets the design targets.")
