#!/usr/bin/env python3
import os, sys, datetime

def main():
    folder = os.path.expanduser(sys.argv[1])
    interval = int(sys.argv[2])
    text = sys.stdin.read().strip()

    if not text:
        return

    now = datetime.datetime.now()

    mode = sys.argv[3] if len(sys.argv) > 3 else "auto"
    total_minutes = now.hour * 60 + now.minute
    if mode == "manual":
        # Manual log: use the current time frame
        block_start = (total_minutes // interval) * interval
        block_end = block_start + interval
    else:
        # Auto popup: bell rings at END of block, log belongs to the block that just finished
        block_end = (total_minutes // interval) * interval
        block_start = block_end - interval
    sh, sm = divmod(block_start, 60)
    eh, em = divmod(block_end % (24 * 60), 60)
    time_frame = f"{sh:02d}:{sm:02d}-{eh:02d}:{em:02d}"

    # File: YYYY-MM-DD WeekDay.md
    weekdays = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"]
    filename = f"{now.strftime('%Y-%m-%d')} {weekdays[now.weekday()]}.md"
    filepath = os.path.join(folder, filename)

    os.makedirs(folder, exist_ok=True)

    # Read existing file or init with header
    if os.path.exists(filepath):
        with open(filepath, encoding="utf-8") as f:
            lines = f.read().splitlines()
    else:
        lines = [
            f"# {now.strftime('%d/%m/%Y')}",
            "| Time Frame | Activity |",
            "| ---------- | -------- |",
        ]

    # Try to append to existing time frame row
    prefix = f"| {time_frame} |"
    updated = False
    for i, line in enumerate(lines):
        if line.startswith(prefix):
            stripped = line.rstrip()
            # Strip trailing " |" then append " | new text |"
            base = stripped[:-2].rstrip() if stripped.endswith(" |") else stripped
            lines[i] = base + " & " + text + " |"
            updated = True
            break

    if not updated:
        # Insert after the last table row
        new_row = f"| {time_frame} | {text} |"
        last_table = max((i for i, l in enumerate(lines) if l.startswith("|")), default=-1)
        if last_table >= 0:
            lines.insert(last_table + 1, new_row)
        else:
            lines.append(new_row)

    with open(filepath, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

if __name__ == "__main__":
    main()
