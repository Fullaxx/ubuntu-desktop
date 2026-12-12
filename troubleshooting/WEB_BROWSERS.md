# Web browser tabs crash

If web browser tabs crash often, such as Chrome's "Aw, Snap!" or Firefox's "Gah. Your tab just crashed.", the container could be short of shared memory. Give it more when you create the container:
```
--shm-size 2g
```
How to tell, why, and what we've seen: [SHARED_MEMORY.md](SHARED_MEMORY.md).
