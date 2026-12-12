# Programs crash often: shared memory

If a web browser's tabs crash often, or an app with a web front end such as Discord keeps crashing, the container could be short of shared memory. Give it more when you create the container:
```
--shm-size 2g
```
In a compose file:
```
shm_size: 2gb
```
- **Why:** web browsers, and apps built on a browser engine (Electron apps such as Discord, Slack, Signal and VS Code), run as several processes, which can share memory with each other through files in `/dev/shm`. Docker gives a container 64 MB there. When it's full, a process that needs more can crash: a tab, or part of an app. How much a program takes depends on what it's doing, so the crashes come and go.
- **The cost:** `/dev/shm` takes memory only as programs fill it, and it counts as the container's memory: 2 GB is a limit, not a reservation. All programs in the container share it.
- **When:** the size is set when the container is created, and `docker update` can't change it. Remove the container and create it again with the option; with HOME on a volume, your settings stay.

## What to look for
- **In the desktop:** a tab's crash page, such as Chrome's "Aw, Snap!" or Firefox's "Gah. Your tab just crashed.", or an app whose window goes blank or that quits.
- **In a terminal in the desktop,** while the program runs:
  ```
  df -h /dev/shm
  ```
  `Size` is `64M` by default and `2.0G` with `--shm-size 2g`. A `Use%` at or near 100% means programs are running out. It can drop again right after a crash, when the crashed process's memory is freed, so look while the program is busy, and more than once. If it never gets near 100%, the crashes may have another cause, but a bigger size costs nothing to try.
- **In the program's output,** when you start it from a terminal: crash lines, such as Discord's below. Other programs that run out may say "Bus error", or "No space left on device" for a file in `/dev/shm`.

## What we've seen
- **Discord** 1.0.170, in the Ubuntu 26.04 Xfce image (November 2026), started six times at each size:
  - at Docker's 64 MB, one of its renderer processes crashed at every start, though its window stayed up. `/dev/shm` was full when we looked in two of the six starts. Started from a terminal, Discord printed a line ending in:
    ```
    render-process-gone { reason: 'crashed', exitCode: 133 }
    ```
  - with `--shm-size 2g`, none of its renderer processes crashed. Discord took up to about 216 MB at its first start, and 40–56 MB at later ones.
- **Web browser tabs:** the reason ubuntu-desktop's README has advised `--shm-size` since 2019. Thanks to [jlesage](https://hub.docker.com/r/jlesage/firefox/#increasing-shared-memory-size).

## Other programs
Programs that aren't web front ends can run short too: anything that shares memory between its processes through `/dev/shm`. The check and the fix are the same.
