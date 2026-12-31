# swe-process

Python bindings of the C library `libswe_process`, which lists the NVMe controllers, GPUs
and RDMA devices of a Linux machine. Install the C library first, from
[refenv/swe-process](https://github.com/refenv/swe-process).

```python
import swe_process

for device in swe_process.list(swe_process.SWE_PROCESS_KIND_NVME, None, 64):
    print(device.name.decode())
```

The notebook `notebooks/devices.ipynb` in the repository shows more.

This package exists to show the development and release process in
[refenv/swe-process](https://github.com/refenv/swe-process).
[yace](https://github.com/safl/yace) generates the bindings.
